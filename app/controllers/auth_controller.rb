# frozen_string_literal: true

class AuthController < ApplicationController
  skip_before_action :authenticate!, only: [:sign_in, :sign_up, :refresh]

  def sign_up
    user = Auth::SignUp.run!(params)
    render(json: UserResource.new(user))
  end

  def sign_in
    tokens = Auth::SignIn.run!(params)
    render(json: tokens)
  end

  def refresh
    access_token = Auth::Refresh.run!(params)
    render(json: access_token)
  end

  def update_profile
  end
end
