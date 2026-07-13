class MakeMessagesPolymorphic < ActiveRecord::Migration[8.1]
  def change
    add_column :messages, :conversation_type, :string
    add_column :messages, :conversation_id, :integer

    Message.reset_column_information
    Message.find_each do |msg|
      msg.update!(conversation_type: 'Channel', conversation_id: msg.chat_room_id)
    end

    remove_column :messages, :chat_room_id
    add_index :messages, [:conversation_type, :conversation_id]
  end
end
