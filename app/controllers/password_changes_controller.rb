class PasswordChangesController < ApplicationController
  before_action :authenticate_user!

  def new
  end

  def update
    if current_user.update_with_password(password_params)
      current_user.update!(must_change_password: false)
      bypass_sign_in(current_user)

      redirect_to after_sign_in_path_for(current_user),
                  notice: "Password changed successfully!"
    else
      flash.now[:alert] = current_user.errors.full_messages.join(", ")
      render :new, status: :unprocessable_entity
    end
  end

  private

  def password_params
    params.require(:user).permit(
      :current_password,
      :password,
      :password_confirmation
    )
  end
end
