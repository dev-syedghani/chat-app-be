class Notification < ApplicationRecord
  belongs_to :user

  scope :unread, -> { where(read: false) }

  def self.for_user(user_id)
    where(user_id: user_id).order(created_at: :desc)
  end
end
