class EmployeeController < ApplicationController
  before_action :authenticate_user!
  before_action :require_admin, except: [:show]

  def dashboard
    @total_employees = Employee.count
    @total_departments = Department.count
    @recent_employees = Employee.order(created_at: :desc).limit(5)
  end

  def index
    @employee = Employee.new
    @departments = Department.all

    employees = Employee.all

    if params[:search].present?
      employees = employees.where(
        "name LIKE ? OR email LIKE ?",
        "%#{params[:search]}%",
        "%#{params[:search]}%"
      )
    end

    @pagy, @employees = pagy(employees, items: 5)
  end

  def show
    @employee = Employee.find(params[:id])

    unless current_user.role == "admin" ||
           current_user.employee_id == @employee.id
      if current_user.employee_id.present?
        redirect_to employee_path(current_user.employee_id),
                    alert: "Access denied"
      else
        redirect_to new_user_session_path,
                    alert: "Access denied"
      end
    end
  end

  def new
    @employee = Employee.new
    @departments = Department.all
  end

  def create
    user = nil

    Employee.transaction do
      @employee = Employee.create!(employee_params)

      temporary_password = generate_temporary_password

      user = User.create!(
        name: @employee.name,
        email: @employee.email,
        employee_id: @employee.id,
        role: "employee",
        password: temporary_password,
        password_confirmation: temporary_password,
        must_change_password: true,
      )
    end

    user.send_reset_password_instructions

    redirect_to employee_index_path,
                notice: "Employee created. Password setup email sent."
  rescue ActiveRecord::RecordInvalid => e
    @employee = e.record.is_a?(Employee) ? e.record : Employee.new(employee_params)
    @departments = Department.all
    flash.now[:alert] = "Account creation failed: #{e.message}"

    render :new, status: :unprocessable_entity
  end

  def edit
    @employee = Employee.find(params[:id])
    @departments = Department.all
  end

  def update
    @employee = Employee.find(params[:id])
    @departments = Department.all

    Employee.transaction do
      @employee.update!(employee_params)
      if @employee.user.present?
        @employee.user.update!(name: @employee.name, email: @employee.email)
      end
    end

    redirect_to employee_index_path, notice: "Data successfully updated!"
  rescue ActiveRecord::RecordInvalid => e
    flash.now[:alert] = "Update failed: #{e.message}"
    render :edit, status: :unprocessable_entity
  end

  def destroy
    @employee = Employee.find(params[:id])
    @employee.destroy
    redirect_to employee_index_path, status: :see_other, notice: "Employee deleted."
  end

  private

  def employee_params
    params.require(:employee).permit(
      :name, :email, :phone, :designation, :profile_image, :department_id
    )
  end

  def generate_temporary_password
    required = [
      ("A".."Z").to_a.sample(random: SecureRandom),
      ("a".."z").to_a.sample(random: SecureRandom),
      ("0".."9").to_a.sample(random: SecureRandom),
      %w[! @ # $ % & *].sample(random: SecureRandom),
    ]
    (required + SecureRandom.alphanumeric(8).chars).shuffle(random: SecureRandom).join
  end
end
