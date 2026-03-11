class CreateExchanges < ActiveRecord::Migration[8.1]
  def change
    create_table :exchanges do |t|
      t.references :provider, null: false, foreign_key: { to_table: :users }
      t.references :receiver, null: false, foreign_key: { to_table: :users }
      t.references :listing, null: true, foreign_key: true
      t.references :created_by, null: false, foreign_key: { to_table: :users }
      t.decimal :hours, null: false, precision: 5, scale: 2
      t.text :description
      t.integer :status, null: false, default: 0
      t.datetime :confirmed_by_provider_at
      t.datetime :confirmed_by_receiver_at
      t.datetime :completed_at
      t.datetime :cancelled_at

      t.timestamps
    end
  end
end
