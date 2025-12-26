# frozen_string_literal: true

class AlterUsersAddPostsCount < ActiveRecord::Migration[8.1]
  def change
    add_column(:users, :posts_count, :integer, default: 0, null: false)
  end
end
