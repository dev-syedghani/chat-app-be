class ApplicationController < ActionController::API
  def current_user
    @current_user ||= begin
      token = request.headers['Authorization']&.split(' ')&.last
      User.find_by(token: token) if token.present?
    end
  end

  def authenticate!
    render json: { error: 'Unauthorized' }, status: :unauthorized unless current_user
  end
end
