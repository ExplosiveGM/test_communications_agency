# frozen_string_literal: true

require "rails_helper"

describe Factorial do
  describe ".calculate" do
    subject { described_class.calculate(number) }

    describe "errors" do
      shared_examples "raises error about invalid input" do
        it "raises error" do
          expect { subject }.to(raise_error(StandardError, "Factorial can be calculated only for non negative integer"))
        end
      end

      context "when calculate factorial for string" do
        let(:number) { "string" }

        it_behaves_like "raises error about invalid input"
      end

      context "when calculate factorial for negative integer" do
        let(:number) { -15 }

        it_behaves_like "raises error about invalid input"
      end
    end

    describe "valid execution" do
      shared_examples "returns correct factorial" do |input, output|
        let(:number) { input }

        it { is_expected.to(eq(output)) }
      end

      it_behaves_like "returns correct factorial", 0, 1
      it_behaves_like "returns correct factorial", 1, 1
      it_behaves_like "returns correct factorial", 9, 362880
    end
  end
end
