class DirectConversationParticipation < ApplicationRecord
  belongs_to :user
  belongs_to :direct_conversation
  validates :user_id, uniqueness: { scope: :direct_conversation_id }
end
