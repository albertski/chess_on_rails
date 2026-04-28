require "rails_helper"

RSpec.describe Chess::Board do
  subject(:board) { Chess::Board.new }

  describe "initial setup" do
    it "places white pawns on rank 2" do
      Chess::Position::FILES.each do |file|
        piece = board[Chess::Position.new("#{file}2")]
        expect(piece).to be_a(Chess::Pawn)
        expect(piece.side).to eq(:white)
      end
    end

    it "places black pawns on rank 7" do
      Chess::Position::FILES.each do |file|
        piece = board[Chess::Position.new("#{file}7")]
        expect(piece).to be_a(Chess::Pawn)
        expect(piece.side).to eq(:black)
      end
    end

    it "places white king on e1" do
      piece = board[Chess::Position.new("e1")]
      expect(piece).to be_a(Chess::King)
      expect(piece.side).to eq(:white)
    end

    it "places black queen on d8" do
      piece = board[Chess::Position.new("d8")]
      expect(piece).to be_a(Chess::Queen)
      expect(piece.side).to eq(:black)
    end

    it "has 32 pieces total" do
      occupied = Chess::Position.all.count { |p| board[p] }
      expect(occupied).to eq(32)
    end
  end

  describe "#apply_move!" do
    it "moves a piece from source to destination" do
      from = Chess::Position.new("e2")
      to   = Chess::Position.new("e4")
      pawn = board[from]

      move = instance_double(Move, from_coord: "e2", to_coord: "e4", promotion_choice: nil)
      board.apply_move!(move)

      expect(board[from]).to be_nil
      expect(board[to]).to eq(pawn)
    end
  end

  describe "#in_check?" do
    it "is not in check at start" do
      expect(board.in_check?(:white)).to be false
      expect(board.in_check?(:black)).to be false
    end
  end

  describe "#index" do
    it "finds the position of a piece" do
      king = board[Chess::Position.new("e1")]
      pos  = board.index(king)
      expect(pos.to_s).to eq("e1")
    end
  end
end
