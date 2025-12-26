# frozen_string_literal: true

class ProfileController < ApplicationController
  def update
    user = Profiles::Update.run!(params.merge(user: current_user))
    render(json: UserResource.new(user))
  end

  def destroy
    current_user.destroy!
    render(json: UserResource.new(current_user))
  end
end
