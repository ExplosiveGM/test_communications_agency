# frozen_string_literal: true

require "rails_helper"

describe Auth::SignUp, type: :interaction do
  describe "errors" do
    subject(:interaction) { described_class.run(inputs) }

    context "when inputs are blank" do
      let(:inputs) { {} }

      it "returns errors" do
        expect(interaction.errors[:email]).to(include("is required"))
        expect(interaction.errors[:password]).to(include("is required"))
      end
    end

    context "when user with email exists" do
      let(:user) { create(:user) }
      let(:inputs) do
        {
          email: user.email,
          password: Faker::Internet.password,
        }
      end

      it "returns error" do
        expect(interaction.errors[:email]).to(include("has already been taken"))
      end
    end
  end

  describe "valid execution" do
    subject(:interaction) { described_class.run!(inputs) }

    let(:inputs) do
      {
        email: Faker::Internet.email,
        password: Faker::Internet.password,
      }
    end

    it "creates user with expected attributes" do
      expect { interaction }.to(change(User, :count).from(0).to(1))
      expect(User.find_by(email: inputs[:email])&.authenticate(inputs[:password])).to(be_present)
    end
  end
end
