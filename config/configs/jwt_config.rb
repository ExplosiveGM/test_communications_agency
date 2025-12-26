# frozen_string_literal: true

class JwtConfig < BaseConfig
  attr_config :access_secret,
    :refresh_secret,
    access_ttl: 15.minutes,
    refresh_ttl: 7.days
end
