# frozen_string_literal: true

class User < ApplicationRecord
  has_secure_password

  has_many :posts, dependent: :destroy
  has_many :refresh_tokens, dependent: :destroy

  scope :sorted_by_posts, -> { order(posts_count: :desc) }
end
