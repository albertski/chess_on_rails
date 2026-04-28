class Move < ApplicationRecord
  belongs_to :match
  belongs_to :user

  validates :from_coord, :to_coord, presence: true, format: { with: /\A[a-h][1-8]\z/ }
  validates :match, :user, presence: true
  validate :validate_move_legality, on: :create

  after_create_commit :broadcast_move

  def from_coord_sym = from_coord&.to_sym
  def to_coord_sym   = to_coord&.to_sym

  def friendly_time
    created_at&.strftime("%a %H:%M")
  end

  private

  def validate_move_legality
    return if match.nil? || user.nil?
    return if errors[:from_coord].any? || errors[:to_coord].any?
    return errors.add(:base, "Not your turn") unless match.turn_of?(user)
    return errors.add(:base, "Match is not active") unless match.active?

    # Build board from persisted moves only — `moves.build` adds this unsaved
    # record to the in-memory association, which would corrupt the board state.
    board    = match.build_board
    from_pos = Chess::Position.new(from_coord)
    to_pos   = Chess::Position.new(to_coord)

    piece = board[from_pos]
    return errors.add(:from_coord, "No piece at #{from_coord}") unless piece
    return errors.add(:from_coord, "That is not your piece") unless piece.side == match.side_of(user)

    # allowed_moves returns Position objects — must compare with a Position, not a Symbol
    unless piece.allowed_moves(board).include?(to_pos)
      errors.add(:to_coord, "#{piece.function} cannot move to #{to_coord}")
      return
    end

    test_board = board.dup
    test_board.apply_move!(self)
    if test_board.in_check?(piece.side)
      errors.add(:base, "Cannot leave your king in check")
    end
  end

  def broadcast_move
    match.gameplays.includes(:user).each do |gameplay|
      user    = gameplay.user
      channel = "match_#{match_id}_user_#{user.id}"
      broadcast_replace_to(channel, target: "chess_board",
                           partial: "matches/board",
                           locals: { match: match, player: user })
      broadcast_append_to(channel, target: "moves",
                          partial: "moves/move",
                          locals: { move: self })
    end
  end
end
