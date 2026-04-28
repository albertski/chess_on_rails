require "rails_helper"

RSpec.describe Chess::Position do
  describe ".new" do
    it "creates a valid position" do
      pos = Chess::Position.new("e4")
      expect(pos.file).to eq("e")
      expect(pos.rank).to eq("4")
    end

    it "raises on invalid coordinate" do
      expect { Chess::Position.new("z9") }.to raise_error(ArgumentError)
      expect { Chess::Position.new("a9") }.to raise_error(ArgumentError)
      expect { Chess::Position.new("i1") }.to raise_error(ArgumentError)
    end
  end

  describe "#+" do
    it "moves right by vector" do
      pos = Chess::Position.new("e4")
      expect((pos + [ 1, 0 ]).to_s).to eq("f4")
    end

    it "moves up by vector" do
      pos = Chess::Position.new("e4")
      expect((pos + [ 0, 1 ]).to_s).to eq("e5")
    end

    it "returns nil off board" do
      pos = Chess::Position.new("h4")
      expect(pos + [ 1, 0 ]).to be_nil
    end
  end

  describe "#-" do
    it "returns vector between positions" do
      a = Chess::Position.new("e4")
      b = Chess::Position.new("c2")
      expect(a - b).to eq([ 2, 2 ])
    end
  end

  describe "#to_sym" do
    it "converts to symbol" do
      expect(Chess::Position.new("a1").to_sym).to eq(:a1)
    end
  end

  describe ".all" do
    it "returns 64 positions" do
      expect(Chess::Position.all.size).to eq(64)
    end
  end
end
