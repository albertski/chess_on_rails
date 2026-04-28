class SessionsController < ApplicationController
  skip_before_action :authenticate, only: [ :new, :create ]

  before_action :require_no_authentication, only: [ :new, :create ]

  def new
  end

  def create
    user = User.find_by(email: params[:email].to_s.strip.downcase)

    if user&.authenticate(params[:password])
      login(user)
      redirect_to root_path, notice: "Welcome back, #{user.username}!"
    else
      flash.now[:alert] = "Invalid email or password"
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    logout
    redirect_to login_path, notice: "You have been signed out"
  end
end
