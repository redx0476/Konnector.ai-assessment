module Api
  module V1
    class CoursesController < BaseController
      before_action :set_course, only: [ :show, :update ]

      def index
        authorize Course
        @courses = policy_scope(Course).includes(:school, :batches)

        if params[:school_id].present?
          @courses = @courses.where(school_id: params[:school_id])
        end

        render json: @courses, include: [ :school, :batches ]
      end

      def show
        authorize @course
        render json: @course, include: [ :school, :batches ]
      end

      def create
        authorize Course

        school = if current_user.school_admin?
                   current_user.school
        elsif params[:course][:school_id]
                   School.find(params[:course][:school_id])
        else
                   return render json: { error: "School ID required" }, status: :bad_request
        end

        @course = school.courses.build(course_params)

        if @course.save
          render json: @course, status: :created
        else
          render json: { errors: @course.errors.full_messages },
                 status: :unprocessable_entity
        end
      end

      def update
        authorize @course

        if @course.update(course_params)
          render json: @course
        else
          render json: { errors: @course.errors.full_messages },
                 status: :unprocessable_entity
        end
      end

      private

      def set_course
        @course = Course.find(params[:id])
      end

      def course_params
        params.require(:course).permit(:name, :description, :duration_weeks)
      end
    end
  end
end
