class ArchiveMessageJob < ApplicationJob
  queue_as :default

  def perform(message_id)
    msg = Message.find_by(id: message_id)
    return unless msg

    region = ENV['AWS_REGION']
    table  = ENV.fetch('DYNAMODB_TABLE_NAME', 'chat_message_archive')

    if region.blank?
      Rails.logger.info("[Mock DynamoDB] Archive msg #{msg.id}: #{msg.content.truncate(50)}")
      return
    end

    Aws::DynamoDB::Client.new(region: region).put_item(
      table_name: table,
      item: {
        'message_id'        => msg.id.to_s,
        'conversation_type' => msg.conversation_type,
        'conversation_id'   => msg.conversation_id.to_s,
        'user_id'           => msg.user_id.to_s,
        'content'           => msg.content,
        'created_at'        => msg.created_at.iso8601
      }
    )
    Rails.logger.info("DynamoDB archived message #{msg.id}")
  rescue => e
    Rails.logger.error("ArchiveMessageJob failed for msg #{message_id}: #{e.message}")
  end
end
