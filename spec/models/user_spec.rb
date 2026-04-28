require "rails_helper"

RSpec.describe User, type: :model do
  fixtures :users, :matches, :gameplays

  describe "validations" do
    it "is valid with valid attributes" do
      user = User.new(email: "new@example.com", username: "newuser", password: "password123")
      expect(user).to be_valid
    end

    it "requires an email" do
      user = User.new(username: "newuser", password: "password123")
      expect(user).not_to be_valid
      expect(user.errors[:email]).to be_present
    end

    it "requires a unique email" do
      user = User.new(email: "alice@example.com", username: "newuser", password: "password123")
      expect(user).not_to be_valid
    end

    it "normalizes email to lowercase" do
      user = User.create!(email: "NEWUSER@EXAMPLE.COM", username: "newuser2", password: "password123")
      expect(user.email).to eq("newuser@example.com")
    end

    it "requires a username" do
      user = User.new(email: "new@example.com", password: "password123")
      expect(user).not_to be_valid
    end

    it "requires a unique username" do
      user = User.new(email: "new@example.com", username: "alice", password: "password123")
      expect(user).not_to be_valid
    end

    it "requires password to be at least 8 characters" do
      user = User.new(email: "new@example.com", username: "newuser", password: "short")
      expect(user).not_to be_valid
    end

    it "authenticates with correct password" do
      alice = users(:alice)
      expect(alice.authenticate("password123")).to be_truthy
    end

    it "rejects incorrect password" do
      alice = users(:alice)
      expect(alice.authenticate("wrongpassword")).to be_falsey
    end
  end

  describe "associations" do
    it "has many gameplays" do
      alice = users(:alice)
      expect(alice.gameplays.count).to be >= 1
    end

    it "has many matches through gameplays" do
      alice = users(:alice)
      expect(alice.matches).to include(matches(:active_match))
    end
  end

  describe "#to_param" do
    it "returns the username" do
      alice = users(:alice)
      expect(alice.to_param).to eq("alice")
    end
  end
end
