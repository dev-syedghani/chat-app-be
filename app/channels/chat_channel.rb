class ChatChannel < ApplicationCable::Channel
  @@lock = Mutex.new
  @@connected = Hash.new { |h, k| h[k] = Set.new }

  def subscribed
    room_id = params[:room_id].to_s
    stream_from "chat_room_#{room_id}"
    
    @@lock.synchronize do
      @@connected[room_id] << current_user.id
    end
    Rails.logger.info("User #{current_user.id} subscribed to room #{room_id}. Active users: #{@@connected[room_id].to_a}")
  end

  def unsubscribed
    room_id = params[:room_id].to_s
    @@lock.synchronize do
      @@connected[room_id].delete(current_user.id)
    end
    Rails.logger.info("User #{current_user.id} unsubscribed from room #{room_id}. Active users: #{@@connected[room_id].to_a}")
  end

  def self.connected_user_ids(room_id)
    @@lock.synchronize do
      @@connected[room_id.to_s].to_a
    end
  end
end
