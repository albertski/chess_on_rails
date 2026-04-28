module Chess
  class King < Piece
    POINT_VALUE = 0

    KING_MOVES = [ [ 1, 0 ], [ -1, 0 ], [ 0, 1 ], [ 0, -1 ], [ 1, 1 ], [ -1, 1 ], [ 1, -1 ], [ -1, -1 ] ].freeze

    attr_accessor :has_moved

    def initialize(side, function = :king, discriminator = nil)
      super
      @has_moved = false
    end

    def self.move_vectors = KING_MOVES
    def self.moves_unlimited = false

    def allowed_move?(vector, starting_rank = nil)
      KING_MOVES.include?(vector)
    end

    def special_moves(board)
      return [] if has_moved

      mypos = board.index(self)
      return [] unless mypos

      castling_moves = []

      [ :kingside, :queenside ].each do |side_name|
        rook_file = side_name == :kingside ? "h" : "a"
        rook_pos = Position.new("#{rook_file}#{mypos.rank_num}")
        rook = board[rook_pos]
        next unless rook.is_a?(Rook) && rook.side == side && !rook.has_moved

        dest_file = side_name == :kingside ? "g" : "c"
        dest = Position.new("#{dest_file}#{mypos.rank_num}")

        between_files = side_name == :kingside ? %w[f g] : %w[b c d]
        next if between_files.any? { |f| board[Position.new("#{f}#{mypos.rank_num}")] }
        next if board.in_check?(side)

        castling_moves << dest
      end

      castling_moves
    end
  end
end
