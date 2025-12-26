# frozen_string_literal: true

FactoryBot.define do
  factory :refresh_token do
    transient do
      token { Faker::Lorem.sentence }
    end

    token_digest { Digest::SHA256.hexdigest(token) }
    expires_at { JwtConfig.refresh_ttl.since }
  end
end
