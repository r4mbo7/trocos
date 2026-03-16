class CreateInterests < ActiveRecord::Migration[8.1]
  def change
    create_table :interests do |t|
      t.references :user, null: false, foreign_key: true
      t.references :listing, null: false, foreign_key: true
      t.text :message
      t.integer :status, default: 0, null: false

      t.timestamps
    end

    add_index :interests, [ :user_id, :listing_id ], unique: true
  end
end
