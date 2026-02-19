module Api
  module V1
    class UsersController < ApplicationController
      # def index
      #   render json: User.all
      # end
      def index
        page = params[:page].to_i
        page = 1 if page < 1

        per_page = 5

        users = User.order(created_at: :desc)    # user list display in descending order
                    .limit(per_page)
                    .offset((page - 1) * per_page)  # This skips records.
        # offset((page - 1) * per_page) -->(2-1)*5 = 5 => skips 5th record.So page 2 gives users 6–10.

        total_users = User.count
        total_pages = (total_users.to_f / per_page).ceil

        render json: {
          users: users,
          currentPage: page,
          totalPages: total_pages,
          totalCount: total_users
        }
      end

      def show
        render json: User.find(params[:id])
      end

      def create
        user = User.new(user_params)
        if user.save
          render json: user, status: :created
        else
          render json: { errors: user.errors.full_messages }, status: 422
        end
      end

      def update
        user = User.find(params[:id])
        if user.update(user_params)
          render json: user
        else
          render json: { errors: user.errors.full_messages }, status: 422
        end
      end

      def destroy
        User.find(params[:id]).destroy
        render json: { message: "User deleted" }
      end

      private
      # private methods cannot be accessed as routes.

      # Strong parameters
      def user_params
        # This protects from mass assignment.Frontend must send: user {name, email,phone}
        params.require(:user).permit(:name, :email, :phone)
      end
    end
  end
end
