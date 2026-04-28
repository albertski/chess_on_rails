class ApplicationController < ActionController::Base
  allow_browser versions: :modern
  stale_when_importmap_changes

  include Authentication

  helper_method :current_user

  private

  def current_user
    Current.user
  end
end
