require "rails_helper"

RSpec.describe Gameplay, type: :model do
  fixtures :users, :matches, :gameplays

  describe "validations" do
    it "is valid with all required attributes" do
      fresh_match = Match.create!(status: :pending)
      gameplay = Gameplay.new(user: users(:charlie), match: fresh_match, side: :white)
      expect(gameplay).to be_valid
    end

    it "prevents two players of the same side in one match" do
      gameplay = Gameplay.new(user: users(:charlie), match: matches(:active_match), side: :white)
      expect(gameplay).not_to be_valid
    end

    it "requires a user" do
      gameplay = Gameplay.new(match: matches(:active_match), side: :white)
      expect(gameplay).not_to be_valid
    end
  end

  describe "enums" do
    it "has white side" do
      expect(gameplays(:alice_white_active).white?).to be true
    end

    it "has black side" do
      expect(gameplays(:bob_black_active).black?).to be true
    end
  end
end
