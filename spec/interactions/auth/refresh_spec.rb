# frozen_string_literal: true

require "rails_helper"

describe Auth::Refresh, type: :interaction do
  describe "errors" do
    subject(:interaction) { described_class.run(inputs) }

    context "when inputs are blank" do
      let(:inputs) { {} }

      it "returns error" do
        expect(interaction.errors[:refresh_token]).to(include("is required"))
      end
    end

    context "when token not found" do
      let(:inputs) do
        {
          refresh_token: "123456789",
        }
      end

      it "raises error" do
        expect { interaction }.to(raise_error(ActiveRecord::RecordNotFound))
      end
    end

    context "when token exists but is outdated" do
      let(:inputs) do
        { refresh_token: "123465789" }
      end

      let(:user) { create(:user) }
      let!(:refresh_token) { create(:refresh_token, user: user, token: inputs[:refresh_token], expires_at: 5.minutes.ago) } # rubocop:disable RSpec/LetSetup

      it "raises error" do
        expect { interaction }.to(raise_error(ActiveRecord::RecordNotFound))
      end
    end
  end

  describe "valid execution" do
    subject(:interaction) { described_class.run!(inputs) }

    let(:inputs) do
      { refresh_token: "123456789" }
    end

    let(:user) { create(:user) }
    let!(:refresh_token) do # rubocop:disable RSpec/LetSetup
      create(:refresh_token, user: user, token: inputs[:refresh_token], expires_at: 15.minutes.since)
    end

    let(:new_jwt_token) do
      TokenManager::JwtToken.new(token: "new_access_token", expires_at: 15.minutes.since)
    end

    before do
      allow(TokenManager).to(receive(:generate_access_token).with(user.id)).and_return(new_jwt_token)
    end

    it "creates access token" do
      expect(interaction).to(eq(access_token: "new_access_token"))
    end
  end
end
