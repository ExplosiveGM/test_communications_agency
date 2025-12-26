# frozen_string_literal: true

module Auth
  class SignUp < ::ApplicationInteraction
    string :email
    string :password

    validate :user_with_email_not_exists

    def execute
      User.create!(email: email, password: password)
    end

    private

    def user_with_email_not_exists
      errors.add(:email, :taken) if User.exists?(email: email)
    end
  end
end
