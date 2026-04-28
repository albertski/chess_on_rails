module Chess
  class Board
    POSITIONS = Position.all

    attr_reader :en_passant_square

    def initialize
      @squares = {}
      @en_passant_square = nil
      setup_pieces
    end

    def initialize_copy(orig)
      super
      @squares = orig.instance_variable_get(:@squares).dup
    end

    def [](pos)
      return nil if pos.nil?
      pos = Position.new(pos.to_s) unless pos.is_a?(Position)
      @squares[pos.to_sym]
    end

    def []=(pos, piece)
      pos = Position.new(pos.to_s) unless pos.is_a?(Position)
      if piece
        @squares[pos.to_sym] = piece
      else
        @squares.delete(pos.to_sym)
      end
    end

    def index(piece)
      sym = @squares.key(piece)
      sym && Position.new(sym.to_s)
    end

    def apply_move!(move)
      from = Position.new(move.from_coord.to_s)
      to   = Position.new(move.to_coord.to_s)
      piece = self[from]
      return unless piece

      @en_passant_square = nil

      if piece.function == :pawn
        rank_diff = to.rank_num - from.rank_num
        if rank_diff.abs == 2
          ep_rank = piece.side == :white ? from.rank_num + 1 : from.rank_num - 1
          @en_passant_square = Position.new("#{from.file}#{ep_rank}")
        end

        if to == @en_passant_square && from.file != to.file
          captured_rank = piece.side == :white ? to.rank_num - 1 : to.rank_num + 1
          self[Position.new("#{to.file}#{captured_rank}")] = nil
        end

        if move.promotion_choice.present?
          piece = promote(piece, move.promotion_choice)
        end
      end

      if piece.function == :king && (to.file_index - from.file_index).abs == 2
        handle_castling(piece, from, to)
      end

      self[from] = nil
      self[to]   = piece

      piece.has_moved = true if piece.respond_to?(:has_moved=)
      piece
    end

    def in_check?(side)
      king_pos = POSITIONS.find { |p| self[p]&.function == :king && self[p]&.side == side }
      return false unless king_pos

      POSITIONS.any? do |pos|
        piece = self[pos]
        piece && piece.side != side && piece.allowed_moves(self).include?(king_pos)
      end
    end

    def checkmate?(side)
      return false unless in_check?(side)
      no_legal_moves?(side)
    end

    def stalemate?(side)
      return false if in_check?(side)
      no_legal_moves?(side)
    end

    def pieces_for(side)
      POSITIONS.filter_map { |p| self[p] if self[p]&.side == side }
    end

    private

    def no_legal_moves?(side)
      POSITIONS.none? do |pos|
        piece = self[pos]
        next unless piece&.side == side

        piece.allowed_moves(self).any? do |dest|
          test = dup
          test[pos]   = nil
          test[dest]  = piece
          !test.in_check?(side)
        end
      end
    end

    def handle_castling(king, from, to)
      if to.file == "g"
        rook_from = Position.new("h#{from.rank}")
        rook_to   = Position.new("f#{from.rank}")
      else
        rook_from = Position.new("a#{from.rank}")
        rook_to   = Position.new("d#{from.rank}")
      end
      rook = self[rook_from]
      self[rook_from] = nil
      self[rook_to]   = rook
    end

    def promote(pawn, choice)
      klass = case choice.downcase
      when "q" then Queen
      when "r" then Rook
      when "b" then Bishop
      when "n" then Knight
      else Queen
      end
      klass.new(pawn.side, klass.name.split("::").last.downcase.to_sym)
    end

    def setup_pieces
      place_back_rank(:white, 1)
      place_pawns(:white, 2)
      place_pawns(:black, 7)
      place_back_rank(:black, 8)
    end

    def place_back_rank(side, rank)
      self[Position.new("a#{rank}")] = Rook.new(side, :rook, :queens)
      self[Position.new("b#{rank}")] = Knight.new(side, :knight, :queens)
      self[Position.new("c#{rank}")] = Bishop.new(side, :bishop, :queens)
      self[Position.new("d#{rank}")] = Queen.new(side, :queen)
      self[Position.new("e#{rank}")] = King.new(side, :king)
      self[Position.new("f#{rank}")] = Bishop.new(side, :bishop, :kings)
      self[Position.new("g#{rank}")] = Knight.new(side, :knight, :kings)
      self[Position.new("h#{rank}")] = Rook.new(side, :rook, :kings)
    end

    def place_pawns(side, rank)
      Position::FILES.each_with_index do |file, i|
        self[Position.new("#{file}#{rank}")] = Pawn.new(side, :pawn, file.to_sym)
      end
    end
  end
end
