class AddStrikethroughPriceToListings < ActiveRecord::Migration[7.1]
  def change
    add_column :listings, :strikethrough_price, :integer
  end
end
