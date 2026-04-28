class Match < ApplicationRecord
  has_many :gameplays, dependent: :destroy
  has_many :users, through: :gameplays
  has_many :moves, -> { order(:created_at) }, dependent: :destroy

  belongs_to :winner, class_name: "User", foreign_key: :winning_user_id, optional: true
  belongs_to :draw_offerer, class_name: "User", foreign_key: :draw_offerer_id, optional: true

  enum :status, { pending: 0, active: 1, completed: 2 }, default: :pending

  validates :status, presence: true

  after_update_commit -> { broadcast_refresh_to "match_#{id}" }

  def white_gameplay
    gameplays.find_by(side: :white)
  end

  def black_gameplay
    gameplays.find_by(side: :black)
  end

  def white
    white_gameplay&.user
  end

  def black
    black_gameplay&.user
  end

  def name
    self[:name] || "#{white&.username} vs #{black&.username}"
  end

  def side_of(user)
    return :white if white == user
    return :black if black == user
  end

  def opponent_of(user)
    return black if white == user
    return white if black == user
  end

  def side_to_move
    moves.count.even? ? :white : :black
  end

  def turn_of?(user)
    side_to_move == side_of(user)
  end

  def board
    @board ||= build_board
  end

  def build_board
    b = Chess::Board.new
    # Query directly so we never include unsaved moves built on this instance
    Move.where(match_id: id).order(:created_at).each { |mv| b.apply_move!(mv) }
    b
  end

  def start!(challenger)
    update!(status: :active)
    broadcast_game_state
  end

  def resign!(user)
    update!(
      status: :completed,
      result: "Resigned",
      winning_user_id: opponent_of(user)&.id
    )
    broadcast_game_state
  end

  def offer_draw!(user)
    update!(draw_offerer_id: user.id)
  end

  def accept_draw!
    update!(status: :completed, result: "Draw", draw_offerer_id: nil)
    broadcast_game_state
  end

  def decline_draw!
    update!(draw_offerer_id: nil)
  end

  def checkmate_by!(side)
    winner_user = side == :white ? white : black
    update!(status: :completed, result: "Checkmate", winning_user_id: winner_user&.id)
    broadcast_game_state
  end

  def outcome
    return "In Progress" if active?
    return "Waiting for opponent" if pending?
    case result
    when "Checkmate" then "Checkmate — #{winner&.username} wins"
    when "Resigned"  then "#{winner&.username} wins by resignation"
    when "Draw"      then "Draw"
    else result
    end
  end

  def self.start!(white_user:, black_user:)
    transaction do
      match = create!(status: :active)
      match.gameplays.create!(user: white_user, side: :white)
      match.gameplays.create!(user: black_user, side: :black)
      match
    end
  end

  private

  def broadcast_game_state
    broadcast_refresh_to "match_#{id}"
  end
end
