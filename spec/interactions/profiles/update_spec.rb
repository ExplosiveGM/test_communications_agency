# frozen_string_literal: true

require "rails_helper"

describe Profiles::Update, type: :interaction do
  describe "errors" do
    subject(:interaction) { described_class.run(inputs) }

    context "when inputs are blank" do
      let(:inputs) { {} }

      it "returns errors" do
        expect(interaction.errors[:user]).to(include("is required"))
        expect(interaction.errors[:old_password]).to(include("is required"))
        expect(interaction.errors[:new_password]).to(include("is required"))
      end
    end

    context "when old password is invalid" do
      let(:user) { create(:user, password: "123456789") }
      let(:inputs) do
        {
          user: user,
          old_password: "123456",
          new_password: "987654321",
        }
      end

      it "returns error" do
        expect(interaction.errors[:old_password]).to(include("is invalid"))
      end
    end
  end

  describe "valid execution" do
    subject(:interaction) { described_class.run!(inputs) }

    let(:user) { create(:user, password: "123456789") }
    let(:inputs) do
      { user: user, old_password: "123456789", new_password: "987654321" }
    end

    it "updates passsword for user" do
      expect(user.authenticate("123456789")).to(be_truthy)
      interaction
      expect(user.authenticate("987654321")).to(be_truthy)
    end
  end
end
