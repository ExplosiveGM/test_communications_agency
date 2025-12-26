# frozen_string_literal: true

class RefreshToken < ApplicationRecord
  belongs_to :user

  scope :active, -> { where("expires_at >= ?", Time.current) }
end
