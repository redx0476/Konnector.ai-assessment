class DashboardController < ApplicationController
  def index
    @user = current_user

    case @user.role
    when "admin"
      setup_admin_dashboard

    when "school_admin"
      setup_school_admin_dashboard

    when "student"
      setup_student_dashboard
    end
  end

  private

  def setup_admin_dashboard
    @schools_count = School.count
    @users_count = User.count
    @courses_count = Course.count
    @batches_count = Batch.count
    @recent_schools = School.order(created_at: :desc).limit(5)
    @recent_users = User.order(created_at: :desc).limit(10)
    @pending_enrollments_count = Enrollment.pending.count
  end

  def setup_school_admin_dashboard
    @school = @user.school
    @courses_count = @school.courses.count
    @batches_count = @school.batches.count

    @pending_enrollments = Enrollment.joins(batch: { course: :school })
    .where(courses: { school_id: @school.id })
    .where(status: :pending)
    .count

    @total_students = Enrollment.joins(batch: { course: :school })
    .where(courses: { school_id: @school.id })
    .where(status: :approved)
    .select(:student_id)
    .distinct
    .count

    @recent_enrollments = Enrollment.joins(batch: { course: :school })
    .where(courses: { school_id: @school.id })
    .order(created_at: :desc)
    .limit(10)
    .includes(:student, batch: :course)

    @recent_batches = @school.batches.order(created_at: :desc).limit(5).includes(:course)
  end

  def setup_student_dashboard
    @enrollments = @user.enrollments.includes(batch: :course).order(created_at: :desc)
    @pending_count = @enrollments.pending.count
    @approved_count = @enrollments.approved.count
    @denied_count = @enrollments.denied.count

    # Get available batches that student hasn't enrolled in
    enrolled_batch_ids = @user.enrollments.pluck(:batch_id)
    @available_batches = Batch.where("start_date > ?", Date.today)
    .where.not(id: enrolled_batch_ids)
    .order(start_date: :asc)
    .limit(10)
    .includes(course: :school)

    # Active enrollments with progress
    @active_enrollments = @enrollments.approved
    .joins(:batch)
    .where("batches.start_date <= ? AND batches.end_date >= ?",
      Date.today, Date.today)
    end
end
