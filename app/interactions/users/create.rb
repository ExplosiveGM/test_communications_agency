# frozen_string_literal: true

module Users
  class Create < ::ApplicationInteraction
    string :email
    string :password

    def execute
      User.create!(email: email, password: password)
    end
  end
end
