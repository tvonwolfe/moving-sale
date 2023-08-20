class CreateListings < ActiveRecord::Migration[7.0]
  def change
    create_table :listings do |t|
      t.string :title, null: false
      t.integer :price, null: false, default: 0
      t.boolean :is_sold, null: false, default: false
      t.boolean :is_published, null: false, default: false
      t.text :description, null: false
      t.references :category, null: false, foreign_key: true

      t.timestamps
    end
  end
end
