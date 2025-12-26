# frozen_string_literal: true

require "rails_helper"

describe FizzBuzz do
  describe ".run" do
    subject(:fizz_buzz) { described_class.run(number) }

    describe "errors" do
      shared_examples "raises_error" do |input|
        let(:number) { input }

        it do
          expect { fizz_buzz }.to(raise_error(StandardError, "Integer >= 1 should be passed"))
        end
      end

      it_behaves_like "raises_error", "some_string"
      it_behaves_like "raises_error", 0
      it_behaves_like "raises_error", -5
    end

    describe "valid execution" do
      context "when number is 1" do
        let(:number) { 1 }

        it { is_expected.to(eq([1])) }
      end

      context "when number is 19" do
        let(:number) { 19 }

        it do
          expect(fizz_buzz).to(eq(
            [1, 2, "Fizz", 4, "Buzz", "Fizz", 7, 8, "Fizz", "Buzz", 11, "Fizz", 13, 14, "FizzBuzz", 16, 17, "Fizz", 19],
          ))
        end
      end
    end
  end
end
