class MovesController < ApplicationController
  before_action :require_authentication
  before_action :set_match

  def create
    @move = @match.moves.build(move_params.merge(user: current_user))

    if @move.save
      check_game_end
      head :no_content
    else
      redirect_to @match, alert: @move.errors.full_messages.to_sentence
    end
  end

  private

  def set_match
    @match = Match.find(params[:match_id])
  end

  def move_params
    params.require(:move).permit(:from_coord, :to_coord, :promotion_choice)
  end

  def check_game_end
    board = @match.reload.board
    side  = @match.side_to_move

    if board.checkmate?(side)
      @match.checkmate_by!(side == :white ? :black : :white)
    elsif board.stalemate?(side)
      @match.update!(status: :completed, result: "Stalemate")
    end
  end
end
