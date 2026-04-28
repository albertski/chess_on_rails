class RegistrationsController < ApplicationController
  skip_before_action :authenticate, only: [ :new, :create ]

  before_action :require_no_authentication, only: [ :new, :create ]

  def new
    @user = User.new
  end

  def create
    @user = User.new(registration_params)

    if @user.save
      login(@user)
      redirect_to root_path, notice: "Welcome to Chess on Rails, #{@user.username}!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def registration_params
    params.expect(user: [ :email, :username, :password, :password_confirmation ])
  end
end
