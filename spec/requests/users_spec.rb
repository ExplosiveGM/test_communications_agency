# frozen_string_literal: true

require "rails_helper"

RSpec.describe("Users", type: :request) do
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

  describe "GET /users" do
    let(:make_request) { get users_path, headers: headers }
    let(:response_body) { JSON.parse(response.body) }

    it_behaves_like "returns error when authorization header is blank"
    it_behaves_like "returns error when token is invalid"

    context "when token is correct" do # rubocop:disable RSpec/MultipleMemoizedHelpers
      let(:headers) do
        { "Authorization" => "Bearer #{token}" }
      end

      let!(:user) { create(:user, posts: [best_post]) }
      let!(:user_with_many_posts) { create(:user, posts: [worst_post, bad_post, good_post]) }
      let!(:user_without_posts) { create(:user) }
      let(:token) { TokenManager.generate_access_token(user_without_posts.id).token }

      let(:worst_post) { build(:post) }
      let(:bad_post) { build(:post) }
      let(:good_post) { build(:post) }
      let(:best_post) { build(:post) }

      let(:response_body) { JSON(response.body) }
      let(:expected_response) do
        [
          { "id" => user_with_many_posts.id, "email" => user_with_many_posts.email, "posts_count" => 3 },
          { "id" => user.id, "email" => user.email, "posts_count" => 1 },
          { "id" => user_without_posts.id, "email" => user_without_posts.email, "posts_count" => 0 },
        ]
      end

      it "returns users sorted by posts count" do
        make_request
        expect(response.status).to(eq(200))
        expect(response_body).to(eq(expected_response))
      end
    end
  end

  describe "GET /users/:id" do
    let(:make_request) { get user_path(user_id), headers: headers }
    let(:response_body) { JSON.parse(response.body) }
    let(:user_id) { -1 }

    it_behaves_like "returns error when authorization header is blank"
    it_behaves_like "returns error when token is invalid"

    context "when token is correct" do # rubocop:disable RSpec/MultipleMemoizedHelpers
      let(:headers) do
        { "Authorization" => "Bearer #{token}" }
      end

      let(:user) { create(:user) }
      let(:token) { TokenManager.generate_access_token(user.id).token }

      let(:another_user) { create(:user) }
      let(:user_id) { another_user.id }
      let(:expected_response) {}

      it "returns user" do
        make_request
        expect(response.status).to(eq(200))
        expect(response_body).to(include("id" => another_user.id, "email" => another_user.email, "posts_count" => 0))
      end
    end
  end
end
