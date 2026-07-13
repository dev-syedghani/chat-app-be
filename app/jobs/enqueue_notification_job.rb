class EnqueueNotificationJob < ApplicationJob
  queue_as :default

  def perform(message_id)
    msg = Message.includes(:user, :conversation).find_by(id: message_id)
    return unless msg

    # Who's currently connected to this room?
    stream_key   = msg.conversation_type == 'Channel' ? "channel_#{msg.conversation_id}" : "dm_#{msg.conversation_id}"
    present_ids  = RoomChannel.present_in(stream_key)
    recipients   = msg.conversation.users.where.not(id: [msg.user_id, *present_ids])
    return if recipients.empty?

    payload = {
      'recipient_ids'   => recipients.map(&:id),
      'title'           => "#{msg.user.name} in #{conversation_label(msg)}",
      'body'            => msg.content.truncate(100),
      'notifiable_type' => msg.conversation_type,
      'notifiable_id'   => msg.conversation_id
    }

    region    = ENV['AWS_REGION']
    topic_arn = ENV['SNS_TOPIC_ARN']

    if region.blank? || topic_arn.blank?
      Rails.logger.info("[Mock SNS→SQS] #{payload.to_json}")
      NotificationProcessorJob.new.send(:process_payload, payload)
      return
    end

    Aws::SNS::Client.new(region: region).publish(
      topic_arn: topic_arn,
      message:   payload.to_json,
      subject:   'ChatApp Notification'
    )
  rescue => e
    Rails.logger.error("EnqueueNotificationJob failed: #{e.message}")
  end

  private

  def conversation_label(msg)
    msg.conversation_type == 'Channel' ? "##{msg.conversation.name}" : 'a private message'
  end
end
