class User < ApplicationRecord
  has_secure_password

  has_many :channel_memberships, dependent: :destroy
  has_many :channels, through: :channel_memberships
  has_many :messages, dependent: :destroy
  has_many :notifications, dependent: :destroy
  has_many :direct_conversation_participations, dependent: :destroy
  has_many :direct_conversations, through: :direct_conversation_participations

  validates :name, presence: true
  validates :username, presence: true, uniqueness: { case_sensitive: false },
            format: { with: /\A[a-z0-9_]+\z/, message: 'only letters, numbers, underscores' }
  validates :email, presence: true, uniqueness: { case_sensitive: false },
            format: { with: URI::MailTo::EMAIL_REGEXP }

  before_create :generate_token

  private

  def generate_token
    self.token = SecureRandom.hex(32)
  end
end
