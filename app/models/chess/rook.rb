module Chess
  class Rook < Piece
    POINT_VALUE = 5

    move_directions :straight, limit: :none

    attr_accessor :has_moved

    def initialize(side, function = :rook, discriminator = nil)
      super
      @has_moved = false
    end
  end
end
