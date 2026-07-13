class RoomChannel < ApplicationCable::Channel
  @@presence = Hash.new { |h, k| h[k] = Set.new }
  @@lock = Mutex.new

  def subscribed
    @stream_key = params[:stream_key]
    return reject unless @stream_key.present?
    stream_from @stream_key
    @@lock.synchronize { @@presence[@stream_key] << current_user.id }
  end

  def unsubscribed
    return unless @stream_key
    @@lock.synchronize { @@presence[@stream_key]&.delete(current_user.id) }
  end

  def self.present_in(stream_key)
    @@lock.synchronize { @@presence[stream_key.to_s].to_a }
  end
end
