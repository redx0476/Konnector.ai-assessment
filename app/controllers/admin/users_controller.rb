module Admin
  class UsersController < ApplicationController
    before_action :set_user, only: [ :edit, :update, :destroy ]
    before_action :authorize_admin

    def index
      @users = User.includes(:school).order(created_at: :desc)

      # Filter by role
      if params[:role].present?
        @users = @users.where(role: params[:role])
      end
    end

    def new
      @user = User.new
      @schools = School.all
    end

    def create
      @user = User.new(user_params)

      if @user.save
        redirect_to admin_users_path, notice: "User was successfully created."
      else
        @schools = School.all
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      @schools = School.all
    end

    def update
      # Remove password fields if blank
      if user_params[:password].blank?
        params[:user].delete(:password)
        params[:user].delete(:password_confirmation)
      end

      if @user.update(user_params.except(:password, :password_confirmation).compact)
        redirect_to admin_users_path, notice: "User was successfully updated."
      else
        @schools = School.all
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      if @user == current_user
        redirect_to admin_users_path, alert: "You cannot delete yourself."
      else
        @user.destroy
        redirect_to admin_users_path, notice: "User was successfully deleted."
      end
    end

    private

    def set_user
      @user = User.find(params[:id])
    end

    def user_params
      params.require(:user).permit(:email, :password, :password_confirmation, :role, :school_id)
    end

    def authorize_admin
      unless current_user.admin?
        redirect_to root_path, alert: "You are not authorized to access this page."
      end
    end
  end
end
