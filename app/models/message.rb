class Message < ApplicationRecord
  belongs_to :user
  belongs_to :conversation, polymorphic: true

  validates :content, presence: true

  after_create_commit :broadcast_message
  after_create_commit :enqueue_notifications
  after_create_commit :notify_mentions
  after_create_commit :archive_to_dynamodb

  private

  def broadcast_message
    stream_key = stream_key_for(conversation)
    ActionCable.server.broadcast(stream_key, {
      type:    'message',
      message: as_broadcast_json
    })
  rescue => e
    Rails.logger.error("[broadcast_message] failed for message #{id}: #{e.message}")
  end

  def enqueue_notifications
    stream_key  = stream_key_for(conversation)
    present_ids = RoomChannel.present_in(stream_key)
    recipients  = conversation.users.where.not(id: [user_id, *present_ids])
    Rails.logger.info "[NOTIF] stream_key=#{stream_key} present_ids=#{present_ids.inspect} recipients=#{recipients.map(&:id).inspect}"
    recipients.find_each do |recipient|
      title = "#{user.name} in #{conversation_label(conversation)}"
      notif = Notification.create!(
        user_id:         recipient.id,
        title:           title,
        body:            content.truncate(100),
        notifiable_type: conversation_type,
        notifiable_id:   conversation_id,
        read:            false
      )
      unread = Notification.where(user_id: recipient.id, read: false).count
      Rails.logger.info "[NOTIF] broadcasting to user_#{recipient.id} count=#{unread}"
      ActionCable.server.broadcast("user_#{recipient.id}", {
        type:         'notification',
        unread_count: unread,
        notification: notif.as_json(only: %i[id title body notifiable_type notifiable_id created_at])
      })
    end
  rescue => e
    Rails.logger.error("[enqueue_notifications] failed for message #{id}: #{e.message}")
  end

  def notify_mentions
    usernames = content.scan(/@(\w+)/).flatten.map(&:downcase).uniq
    return if usernames.empty?

    User.where(username: usernames).where.not(id: user_id).find_each do |mentioned|
      title = "#{user.name} mentioned you in #{conversation_label(conversation)}"
      notif = Notification.create!(
        user_id:         mentioned.id,
        title:           title,
        body:            content.truncate(100),
        notifiable_type: conversation_type,
        notifiable_id:   conversation_id,
        read:            false
      )
      unread = Notification.where(user_id: mentioned.id, read: false).count
      ActionCable.server.broadcast("user_#{mentioned.id}", {
        type:         'notification',
        unread_count: unread,
        notification: notif.as_json(only: %i[id title body notifiable_type notifiable_id created_at])
      })
    end
  rescue => e
    Rails.logger.error("[notify_mentions] failed for message #{id}: #{e.message}")
  end

  def archive_to_dynamodb
    ArchiveMessageJob.perform_later(id)
  end

  def conversation_label(convo)
    case convo
    when Channel then "##{convo.name}"
    else 'a private message'
    end
  end

  def stream_key_for(convo)
    case convo
    when Channel             then "channel_#{convo.id}"
    when DirectConversation  then "dm_#{convo.id}"
    end
  end

  def as_broadcast_json
    {
      id:          id,
      content:     content,
      created_at:  created_at,
      conversation_type: conversation_type,
      conversation_id:   conversation_id,
      user: {
        id:           user.id,
        name:         user.name,
        username:     user.username,
        avatar_color: user.avatar_color
      }
    }
  end
end
