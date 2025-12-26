# frozen_string_literal: true

require "rails_helper"

describe TokenManager do
  describe ".generate_access_token" do
    subject(:generate_access_token) { described_class.generate_access_token(user_id) }

    let(:user_id) { 1 }
    let(:expected_payload) do
      { user_id: 1, exp: expected_expires_at.to_i }
    end
    let(:expected_expires_at) { Time.zone.parse("2025-12-25T12:15:00") }
    let(:expected_token) { JWT.encode(expected_payload, JwtConfig.access_secret, "HS256") }

    let(:current_time) { Time.zone.parse("2025-12-25T12:00:00") }

    before { Timecop.freeze(current_time) }
    after { Timecop.return }

    it "returns jwt token" do
      expect(generate_access_token).to(have_attributes(
        token: expected_token,
        expires_at: expected_expires_at,
      ))
    end
  end

  describe ".generate_refresh_token" do
    subject(:generate_refresh_token) { described_class.generate_refresh_token(user_id) }

    let(:user_id) { 99 }
    let(:expected_payload) do
      { user_id: 99, exp: expected_expires_at.to_i }
    end
    let(:expected_expires_at) { Time.zone.parse("2026-01-01T12:00:00") }
    let(:expected_token) { JWT.encode(expected_payload, JwtConfig.refresh_secret, "HS256") }

    let(:current_time) { Time.zone.parse("2025-12-25T12:00:00") }

    before { Timecop.freeze(current_time) }
    after { Timecop.return }

    it "returns jwt token" do
      expect(generate_refresh_token).to(have_attributes(
        token: expected_token,
        expires_at: expected_expires_at,
      ))
    end
  end

  describe ".decode_access_token" do
    context "when token expired" do
      subject(:decode_access_token) { described_class.decode_access_token(expired_token) }

      let(:payload) do
        {
          user_id: 999,
          exp: (current_time - 5.minutes).to_i,
        }
      end

      let(:expired_token) { JWT.encode(payload, JwtConfig.access_secret, "HS256") }
      let(:current_time) { Time.zone.parse("2025-12-25T12:00:00") }

      before { Timecop.freeze(current_time) }
      after { Timecop.return }

      it "raises error" do
        expect { decode_access_token }.to(raise_error(JWT::ExpiredSignature))
      end
    end

    context "when token valid" do
      subject(:decode_access_token) { described_class.decode_access_token(token) }

      let(:payload) do
        {
          user_id: 999,
          exp: (current_time + 15.minutes).to_i,
        }
      end

      let(:token) { JWT.encode(payload, JwtConfig.access_secret, "HS256") }
      let(:current_time) { Time.zone.parse("2025-12-25T12:00:00") }

      before { Timecop.freeze(current_time) }
      after { Timecop.return }

      it "returns correct payload" do
        expect(decode_access_token).to(eq({ "exp" => payload[:exp], "user_id" => payload[:user_id] }))
      end
    end
  end
end
