class CreateContacts < ActiveRecord::Migration[8.1]
  def change
    create_table :contacts do |t|
      t.string :name, null: false
      t.string :email, null: false
      t.text :body, null: false
      t.boolean :responded, null: false, default: false

      t.timestamps
    end
  end
end
