module Api
  module V1
    class BatchesController < BaseController
      before_action :set_batch, only: [ :show, :update, :students ]

      def index
        authorize Batch
        @batches = policy_scope(Batch).includes(course: :school)

        if params[:course_id].present?
          @batches = @batches.where(course_id: params[:course_id])
        end

        render json: @batches, include: [ :course ]
      end

      def show
        authorize @batch
        render json: @batch, include: [ :course, { enrollments: { include: :student } } ]
      end

      def create
        authorize Batch

        course = Course.find(params[:batch][:course_id])
        @batch = course.batches.build(batch_params)

        if @batch.save
          render json: @batch, status: :created
        else
          render json: { errors: @batch.errors.full_messages },
                 status: :unprocessable_entity
        end
      end

      def update
        authorize @batch

        if @batch.update(batch_params)
          render json: @batch
        else
          render json: { errors: @batch.errors.full_messages },
                 status: :unprocessable_entity
        end
      end

      def students
        authorize @batch, :students?

        if current_user.student?
          enrollment = @batch.enrollments.find_by(student: current_user, status: :approved)
          unless enrollment
            return render json: { error: "You must be enrolled in this batch to view students" },
                          status: :forbidden
          end
        end

        students_data = @batch.enrollments.approved.includes(:student).map do |e|
          {
            id: e.student.id,
            email: e.student.email,
            progress: e.progress || 0,
            enrollment_id: e.id
          }
        end

        render json: students_data
      end

      private

      def set_batch
        @batch = Batch.find(params[:id])
      end

      def batch_params
        params.require(:batch).permit(:name, :start_date, :end_date, :max_students)
      end
    end
  end
end
