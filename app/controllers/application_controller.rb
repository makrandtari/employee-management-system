class ApplicationController < ActionController::Base
  allow_browser versions: :modern

  include Pagy::Backend

  before_action :check_password_change

  def require_login
    authenticate_user!
  end

  def require_admin
    unless current_user&.role == "admin"
      if current_user&.employee_id.present?
        redirect_to employee_path(current_user.employee_id),
                    alert: "Access denied"
      else
        redirect_to new_user_session_path,
                    alert: "Access denied"
      end
    end
  end

  def after_sign_in_path_for(resource)
    if resource.role == "admin"
      employee_index_path
    elsif resource.employee_id.present?
      employee_path(resource.employee_id)
    else
      sign_out(resource)
      flash.delete(:notice)
      flash[:alert] = "Employee profile not linked"
      new_user_session_path
    end
  end

  def after_sign_out_path_for(_resource_or_scope)
    new_user_session_path
  end

  private

  def check_password_change
    return unless user_signed_in?
    return unless current_user.must_change_password?

    return if controller_name == "password_changes"
    return if devise_controller? && controller_name == "sessions" && action_name == "destroy"

    redirect_to new_password_change_path,
                alert: "Please change your temporary password first."
  end
end
