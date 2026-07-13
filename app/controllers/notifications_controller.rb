class NotificationsController < ApplicationController
  before_action :authenticate!

  def index
    notifs = current_user.notifications.order(created_at: :desc).limit(30)
    render json: {
      notifications: notifs.as_json(only: %i[id title body read notifiable_type notifiable_id created_at]),
      unread_count:  current_user.notifications.unread.count
    }
  end

  def mark_read
    notif = current_user.notifications.find(params[:id])
    notif.update!(read: true)
    render json: { ok: true }
  end

  def mark_all_read
    current_user.notifications.unread.update_all(read: true)
    render json: { ok: true }
  end
end
