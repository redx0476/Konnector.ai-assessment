module Api
  module V1
    class SchoolsController < BaseController
      before_action :set_school, only: [ :show, :update ]

      def index
        authorize School
        @schools = policy_scope(School).order(created_at: :desc)
        render json: @schools, include: [ :courses ]
      end

      def show
        authorize @school
        render json: @school, include: [ :courses, :batches ]
      end

      def create
        authorize School
        @school = School.new(school_params)

        if @school.save
          render json: @school, status: :created
        else
          render json: { errors: @school.errors.full_messages },
                 status: :unprocessable_entity
        end
      end

      def update
        authorize @school

        if @school.update(school_params)
          render json: @school
        else
          render json: { errors: @school.errors.full_messages },
                 status: :unprocessable_entity
        end
      end

      private

      def set_school
        @school = School.find(params[:id])
      end

      def school_params
        params.require(:school).permit(:name, :address, :contact_email, :contact_phone)
      end
    end
  end
end
