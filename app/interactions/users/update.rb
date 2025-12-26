# frozen_string_literal: true

module Users
  class Update < ApplicationInteraction
    record :user

    string :old_password
    string :new_password

    def execute
      user.update
      user.update!
    end
  end
end
