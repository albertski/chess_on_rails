require "rails_helper"

RSpec.describe Chess::Piece do
  let(:board) { Chess::Board.new }

  describe Chess::Pawn do
    describe "white pawn moves" do
      subject(:pawn) { board[Chess::Position.new("e2")] }

      it "can move one square forward" do
        moves = pawn.allowed_moves(board)
        expect(moves.map(&:to_s)).to include("e3")
      end

      it "can move two squares from starting rank" do
        moves = pawn.allowed_moves(board)
        expect(moves.map(&:to_s)).to include("e4")
      end

      it "cannot move sideways" do
        moves = pawn.allowed_moves(board)
        expect(moves.map(&:to_s)).not_to include("d2", "f2")
      end
    end
  end

  describe Chess::Knight do
    subject(:knight) { board[Chess::Position.new("b1")] }

    it "can jump in L-shapes" do
      moves = knight.allowed_moves(board)
      expect(moves.map(&:to_s)).to include("a3", "c3")
    end

    it "is not obstructed by pieces" do
      expect(knight.allowed_moves(board).map(&:to_s)).not_to be_empty
    end
  end

  describe Chess::King do
    it "has zero point value" do
      expect(Chess::King::POINT_VALUE).to eq(0)
    end
  end

  describe Chess::Queen do
    it "has 9 point value" do
      expect(Chess::Queen::POINT_VALUE).to eq(9)
    end
  end

  describe Chess::Rook do
    it "has 5 point value" do
      expect(Chess::Rook::POINT_VALUE).to eq(5)
    end
  end

  describe Chess::Bishop do
    it "has 3 point value" do
      expect(Chess::Bishop::POINT_VALUE).to eq(3)
    end
  end

  describe Chess::Pawn do
    it "has 1 point value" do
      expect(Chess::Pawn::POINT_VALUE).to eq(1)
    end
  end
end
