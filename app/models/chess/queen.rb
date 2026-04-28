module Chess
  class Queen < Piece
    POINT_VALUE = 9

    move_directions :straight, :diagonal, limit: :none
  end
end
