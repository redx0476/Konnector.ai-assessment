class BatchesController < ApplicationController
  before_action :set_batch, only: [ :show, :edit, :update, :destroy, :students ]
  before_action :set_course, only: [ :new, :create ]

  def index
    authorize Batch
    @batches = policy_scope(Batch).includes(course: :school).order(start_date: :desc)

    # Filter by course if param present
    if params[:course_id].present?
      @batches = @batches.where(course_id: params[:course_id])
    end

    # Filter by status
    case params[:status]
    when "active"
      @batches = @batches.active
    when "upcoming"
      @batches = @batches.upcoming
    when "past"
      @batches = @batches.past
    end
  end

  def show
    authorize @batch
    @enrollments = @batch.enrollments.includes(:student, :approved_by).order(created_at: :desc)
    @pending_enrollments = @enrollments.pending
    @approved_enrollments = @enrollments.approved
  end

  def new
    authorize Batch
    @batch = @course.batches.build
  end

  def create
    authorize Batch
    @batch = @course.batches.build(batch_params)

    if @batch.save
      redirect_to @batch, notice: "Batch was successfully created."
    else
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @batch
  end

  def update
    authorize @batch

    if @batch.update(batch_params)
      redirect_to @batch, notice: "Batch was successfully updated."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @batch
    @batch.destroy
    redirect_to batches_url, notice: "Batch was successfully deleted."
  end

  def students
    authorize @batch, :students?

    if current_user.student?
      # Check if student is enrolled and approved
      enrollment = @batch.enrollments.find_by(student: current_user, status: :approved)
      unless enrollment
        redirect_to @batch, alert: "You must be enrolled in this batch to view students."
        return
      end

      # Show approved students with their progress
      @students_with_progress = @batch.enrollments.approved.includes(:student).map do |e|
        {
          student: e.student,
          enrollment: e,
          progress: e.progress || 0
        }
      end
    else
      # Admin and SchoolAdmin see all approved students
      @students_with_progress = @batch.enrollments.approved.includes(:student).map do |e|
        {
          student: e.student,
          enrollment: e,
          progress: e.progress || 0
        }
      end
    end
  end

  private

  def set_batch
    @batch = Batch.find(params[:id])
  end

  def set_course
    if params[:course_id]
      @course = Course.find(params[:course_id])
    elsif current_user.school_admin?
      @course = current_user.school.courses.first
      redirect_to courses_path, alert: "Please create a course first." unless @course
    else
      redirect_to courses_path, alert: "Please select a course first."
    end
  end

  def batch_params
    params.require(:batch).permit(:name, :start_date, :end_date, :max_students)
  end
end
