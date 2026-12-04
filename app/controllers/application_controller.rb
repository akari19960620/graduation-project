class ApplicationController < ActionController::Base
  add_flash_types :success, :danger
  before_action :require_login
  helper_method :current_user, :logged_in?
  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found

  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  # allow_browser versions: :modern unless Rails.env.test?
  # Changes to the importmap will invalidate the etag for HTML responses

  private

  def require_login
    unless current_user
      redirect_to new_login_path, flash: { danger: "ログインしてください" }
    end
  end

  def current_user
    @current_user ||= User.find_by(id: session[:user_id])
  end

  def logged_in?
    current_user.present?
  end

  def record_not_found
    redirect_to root_path, flash: { danger: "ページが見つかりませんでした" }
  end
end
