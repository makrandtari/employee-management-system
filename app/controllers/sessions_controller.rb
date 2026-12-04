class SessionsController < ApplicationController
  def new
    @user = User.new
    if user_signed_in?
      if current_user.role == "admin"
        redirect_to employee_dashboard_path
      elsif current_user.employee_id.present?
        redirect_to employee_path(current_user.employee_id)
      else
        sign_out(current_user)
        redirect_to login_path, alert: "Employee profile not linked"
      end
    end
  end

  def create
    email = params[:email].to_s.strip.downcase
    user = User.find_by(email: email)

    if user && user.valid_password?(params[:password])
      reset_session
      sign_in(user)

      if user.role == "admin"
        redirect_to employee_index_path,
                    notice: "Admin Login Successful"
      elsif user.employee_id.present?
        redirect_to employee_path(user.employee_id),
                    notice: "Employee Login Successful"
      else
        sign_out(user)
        redirect_to login_path,
                    alert: "Employee profile not linked"
      end
    else
      flash.now[:alert] = "Invalid email or password"
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    sign_out(current_user)
    redirect_to login_path, notice: "Logged out successfully!"
  end
end
