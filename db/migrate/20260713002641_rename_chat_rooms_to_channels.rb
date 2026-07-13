class RenameChatRoomsToChannels < ActiveRecord::Migration[8.1]
  def change
    rename_table :chat_rooms, :channels
    add_column :channels, :description, :string
    add_column :channels, :is_private, :boolean, default: false
    add_column :channels, :created_by_id, :integer
  end
end
