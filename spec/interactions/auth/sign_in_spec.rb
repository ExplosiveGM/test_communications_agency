# frozen_string_literal: true

require "rails_helper"

describe Auth::SignIn, type: :interaction do
  describe "errors" do
    subject(:interaction) { described_class.run(inputs) }

    context "when inputs are blank" do
      let(:inputs) { {} }

      it "returns errors" do
        expect(interaction.errors[:email]).to(include("is required"))
        expect(interaction.errors[:password]).to(include("is required"))
      end
    end

    context "when user with email not exists" do
      let(:inputs) do
        {
          email: Faker::Internet.email,
          password: "123456789",
        }
      end

      it "raises error" do
        expect { interaction }.to(raise_error(ActiveRecord::RecordNotFound))
      end
    end

    context "when user with incorrect password" do
      let(:user) { create(:user, password: "987654321") }
      let(:inputs) do
        {
          email: user.email,
          password: "123456789",
        }
      end

      it "raises error" do
        expect { interaction }.to(raise_error(ActiveRecord::RecordNotFound))
      end
    end
  end

  describe "valid execution" do
    subject(:interaction) { described_class.run!(inputs) }

    let(:user) { create(:user, password: "123456789") }
    let(:token_digest) { Digest::SHA256.hexdigest("some_refresh_token") }

    let!(:current_refresh_token) { create(:refresh_token, user: user) } # rubocop:disable RSpec/LetSetup

    let(:inputs) do
      {
        email: user.email,
        password: "123456789",
      }
    end

    let(:current_time) { Time.zone.parse("2025-12-25T12:00:00") }

    before do
      Timecop.freeze(current_time)
      allow(TokenManager).to(receive(:generate_access_token).with(user.id)).and_return(TokenManager::JwtToken.new(token: "some_access_token", expires_at: 15.minutes.since))
      allow(TokenManager).to(receive(:generate_refresh_token).with(user.id)).and_return(TokenManager::JwtToken.new(token: "some_refresh_token", expires_at: 7.days.since))
    end

    after do
      Timecop.return
    end

    it "actualizes refresh token" do
      expect { interaction }.not_to(change(user.refresh_tokens, :count))
      expect(user.refresh_tokens.last).to(have_attributes(token_digest: token_digest, expires_at: 7.days.since))
    end

    it "returns both tokens" do
      expect(interaction).to(eq(access_token: "some_access_token", refresh_token: "some_refresh_token"))
    end
  end
end
