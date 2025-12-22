module Api
  module V1
    class EnrollmentsController < BaseController
      before_action :set_enrollment, only: [ :show, :approve, :deny, :update_progress ]

      def index
        @enrollments = policy_scope(Enrollment).includes(:batch, :student, :approved_by)

        if params[:status].present?
          @enrollments = @enrollments.where(status: params[:status])
        end

        if current_user.school_admin?
          @enrollments = @enrollments.joins(batch: { course: :school })
                                     .where(courses: { school_id: current_user.school_id })
        elsif current_user.student?
          @enrollments = @enrollments.where(student: current_user)
        end

        render json: @enrollments.map { |e| enrollment_json(e) }
      end

      def show
        authorize @enrollment
        render json: enrollment_json(@enrollment)
      end

      def create
        authorize Enrollment

        batch = Batch.find(params[:enrollment][:batch_id])
        @enrollment = batch.enrollments.build(
          student: current_user,
          status: :pending,
          request_date: Time.current
        )

        if @enrollment.save
          render json: enrollment_json(@enrollment), status: :created
        else
          render json: { errors: @enrollment.errors.full_messages },
                 status: :unprocessable_entity
        end
      end

      def approve
        authorize @enrollment

        if @enrollment.approve!(current_user)
          render json: {
            message: "Enrollment approved successfully",
            enrollment: enrollment_json(@enrollment)
          }, status: :ok
        else
          render json: { error: "Cannot approve enrollment - batch may be full" },
                 status: :unprocessable_entity
        end
      end

      def deny
        authorize @enrollment

        if @enrollment.deny!(current_user)
          render json: {
            message: "Enrollment denied",
            enrollment: enrollment_json(@enrollment)
          }, status: :ok
        else
          render json: { error: "Cannot deny enrollment" },
                 status: :unprocessable_entity
        end
      end

      def update_progress
        authorize @enrollment

        if @enrollment.update(progress: params[:progress])
          render json: enrollment_json(@enrollment), status: :ok
        else
          render json: { errors: @enrollment.errors.full_messages },
                 status: :unprocessable_entity
        end
      end

      private

      def set_enrollment
        @enrollment = Enrollment.find(params[:id])
      end

      def enrollment_json(enrollment)
        {
          id: enrollment.id,
          status: enrollment.status,
          progress: enrollment.progress,
          request_date: enrollment.request_date,
          approved_at: enrollment.approved_at,
          student: {
            id: enrollment.student.id,
            email: enrollment.student.email
          },
          batch: {
            id: enrollment.batch.id,
            name: enrollment.batch.name,
            course: {
              id: enrollment.batch.course.id,
              name: enrollment.batch.course.name
            }
          },
          approved_by: enrollment.approved_by ? {
            id: enrollment.approved_by.id,
            email: enrollment.approved_by.email
          } : nil
        }
      end
    end
  end
end
