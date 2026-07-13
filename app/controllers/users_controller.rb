class UsersController < ApplicationController
  before_action :authenticate!

  def index
    users = User.where.not(id: current_user.id).order(:name)
    render json: users.as_json(only: %i[id name username email avatar_color])
  end
end
