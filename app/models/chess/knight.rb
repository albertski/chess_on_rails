module Chess
  class Knight < Piece
    POINT_VALUE = 3

    KNIGHT_MOVES = [ [ 1, 2 ], [ -1, 2 ], [ 1, -2 ], [ -1, -2 ], [ 2, 1 ], [ -2, 1 ], [ 2, -1 ], [ -2, -1 ] ].freeze

    def self.move_vectors = KNIGHT_MOVES
    def self.moves_unlimited = false

    def allowed_move?(vector, starting_rank = nil)
      KNIGHT_MOVES.include?(vector)
    end
  end
end
