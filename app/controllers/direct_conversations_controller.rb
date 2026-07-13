class DirectConversationsController < ApplicationController
  before_action :authenticate!

  def index
    conversations = current_user.direct_conversations
      .includes(:users)
      .order(updated_at: :desc)
    render json: conversations.map { |c| convo_json(c) }
  end

  def show
    convo = current_user.direct_conversations.find(params[:id])
    render json: convo_json(convo)
  end

  def create
    other = User.find(params[:user_id])
    # Find existing conversation between these two users
    convo = DirectConversation
      .joins(:direct_conversation_participations)
      .where(direct_conversation_participations: { user_id: current_user.id })
      .joins(:direct_conversation_participations)
      .where(direct_conversation_participations: { user_id: other.id })
      .first

    unless convo
      convo = DirectConversation.create!
      convo.users << [current_user, other]
    end

    render json: convo_json(convo), status: :ok
  end

  private

  def convo_json(c)
    other = c.users.find { |u| u.id != current_user.id }
    last  = c.messages.order(created_at: :desc).first
    {
      id:         c.id,
      other_user: other&.as_json(only: %i[id name username avatar_color]),
      updated_at: c.updated_at,
      last_message: last ? { content: last.content.truncate(60), user_name: last.user.name, created_at: last.created_at } : nil
    }
  end
end
