class DirectConversation < ApplicationRecord
  has_many :direct_conversation_participations, dependent: :destroy
  has_many :users, through: :direct_conversation_participations
  has_many :messages, as: :conversation, dependent: :destroy
end
