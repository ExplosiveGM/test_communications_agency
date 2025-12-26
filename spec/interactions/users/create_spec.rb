# frozen_string_literal: true

require "rails_helper"

describe Users::Create, type: :interaction do
  describe "errors" do
    subject(:interaction) { described_class.run(inputs) }

    context "when inputs are blank" do
      let(:inputs) { {} }

      it "returns errors" do
        expect(interaction.errors[:email]).to(include("is required"))
        expect(interaction.errors[:password]).to(include("is required"))
      end
    end
  end

  describe "Valid execution" do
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
