# frozen_string_literal: true

require "rails_helper"

RSpec.describe("Auth", type: :request) do
  describe "POST /auth/sign_up" do
    let(:make_request) { post sign_up_auth_path, params: params }
    let(:params) do
      {
        email: Faker::Internet.email,
        password: "123456789",
      }
    end

    let(:response_body) do
      JSON response.body
    end

    context "when new email passed" do
      it "returns created user" do
        make_request
        expect(response.status).to(eq(200))
        expect(response_body).to(include({ "id" => be_a(Integer), "email" => params[:email], "posts_count" => 0 }))
      end
    end

    context "when user with email exists" do
      before do
        create(:user, email: params[:email])
      end

      it "returns error" do
        make_request
        expect(response.status).to(eq(422))
        expect(response_body.dig("errors", "email")).to(include("has already been taken"))
      end
    end
  end

  describe "POST /auth/sign_in" do
    let(:make_request) { post sign_in_auth_path, params: params }
    let(:params) do
      {
        email: Faker::Internet.email,
        password: "123456789",
      }
    end

    let(:response_body) do
      JSON response.body
    end

    context "when user not found" do
      it "returns tokens" do
        make_request
        expect(response.status).to(eq(404))
        expect(response_body["errors"]).to(include("Record not found"))
      end
    end

    context "when user exists" do
      before do
        create(:user, email: params[:email], password: params[:password])
      end

      it "returns tokens" do
        make_request
        expect(response.status).to(eq(200))
        expect(response_body).to(include({ "access_token" => be_a(String), "refresh_token" => be_a(String) }))
      end
    end
  end

  describe "POST /auth/refresh" do
    let(:make_request) { post refresh_auth_path, params: params }
    let(:params) do
      {
        refresh_token: "987654321",
      }
    end

    let(:response_body) do
      JSON response.body
    end

    context "when refresh token not found" do
      it "returns error" do
        make_request
        expect(response.status).to(eq(404))
        expect(response_body["errors"]).to(include("Record not found"))
      end
    end

    context "when refresh token found" do
      let(:user) { create(:user) }
      let!(:refresh_token) { create(:refresh_token, token: "987654321", user: user) } # rubocop:disable RSpec/LetSetup

      it "returns new access token" do
        make_request
        expect(response.status).to(eq(200))
        expect(response_body).to(include({ "access_token" => be_a(String) }))
      end
    end
  end
end
