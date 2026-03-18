class CreateCategoriesListingsJoinTable < ActiveRecord::Migration[8.1]
  def change
    create_join_table :categories, :listings do |t|
      t.index [:listing_id, :category_id], unique: true
      t.index [:category_id, :listing_id]
    end

    remove_reference :listings, :category, foreign_key: true, null: false
  end
end
