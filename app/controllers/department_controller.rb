class DepartmentController < ApplicationController
  before_action :require_login
  before_action :require_admin

  def index
    @department = Department.new
    @departments = Department.all
  end

  def show
    @department = Department.find(params[:id])
  end

  def new
    @department = Department.new
  end

  def edit
    @department = Department.find(params[:id])
  end

  def update
    @department = Department.find(params[:id])

    if @department.update(department_params)
      redirect_to department_index_path
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def create
    @department = Department.new(department_params)

    if @department.save
      redirect_to department_index_path
    else
      @departments = Department.all
      render :index, status: :unprocessable_entity
    end
  end

  def destroy
    @department = Department.find(params[:id])

    if @department.destroy
      redirect_to department_index_path, status: :see_other, notice: "Department deleted."
    else
      redirect_to department_index_path, status: :see_other, alert: @department.errors.full_messages.to_sentence
    end
  end

  private

  def department_params
    params.require(:department).permit(:department_name, :description)
  end
end
