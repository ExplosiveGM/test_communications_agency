FROM ruby:3.4.8
RUN apt-get update && apt-get install -y \
    build-essential \
    libpq-dev \
    curl \
    git \
    && rm -rf /var/lib/apt/lists/*

RUN useradd -m -u 1000 app
USER app

WORKDIR /app
COPY --chown=app:app Gemfile Gemfile.lock ./
RUN bundle config set without 'development test' && \
    bundle install --jobs=$(nproc) --retry=3
COPY --chown=app:app . .
EXPOSE 3000

# Команда запуска
CMD ["bundle", "exec", "rails", "server", "-b", "0.0.0.0", "-p", "3000"]