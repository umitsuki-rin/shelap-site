class CreateProfiles < ActiveRecord::Migration[8.1]
  def change
    create_table :profiles do |t|
      t.text :body
      t.text :achievements
      t.string :x_url
      t.string :youtube_url
      t.string :niconico_url

      t.timestamps
    end
  end
end
