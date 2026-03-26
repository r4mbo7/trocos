class AddPerformanceIndexes < ActiveRecord::Migration[8.1]
  def change
    add_index :exchanges, :status
    add_index :exchanges, [ :status, :provider_id ]
    add_index :exchanges, [ :status, :receiver_id ]
    add_index :users, :active, where: "active = true", name: "index_users_on_active_true"
    add_index :listings, :active, where: "active = true", name: "index_listings_on_active_true"
  end
end
