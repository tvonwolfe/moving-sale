class AllowNullDescriptions < ActiveRecord::Migration[7.0]
  def change
    change_column_null :listings, :description, true
  end
end
