class CreatePriceLists < ActiveRecord::Migration[8.1]
  def change
    create_table :price_lists do |t|
      t.text :body
      t.integer :status, null: false, default: 0

      t.timestamps
    end
  end
end
