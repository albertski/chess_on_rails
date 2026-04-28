class CreateGameplays < ActiveRecord::Migration[8.1]
  def change
    create_table :gameplays do |t|
      t.references :user, null: false, foreign_key: true
      t.references :match, null: false, foreign_key: true
      t.integer :side, null: false, default: 0

      t.timestamps
    end
    add_index :gameplays, [ :match_id, :side ], unique: true
  end
end
