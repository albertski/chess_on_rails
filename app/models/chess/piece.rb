module Chess
  class Piece
    attr_accessor :side, :function, :discriminator

    class << self
      attr_accessor :move_vectors, :moves_unlimited

      def move_directions(*args)
        @move_vectors = []
        @move_vectors.concat([ [ 1, 0 ], [ -1, 0 ], [ 0, 1 ], [ 0, -1 ] ]) if args.include?(:straight)
        @move_vectors.concat([ [ 1, 1 ], [ -1, 1 ], [ 1, -1 ], [ -1, -1 ] ]) if args.include?(:diagonal)
        @moves_unlimited = args.last.is_a?(Hash) && args.last[:limit] == :none
      end
    end

    def initialize(side, function, discriminator = nil)
      @side = side
      @function = function
      @discriminator = discriminator
    end

    def self.allowed_move?(vector, starting_rank = nil)
      return false if vector == [ 0, 0 ]
      return move_vectors.include?(vector) unless moves_unlimited

      move_vectors.each do |dir|
        1.upto(8) do |n|
          return true if vector == [ dir[0] * n, dir[1] * n ]
        end
      end
      false
    end

    def allowed_move?(vector, starting_rank = nil)
      self.class.allowed_move?(vector, starting_rank)
    end

    def special_moves(board) = []

    def allowed_moves(board)
      mypos = board.index(self)
      raise ArgumentError, "Piece not on board" unless mypos

      moves = []
      Board::POSITIONS.each do |sq|
        vec = sq - mypos
        if allowed_move?(vec, mypos.rank) && !obstructed?(board, mypos, vec)
          moves << sq
        end
      end
      moves + special_moves(board)
    end

    def obstructed?(board, mypos, vector)
      return false if function == :knight

      if function == :pawn
        dest = board[mypos + vector]
        if vector[0] == 0
          return !!dest
        else
          return false if (mypos + vector) == board.en_passant_square
          return true unless dest && dest.side != side
        end
      end

      steps = walk_vector(vector)
      steps.each_with_index do |step, i|
        dest = board[mypos + step]
        if dest
          return step != vector || dest.side == side
        end
      end
      false
    end

    def board_id
      prefix = discriminator ? "#{discriminator.to_s[0]}_" : ""
      "#{prefix}#{img_name}"
    end

    def img_name = "#{function}_#{side.to_s[0]}"

    def abbrev
      letter = case function
      when :pawn   then "p"
      when :knight then "n"
      else function.to_s[0]
      end
      side == :white ? letter.upcase : letter.downcase
    end

    def point_value = self.class::POINT_VALUE

    def inspect = board_id
    def to_s    = inspect
    def ==(other) = other.is_a?(Piece) && function == other.function && side == other.side && discriminator == other.discriminator

    private

    def walk_vector(vector)
      steps = []
      dir = [ vector[0] <=> 0, vector[1] <=> 0 ]
      i = 1
      loop do
        step = [ dir[0] * i, dir[1] * i ]
        steps << step
        break if step == vector
        i += 1
      end
      steps
    end
  end
end
