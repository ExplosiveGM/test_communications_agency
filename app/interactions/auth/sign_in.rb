# frozen_string_literal: true

module Auth
  class SignIn < ::ApplicationInteraction
    string :email
    string :password

    def execute
      find_user
      generate_tokens
      actualize_refresh_token

      {
        access_token: @access_token.token,
        refresh_token: @refresh_token.token,
      }
    end

    private

    attr_reader :user

    def find_user
      @user = User.find_by(email: email)

      raise ActiveRecord::RecordNotFound unless user&.authenticate(password)
    end

    def generate_tokens
      @access_token = TokenManager.generate_access_token(user.id)
      @refresh_token = TokenManager.generate_refresh_token(user.id)
    end

    def actualize_refresh_token
      ActiveRecord::Base.transaction do
        user.refresh_tokens.destroy_all
        user.refresh_tokens.create!(
          token_digest: Digest::SHA256.hexdigest(@refresh_token.token), expires_at: @refresh_token.expires_at,
        )
      end
    end
  end
end
