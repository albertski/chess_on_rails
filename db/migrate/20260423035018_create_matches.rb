class CreateMatches < ActiveRecord::Migration[8.1]
  def change
    create_table :matches do |t|
      t.integer :status
      t.string :result
      t.integer :winning_user_id
      t.integer :draw_offerer_id
      t.string :name

      t.timestamps
    end
  end
end
