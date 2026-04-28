module Chess
  class Pawn < Piece
    POINT_VALUE = 1

    move_directions limit: :one

    def allowed_move?(vector, starting_rank = nil)
      return false if vector == [ 0, 0 ]

      forward = side == :white ? 1 : -1

      return true if vector == [ 0, forward ]
      return true if vector[1] == forward && vector[0].abs == 1

      start_rank = side == :white ? 2 : 7
      vector == [ 0, forward * 2 ] && starting_rank.to_i == start_rank
    end

    def obstructed?(board, mypos, vector)
      forward = side == :white ? 1 : -1

      if vector == [ 0, forward * 2 ]
        # Both intermediate and destination must be clear
        intermediate = mypos + [ 0, forward ]
        return true if board[intermediate]
        return !!board[mypos + vector]
      end

      super
    end

    def special_moves(board) = []
  end
end
