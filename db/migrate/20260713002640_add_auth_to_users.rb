class AddAuthToUsers < ActiveRecord::Migration[8.1]
  def change
    add_column :users, :username, :string
    add_column :users, :password_digest, :string
    add_column :users, :token, :string
    add_column :users, :avatar_color, :string
    add_index :users, :username, unique: true
    add_index :users, :token, unique: true
  end
end
