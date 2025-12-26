# frozen_string_literal: true

require "rails_helper"

RSpec.describe("Profile", type: :request) do
  shared_examples "returns error when authorization header is blank" do
    let(:headers) { {} }

    it "returns error" do
      make_request
      expect(response.status).to(eq(401))
      expect(response_body["errors"]).to(include("Authorization header not found"))
    end
  end

  shared_examples "returns error when token is invalid" do
    let(:headers) do
      { "Authorization" => "Bearer Error" }
    end

    it "returns error" do
      make_request
      expect(response.status).to(eq(401))
      expect(response_body["errors"]).to(include("Invalid token"))
    end
  end

  describe "PUT /profile" do
    let(:make_request) { put profile_path, headers: headers, params: params }
    let(:response_body) { JSON.parse(response.body) }
    let(:params) { {} }

    it_behaves_like "returns error when authorization header is blank"
    it_behaves_like "returns error when token is invalid"

    context "when token is correct" do # rubocop:disable RSpec/MultipleMemoizedHelpers
      let(:headers) do
        { "Authorization" => "Bearer #{token}" }
      end

      let(:params) do
        {
          old_password: "123456789",
          new_password: "987654321",
        }
      end

      let(:user) { create(:user, password: "123456789") }
      let(:token) { TokenManager.generate_access_token(user.id).token }

      it "returns updated profile" do
        make_request
        expect(response.status).to(eq(200))
        expect(response_body).to(include("id" => user.id, "email" => user.email, "posts_count" => 0))
        expect(user.reload.authenticate("987654321")).to(be_truthy)
      end
    end
  end

  describe "DELETE /profile" do
    let(:make_request) { delete profile_path, headers: headers }
    let(:response_body) { JSON.parse(response.body) }

    it_behaves_like "returns error when authorization header is blank"
    it_behaves_like "returns error when token is invalid"

    context "when token is correct" do
      let(:headers) do
        { "Authorization" => "Bearer #{token}" }
      end

      let!(:user) { create(:user) }
      let(:token) { TokenManager.generate_access_token(user.id).token }

      it "deletes user" do
        expect { make_request }.to(change(User, :count).from(1).to(0))
        expect(response.status).to(eq(200))
        expect(response_body).to(include("id" => user.id, "email" => user.email, "posts_count" => 0))
      end
    end
  end
end
