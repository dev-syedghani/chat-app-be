class Channel < ApplicationRecord
  belongs_to :creator, class_name: 'User', foreign_key: :created_by_id, optional: true
  has_many :channel_memberships, dependent: :destroy
  has_many :users, through: :channel_memberships
  has_many :messages, as: :conversation, dependent: :destroy

  validates :name, presence: true, uniqueness: true

  def member_count
    users.count
  end
end
