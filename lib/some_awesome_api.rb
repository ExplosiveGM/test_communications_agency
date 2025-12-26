# frozen_string_literal: true

class SomeAwesomeApi
  def some_endpoint(email:, password:)
    make_request(:post, "/users/create", { email: email, password: password })
  end

  private

  def make_request(http_method, endpoint, data)
    # Необходимо выяснить тип аутентификации, также возможно придется поставить количество retry и прочие настройки
    RestClient.send(
      http_method, endpoint, data, content_type: :json
    )
  rescue RestClient::ExceptionWithResponse
    # Тут отправляем информацию об ошибке в какой-нибудь Sentry
    # Дальше либо рерайзим ошибку, либо возвращаем какую-то пустую информацию
  end
end
