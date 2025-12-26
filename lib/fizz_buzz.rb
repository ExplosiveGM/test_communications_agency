# frozen_string_literal: true

module FizzBuzz
  extend self

  def run(number)
    # У нас есть 2 противоречащих условия. Мы должны принимать целое число n и возвращать [1, ...]
    # Тут есть 2 варианта, либо мы подгоняем под ответ, тогда мы принимаем n = (1..)
    # Либо мы разрешаем принимать даже отрицательные числа, но тогда будем возвращать пустой массив.
    # В данном случае я подогнал под ответ
    raise StandardError, "Integer >= 1 should be passed" if !number.is_a?(Integer) || number < 1

    (1..number).map do |num|
      next "FizzBuzz" if num % 15 == 0
      next "Fizz" if num % 3 == 0
      next "Buzz" if num % 5 == 0

      num
    end
  end
end
