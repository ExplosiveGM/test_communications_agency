# frozen_string_literal: true

class CreateRefreshTokens < ActiveRecord::Migration[8.1]
  def change
    create_table(:refresh_tokens) do |t|
      t.references(:user)
      t.string(:token_digest, null: false, index: { unique: true })
      t.datetime(:expires_at, null: false)
      t.timestamps
    end
  end
end
