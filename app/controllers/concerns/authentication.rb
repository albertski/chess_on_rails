module Authentication
  extend ActiveSupport::Concern

  included do
    before_action :authenticate
  end

  private

  def authenticate
    if (token = cookies.signed[:session_token])
      session = Session.find_by(token: token)
      if session
        Current.session = session
        Current.user = session.user
      end
    end
  end

  def require_authentication
    redirect_to login_path, alert: "Please sign in to continue" unless Current.user
  end

  def require_no_authentication
    redirect_to root_path if Current.user
  end

  def login(user)
    session = user.sessions.create!(
      ip_address: request.remote_ip,
      user_agent: request.user_agent
    )
    cookies.signed.permanent[:session_token] = { value: session.token, httponly: true }
    Current.session = session
    Current.user = user
  end

  def logout
    Current.session&.destroy
    cookies.delete(:session_token)
    Current.session = nil
    Current.user = nil
  end
end
