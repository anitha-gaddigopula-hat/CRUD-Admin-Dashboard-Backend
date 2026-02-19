module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authorize_request, only: [ :login ]

      def login
        admin = Admin.find_by(email: params[:admin][:email])

        if admin&.authenticate(params[:admin][:password])
          token = JwtService.encode({ admin_id: admin.id })

          render json: {
            token: token,
            admin: {
              id: admin.id,
              email: admin.email
            }
          }
        else
          render json: { error: "Invalid credentials" }, status: :unauthorized
        end
      end
    end
  end
end
