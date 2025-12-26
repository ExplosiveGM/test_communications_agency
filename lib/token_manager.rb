# frozen_string_literal: true

module TokenManager
  extend self

  JwtToken = Data.define(:token, :expires_at)

  def decode_access_token(token)
    JWT.decode(token, JwtConfig.access_secret, "HS256", verify_expiration: true)[0]
  end

  def generate_access_token(user_id)
    generate_token(user_id: user_id, secret: JwtConfig.access_secret, ttl: JwtConfig.access_ttl)
  end

  def generate_refresh_token(user_id)
    generate_token(user_id: user_id, secret: JwtConfig.refresh_secret, ttl: JwtConfig.refresh_ttl)
  end

  private

  def generate_token(user_id:, secret:, ttl:)
    expires_at = ttl.since
    payload = { user_id: user_id, exp: expires_at.to_i }

    token = JWT.encode(payload, secret, "HS256")

    JwtToken.new(token: token, expires_at: expires_at)
  end
end
