class MatchesController < ApplicationController
  before_action :require_authentication
  before_action :set_match, only: [ :show, :resign, :offer_draw, :accept_draw, :decline_draw ]

  def index
    @my_matches   = current_user.matches.includes(:gameplays, :users, :moves).order(updated_at: :desc)
    @open_matches = Match.pending.where.not(id: current_user.match_ids).includes(:gameplays, :users)
  end

  def show
    @board = @match.board
    @moves = @match.moves.includes(:user)
  end

  def new
    @users = User.where.not(id: current_user.id)
  end

  def create
    opponent = User.find_by(username: params[:opponent_username])
    return redirect_to new_match_path, alert: "Opponent not found" unless opponent
    return redirect_to new_match_path, alert: "Cannot challenge yourself" if opponent == current_user

    @match = Match.start!(white_user: current_user, black_user: opponent)
    redirect_to @match, notice: "Game started!"
  end

  def resign
    @match.resign!(current_user)
    redirect_to @match, notice: "You resigned. Better luck next time."
  end

  def offer_draw
    @match.offer_draw!(current_user)
    redirect_to @match, notice: "Draw offer sent."
  end

  def accept_draw
    @match.accept_draw!
    redirect_to @match, notice: "Game drawn."
  end

  def decline_draw
    @match.decline_draw!
    redirect_to @match, notice: "Draw offer declined."
  end

  private

  def set_match
    @match = Match.find(params[:id])
  end
end
