class ChannelsController < ApplicationController
  before_action :authenticate!

  def index
    channels = Channel.order(:name).includes(:messages)
    render json: channels.map { |ch|
      last = ch.messages.order(created_at: :desc).first
      ch.as_json(only: %i[id name description is_private created_at], methods: [:member_count]).merge(
        last_message: last ? { content: last.content.truncate(60), user_name: last.user.name, created_at: last.created_at } : nil
      )
    }
  end

  def show
    channel = Channel.find(params[:id])
    render json: channel.as_json(only: %i[id name description is_private created_at])
  end

  def create
    channel = Channel.new(
      name:         params[:name]&.downcase&.gsub(/\s+/, '-'),
      description:  params[:description],
      is_private:   params[:is_private] || false,
      created_by_id: current_user.id
    )
    if channel.save
      channel.users << current_user
      render json: channel.as_json(only: %i[id name description is_private created_at]), status: :created
    else
      render json: { error: channel.errors.full_messages.join(', ') }, status: :unprocessable_entity
    end
  end

  def join
    channel = Channel.find(params[:id])
    channel.users << current_user unless channel.users.include?(current_user)
    render json: { ok: true }
  end
end
