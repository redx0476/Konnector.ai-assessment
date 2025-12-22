class SchoolsController < ApplicationController
  before_action :set_school, only: [ :show, :edit, :update, :destroy ]

  def index
    authorize School
    @schools = policy_scope(School).order(created_at: :desc)
  end

  def show
    authorize @school
    @courses = @school.courses.order(created_at: :desc)
    @batches = @school.batches.order(start_date: :desc).limit(10).includes(:course)
    @school_admins = @school.school_admins
  end

  def new
    authorize School
    @school = School.new
  end

  def create
    authorize School
    @school = School.new(school_params)

    if @school.save
      redirect_to @school, notice: "School was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @school
  end

  def update
    authorize @school

    if @school.update(school_params)
      redirect_to @school, notice: "School was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @school
    @school.destroy
    redirect_to schools_url, notice: "School was successfully deleted."
  end

  private

  def set_school
    @school = School.find(params[:id])
  end

  def school_params
    params.require(:school).permit(:name, :address, :contact_email, :contact_phone)
  end
end
