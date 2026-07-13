class RenameRoomMembershipsAndCreateDirectTables < ActiveRecord::Migration[8.1]
  def change
    rename_table :room_memberships, :channel_memberships
    rename_column :channel_memberships, :chat_room_id, :channel_id

    create_table :direct_conversations do |t|
      t.timestamps
    end

    create_table :direct_conversation_participations do |t|
      t.references :user, null: false, foreign_key: true
      t.references :direct_conversation, null: false, foreign_key: true
      t.timestamps
    end

    add_index :direct_conversation_participations, [:user_id, :direct_conversation_id], unique: true, name: 'idx_dc_participation_unique'
  end
end
