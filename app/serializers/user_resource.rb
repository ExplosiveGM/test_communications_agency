# frozen_string_literal: true

class UserResource
  include Alba::Resource

  attributes :id, :email, :posts_count
end
