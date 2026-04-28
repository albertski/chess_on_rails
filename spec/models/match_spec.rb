require "rails_helper"

RSpec.describe Match, type: :model do
  fixtures :users, :matches, :gameplays, :moves

  describe "validations" do
    it "is valid with valid attributes" do
      match = Match.new(status: :active)
      expect(match).to be_valid
    end
  end

  describe "associations" do
    it "has gameplays" do
      match = matches(:active_match)
      expect(match.gameplays.count).to eq(2)
    end

    it "has users through gameplays" do
      match = matches(:active_match)
      expect(match.users).to include(users(:alice), users(:bob))
    end

    it "knows white player" do
      match = matches(:active_match)
      expect(match.white).to eq(users(:alice))
    end

    it "knows black player" do
      match = matches(:active_match)
      expect(match.black).to eq(users(:bob))
    end
  end

  describe "#side_of" do
    it "returns :white for white player" do
      match = matches(:active_match)
      expect(match.side_of(users(:alice))).to eq(:white)
    end

    it "returns :black for black player" do
      match = matches(:active_match)
      expect(match.side_of(users(:bob))).to eq(:black)
    end

    it "returns nil for non-player" do
      match = matches(:active_match)
      expect(match.side_of(users(:charlie))).to be_nil
    end
  end

  describe "#side_to_move" do
    it "starts as white" do
      match = matches(:pending_match)
      expect(match.side_to_move).to eq(:white)
    end

    it "alternates after each move" do
      match = matches(:active_match)
      expect(match.side_to_move).to eq(:black)
    end
  end

  describe "#turn_of?" do
    it "is alice's turn when white and zero moves" do
      match = matches(:pending_match)
      expect(match.turn_of?(users(:alice))).to be true
    end

    it "is bob's turn after one move (active_match has 1 move)" do
      match = matches(:active_match)
      expect(match.turn_of?(users(:bob))).to be true
    end
  end

  describe "#outcome" do
    it "returns In Progress for active match" do
      expect(matches(:active_match).outcome).to eq("In Progress")
    end

    it "returns Waiting for opponent for pending match" do
      expect(matches(:pending_match).outcome).to eq("Waiting for opponent")
    end

    it "returns checkmate message for completed match" do
      expect(matches(:completed_match).outcome).to include("Checkmate")
    end
  end

  describe "#resign!" do
    it "marks match as completed with resigned result" do
      match = matches(:active_match)
      alice = users(:alice)
      match.resign!(alice)
      expect(match.reload.result).to eq("Resigned")
      expect(match.status).to eq("completed")
      expect(match.winner).to eq(users(:bob))
    end
  end

  describe ".start!" do
    it "creates a match with two players" do
      alice   = users(:alice)
      charlie = users(:charlie)
      match   = Match.start!(white_user: alice, black_user: charlie)

      expect(match).to be_active
      expect(match.white).to eq(alice)
      expect(match.black).to eq(charlie)
    end
  end
end
