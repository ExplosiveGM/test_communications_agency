# frozen_string_literal: true

module Factorial
  extend self

  def calculate(number)
    raise StandardError, "Factorial can be calculated only for non negative integer" if !number.is_a?(Integer) || number < 0

    return 1 if number <= 1

    number * calculate(number - 1)
  end
end
