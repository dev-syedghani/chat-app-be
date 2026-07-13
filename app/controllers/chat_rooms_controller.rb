class ChatRoomsController < ApplicationController
  def index
    if current_user
      render json: ChatRoom.all
    else
      render json: { error: 'Unauthorized' }, status: :unauthorized
    end
  end

  def create
    if current_user
      room = ChatRoom.create!(name: params[:name])
      room.users << current_user
      render json: room, status: :created
    else
      render json: { error: 'Unauthorized' }, status: :unauthorized
    end
  end

  def show
    room = ChatRoom.find_by(id: params[:id])
    if room
      # Include messages and their authors
      render json: room, include: { messages: { include: { user: { only: [:id, :name] } } } }
    else
      render json: { error: 'Room not found' }, status: :not_found
    end
  end

  def join
    if current_user
      room = ChatRoom.find(params[:id])
      unless room.users.include?(current_user)
        room.users << current_user
      end
      render json: room
    else
      render json: { error: 'Unauthorized' }, status: :unauthorized
    end
  end
end
