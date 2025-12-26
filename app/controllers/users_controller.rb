# frozen_string_literal: true

class UsersController < ApplicationController
  def index
    users = User.sorted_by_posts
    render(json: UserResource.new(users))
  end

  def show
    user = User.find(params[:id])
    render(json: UserResource.new(user))
  end
end
