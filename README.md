# Momentum API

Rails API-only application.

## Stack

| Tool        | Version  |
|-------------|----------|
| Ruby        | 4.0.10   |
| Rails       | 8.1.4.1  |
| PostgreSQL  | 19.0     |
| Redis       | 8.12.2   |
| Sidekiq     | 8.1      |
| sidekiq-cron| 2.4      |
| RSpec       | rspec-rails 8.1 |

## Running

```sh
docker compose up
```

Services:

- `web` – Rails API on http://localhost:3000 (runs `db:prepare` on start)
- `sidekiq` – background jobs and cron
- `db` – PostgreSQL
- `redis` – Redis for Sidekiq

Health check: http://localhost:3000/up
Sidekiq dashboard (development only): http://localhost:3000/sidekiq

## Tests

```sh
docker compose exec -e RAILS_ENV=test web bundle exec rspec
```

## Background jobs & cron

- Jobs live in `app/jobs` (Active Job, backed by Sidekiq).
- Queues are configured in `config/sidekiq.yml`.
- Cron jobs are defined in `config/schedule.yml` (loaded by Sidekiq on startup).

## Useful commands

```sh
docker compose exec web bin/rails console
docker compose exec web bin/rails generate model Foo name:string
docker compose exec web bin/rails db:migrate
docker compose exec web bin/rubocop
```
