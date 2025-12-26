# frozen_string_literal: true

module Profiles
  class Update < ApplicationInteraction
    record :user

    string :old_password
    string :new_password

    def execute
      unless user.authenticate(old_password)
        errors.add(:old_password, :invalid)
        return
      end

      user.password = new_password
      user.save!
      user
    end
  end
end
