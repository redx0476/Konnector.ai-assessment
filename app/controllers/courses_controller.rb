# app/controllers/courses_controller.rb
class CoursesController < ApplicationController
  before_action :set_course, only: [ :show, :edit, :update, :destroy ]
  before_action :set_school, only: [ :new, :create ]

  def index
    authorize Course
    @courses = policy_scope(Course).includes(:school, :batches).order(created_at: :desc)

    # Filter by school if param present
    if params[:school_id].present?
      @courses = @courses.where(school_id: params[:school_id])
    end
  end

  def show
    authorize @course
    @batches = @course.batches.order(start_date: :desc)
  end

  def new
    authorize Course
    @course = @school.courses.build
  end

  def create
    authorize Course
    @course = @school.courses.build(course_params)

    if @course.save
      redirect_to @course, notice: "Course was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @course
  end

  def update
    authorize @course

    if @course.update(course_params)
      redirect_to @course, notice: "Course was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @course
    @course.destroy
    redirect_to courses_url, notice: "Course was successfully deleted."
  end

  private

  def set_course
    @course = Course.find(params[:id])
  end

  def set_school
    if params[:school_id]
      @school = School.find(params[:school_id])
    elsif current_user.school_admin?
      @school = current_user.school
    else
      redirect_to schools_path, alert: "Please select a school first."
    end
  end

  def course_params
    params.require(:course).permit(:name, :description, :duration_weeks)
  end
end
