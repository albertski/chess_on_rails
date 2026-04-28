require "rails_helper"

RSpec.describe Move, type: :model do
  fixtures :users, :matches, :gameplays, :moves

  describe "validations" do
    it "is valid with valid coordinates" do
      move = Move.new(from_coord: "e2", to_coord: "e4")
      expect(move.from_coord).to eq("e2")
      expect(move.to_coord).to eq("e4")
    end

    it "requires from_coord to be a valid square" do
      move = Move.new(from_coord: "z9", to_coord: "e4")
      move.valid?
      expect(move.errors[:from_coord]).to be_present
    end

    it "requires to_coord to be a valid square" do
      move = Move.new(from_coord: "e5", to_coord: "z9")
      move.valid?
      expect(move.errors[:to_coord]).to be_present
    end
  end

  describe "associations" do
    it "belongs to a match" do
      move = moves(:e2_to_e4)
      expect(move.match).to eq(matches(:active_match))
    end

    it "belongs to a user" do
      move = moves(:e2_to_e4)
      expect(move.user).to eq(users(:alice))
    end
  end

  describe "#from_coord_sym" do
    it "returns a symbol" do
      move = moves(:e2_to_e4)
      expect(move.from_coord_sym).to eq(:e2)
    end
  end

  describe "#to_coord_sym" do
    it "returns a symbol" do
      move = moves(:e2_to_e4)
      expect(move.to_coord_sym).to eq(:e4)
    end
  end
end
