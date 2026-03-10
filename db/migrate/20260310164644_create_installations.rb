class CreateInstallations < ActiveRecord::Migration[8.1]
  def change
    create_table :installations do |t|
      t.string :site_name, null: false, default: "TrocOS"
      t.string :site_url
      t.decimal :seed_balance, null: false, default: 5.0, precision: 5, scale: 2

      t.timestamps
    end
  end
end
