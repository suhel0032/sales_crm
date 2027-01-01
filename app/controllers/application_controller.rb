class ApplicationController < ActionController::Base
  helper_method :current_user, :logged_in?, :admin?

  

  private

  def current_user
    @current_user ||= User.find_by(id: session[:user_id])
  end

  def logged_in?
    current_user.present?
  end

  def admin?
    current_user&.role == "admin"
  end

  def require_login
    return if logged_in?

    redirect_to login_path, alert: "Please login first."
  end
end