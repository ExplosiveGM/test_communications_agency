# frozen_string_literal: true

module Auth
  class Refresh < ::ApplicationInteraction
    string :refresh_token

    def execute
      hashed_token = Digest::SHA256.hexdigest(refresh_token)

      token = RefreshToken.active.find_by!(token_digest: hashed_token)

      { access_token: TokenManager.generate_access_token(token.user_id).token }
    end
  end
end
