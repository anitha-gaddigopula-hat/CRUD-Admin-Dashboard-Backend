class ApplicationController < ActionController::API
  before_action :authorize_request

  private
  # when Admin logs in through frontend or postman, login method of auth_controller executes & sends encoded token.
  # then client stores it in local storage. And client sends protected (any api request except login)api request with token (Every API require token except login)
  # then authorize_request runs and decodes, finds admin and sets @current_admin, Returns 401 if anything fails

  def authorize_request
    header = request.headers["Authorization"]
    token = header.split(" ").last if header

    decoded = JwtService.decode(token)

    if decoded
      @current_admin = Admin.find(decoded[:admin_id])
    else
      render json: { error: "Unauthorized" }, status: :unauthorized
    end
  end
end
