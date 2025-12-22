class EnrollmentsController < ApplicationController
  before_action :set_enrollment, only: [ :show, :approve, :deny, :update_progress ]
  before_action :set_batch, only: [ :create ]

  def index
    @enrollments = policy_scope(Enrollment).includes(:batch, :student, :approved_by)
                                           .order(created_at: :desc)

    # Filter by status if provided
    if params[:status].present?
      @enrollments = @enrollments.where(status: params[:status])
    end

    # For school admins, filter to their school
    if current_user.school_admin?
      @enrollments = @enrollments.joins(batch: { course: :school })
                                 .where(courses: { school_id: current_user.school_id })
    end

    # For students, filter to their own enrollments
    if current_user.student?
      @enrollments = @enrollments.where(student: current_user)
    end
  end

  def show
    authorize @enrollment
  end

  def create
    authorize Enrollment

    @enrollment = @batch.enrollments.build(
      student: current_user,
      status: :pending,
      request_date: Time.current
    )

    if @enrollment.save
      redirect_to @enrollment, notice: "Enrollment request submitted successfully."
    else
      redirect_to @batch, alert: @enrollment.errors.full_messages.join(", ")
    end
  end

  def approve
    authorize @enrollment

    if @enrollment.approve!(current_user)
      respond_to do |format|
        format.html { redirect_to @enrollment, notice: "Enrollment approved successfully." }
        format.json { render json: { message: "Enrollment approved" }, status: :ok }
      end
    else
      respond_to do |format|
        format.html { redirect_to @enrollment, alert: "Cannot approve enrollment. Batch may be full." }
        format.json { render json: { error: "Cannot approve enrollment" }, status: :unprocessable_entity }
      end
    end
  end

  def deny
    authorize @enrollment

    if @enrollment.deny!(current_user)
      respond_to do |format|
        format.html { redirect_to @enrollment, notice: "Enrollment denied." }
        format.json { render json: { message: "Enrollment denied" }, status: :ok }
      end
    else
      respond_to do |format|
        format.html { redirect_to @enrollment, alert: "Cannot deny enrollment." }
        format.json { render json: { error: "Cannot deny enrollment" }, status: :unprocessable_entity }
      end
    end
  end

  def update_progress
    authorize @enrollment

    if @enrollment.update(progress: params[:progress])
      respond_to do |format|
        format.html { redirect_to @enrollment, notice: "Progress updated successfully." }
        format.json { render json: @enrollment, status: :ok }
      end
    else
      respond_to do |format|
        format.html { redirect_to @enrollment, alert: @enrollment.errors.full_messages.join(", ") }
        format.json { render json: { errors: @enrollment.errors }, status: :unprocessable_entity }
      end
    end
  end

  private

  def set_enrollment
    @enrollment = Enrollment.find(params[:id])
  end

  def set_batch
    @batch = Batch.find(params[:batch_id])
  end

  def enrollment_params
    params.require(:enrollment).permit(:batch_id, :progress)
  end
end
