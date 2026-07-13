class NotificationProcessorJob < ApplicationJob
  queue_as :default

  def perform
    region    = ENV['AWS_REGION']
    queue_url = ENV['SQS_QUEUE_URL']

    unless region.present? && queue_url.present?
      Rails.logger.info('[Mock SQS] No SQS configured — notifications processed inline')
      return
    end

    sqs  = Aws::SQS::Client.new(region: region)
    resp = sqs.receive_message(
      queue_url:              queue_url,
      max_number_of_messages: 10,
      wait_time_seconds:      5
    )

    resp.messages.each do |msg|
      payload = JSON.parse(JSON.parse(msg.body)['Message'])
      process_payload(payload)
      sqs.delete_message(queue_url: queue_url, receipt_handle: msg.receipt_handle)
    end
  rescue => e
    Rails.logger.error("NotificationProcessorJob failed: #{e.message}")
  end

  def process_payload(payload)
    (payload['recipient_ids'] || []).each do |uid|
      notif = Notification.create!(
        user_id:         uid,
        title:           payload['title'],
        body:            payload['body'],
        notifiable_type: payload['notifiable_type'],
        notifiable_id:   payload['notifiable_id'],
        read:            false
      )
      unread = Notification.where(user_id: uid, read: false).count
      ActionCable.server.broadcast("user_#{uid}", {
        type:         'notification',
        unread_count: unread,
        notification: notif.as_json(only: %i[id title body notifiable_type notifiable_id created_at])
      })
    end
  end
end
