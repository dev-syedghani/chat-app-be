class MessagesController < ApplicationController
  before_action :authenticate!

  def index
    conversation = find_conversation
    messages = conversation.messages
      .includes(:user)
      .order(created_at: :asc)
      .last(50)
    render json: messages.map { |m| message_json(m) }
  end

  def create
    conversation = find_conversation
    # Auto-join channel if not a member
    if conversation.is_a?(Channel) && !conversation.users.include?(current_user)
      conversation.users << current_user
    end

    message = conversation.messages.build(content: params[:content], user: current_user)
    if message.save
      render json: message_json(message), status: :created
    else
      render json: { error: message.errors.full_messages.join(', ') }, status: :unprocessable_entity
    end
  end

  private

  def find_conversation
    if params[:channel_id]
      Channel.find(params[:channel_id])
    else
      current_user.direct_conversations.find(params[:direct_conversation_id])
    end
  end

  def message_json(m)
    {
      id:          m.id,
      content:     m.content,
      created_at:  m.created_at,
      user: {
        id:           m.user.id,
        name:         m.user.name,
        username:     m.user.username,
        avatar_color: m.user.avatar_color
      }
    }
  end
end
