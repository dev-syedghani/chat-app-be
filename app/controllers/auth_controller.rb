class AuthController < ApplicationController
  AVATAR_COLORS = %w[#14b8a6 #06b6d4 #8b5cf6 #ec4899 #f59e0b #10b981 #3b82f6 #ef4444].freeze

  def register
    user = User.new(
      name:         params[:name],
      username:     params[:username]&.downcase&.strip,
      email:        params[:email]&.downcase&.strip,
      password:     params[:password],
      avatar_color: AVATAR_COLORS.sample
    )
    if user.save
      render json: auth_response(user), status: :created
    else
      render json: { error: user.errors.full_messages.join(', ') }, status: :unprocessable_entity
    end
  end

  def login
    user = User.find_by(username: params[:username]&.downcase&.strip) ||
           User.find_by(email:    params[:username]&.downcase&.strip)
    if user&.authenticate(params[:password])
      render json: auth_response(user)
    else
      render json: { error: 'Invalid username or password' }, status: :unauthorized
    end
  end

  def me
    authenticate!
    render json: user_json(current_user)
  end

  private

  def auth_response(user)
    { token: user.token, user: user_json(user) }
  end

  def user_json(u)
    u.as_json(only: %i[id name username email avatar_color created_at])
  end
end
