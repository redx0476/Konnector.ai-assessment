module Api
  module V1
    class BaseController < ActionController::API
      include Pundit::Authorization

      before_action :authenticate_user!

      rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized
      rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
      rescue_from ActiveRecord::RecordInvalid, with: :record_invalid

      private

      def authenticate_user!
        email = request.headers["X-User-Email"]
        @current_user = User.find_by(email: email)

        unless @current_user
          render json: { error: "Unauthorized - Please provide X-User-Email header" },
                 status: :unauthorized
        end
      end

      def current_user
        @current_user
      end

      def user_not_authorized
        render json: { error: "Forbidden - You are not authorized to perform this action" },
               status: :forbidden
      end

      def record_not_found
        render json: { error: "Record not found" }, status: :not_found
      end

      def record_invalid(exception)
        render json: { errors: exception.record.errors.full_messages },
               status: :unprocessable_entity
      end
    end
  end
end
