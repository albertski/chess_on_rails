class CreateMoves < ActiveRecord::Migration[8.1]
  def change
    create_table :moves do |t|
      t.references :match, null: false, foreign_key: true
      t.references :user, null: false, foreign_key: true
      t.string :from_coord, limit: 2, null: false
      t.string :to_coord, limit: 2, null: false
      t.string :notation, limit: 10
      t.string :promotion_choice, limit: 1
      t.boolean :castled, default: false
      t.boolean :en_passant, default: false

      t.timestamps
    end
    add_index :moves, [ :match_id, :created_at ]
  end
end
