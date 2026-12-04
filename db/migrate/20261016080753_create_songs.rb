class CreateSongs < ActiveRecord::Migration[8.1]
  def change
    create_table :songs do |t|
      t.string :title, null: false
      t.date :released_on, null: false
      t.text :description
      t.string :niconico_url
      t.string :youtube_url
      t.string :spotify_url
      t.integer :status, null: false, default: 0

      t.timestamps
    end
    add_index :songs, [ :status, :released_on ]
  end
end
