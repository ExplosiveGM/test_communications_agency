# frozen_string_literal: true

class ApplicationController < ActionController::API
  before_action :authenticate!

  AuthorizationHeaderError = Class.new(StandardError)

  rescue_from JWT::DecodeError, with: :token_invalid_error
  rescue_from JWT::ExpiredSignature, with: :token_expired_error
  rescue_from ActiveRecord::RecordNotFound, with: :record_not_found
  rescue_from AuthorizationHeaderError, with: :authorization_not_found
  rescue_from ActiveInteraction::InvalidInteractionError, with: :invalid_interaction_error

  attr_reader :current_user

  def authenticate!
    authorization = request.headers["Authorization"]

    raise AuthorizationHeaderError if authorization.blank?

    token = authorization.split(" ").last
    payload = TokenManager.decode_access_token(token)

    @current_user = User.find(payload["user_id"])
  end

  def token_expired_error
    render(json: { errors: ["Token expired"] }, status: :unauthorized)
  end

  def token_invalid_error
    render(json: { errors: ["Invalid token"] }, status: :unauthorized)
  end

  def record_not_found
    render(json: { errors: ["Record not found"] }, status: :not_found)
  end

  def authorization_not_found
    render(json: { errors: ["Authorization header not found"] }, status: :unauthorized)
  end

  def invalid_interaction_error(exception)
    render(json: { errors: exception.interaction.errors }, status: :unprocessable_entity)
  end
end
