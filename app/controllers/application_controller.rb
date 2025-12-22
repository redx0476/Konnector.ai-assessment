class ApplicationController < ActionController::Base
  include Pundit::Authorization
  allow_browser versions: :modern

  stale_when_importmap_changes

  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?

  rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized

  private

  def user_not_authorized
    flash[:alert] = "You are not authorized to perform this action."
    redirect_to(request.referrer || root_path)
  end

  def after_sign_in_path_for(resource)
    case resource.role
    when "admin"
      admin_dashboard_path
    when "school_admin"
      school_admin_dashboard_path
    when "student"
      student_dashboard_path
    else
      root_path
    end
  rescue
    root_path
  end

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: [ :role, :school_id ])
    devise_parameter_sanitizer.permit(:account_update, keys: [ :role, :school_id ])
  end
end