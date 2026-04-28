module Chess
  class Bishop < Piece
    POINT_VALUE = 3

    move_directions :diagonal, limit: :none
  end
end
