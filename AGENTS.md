# Agent Rules

This is a Rails 8.1 business app. Keep it one understandable process with one
database until a named reason says otherwise.

## Commands

| Command | What it does |
|---|---|
| `bin/setup` | Installs gems and prepares the databases. Needs PostgreSQL running. |
| `bin/dev` | Runs the web server and the Tailwind watcher on `PORT` (default 3000). |
| `bin/rails test` | Model, controller, and mailer tests. |
| `bin/rails test:system` | Browser tests in headless Chrome. |
| `bin/ci` | Everything CI runs: setup, RuboCop, gem audit, importmap audit, Brakeman, tests, seeds, system tests. |

A change is done when `bin/ci` passes. Report the step lines it printed. Do not
report a check you did not run.

## Where things live

- PostgreSQL is the only write authority. Solid Queue, Solid Cache, and Solid
  Cable each keep their tables in their own PostgreSQL database
  (`config/database.yml`).
- Sign-in comes from the Rails authentication generator:
  `app/controllers/concerns/authentication.rb`. Every controller requires a
  signed-in user unless it calls `allow_unauthenticated_access`.
  `Current.user` is the signed-in user.
- Sign-up is `RegistrationsController`. Password reset is
  `PasswordsController` and `PasswordsMailer`.
- The signed-in home page is `DashboardController#show`. Replace it with the
  first real feature.
- Deploy is Kamal 2 with Thruster (`config/deploy.yml`). PostgreSQL runs as a
  Kamal accessory on the same server.

## Defaults

- Use Rails generators and framework-native components first.
- Keep the UI on Hotwire (Turbo and Stimulus through importmap).
- Keep jobs, cache, and Action Cable on the Solid adapters.
- Fix a bug by writing a test that fails on it first.
- Prefer model and request tests. Add one system test per user journey.

## Before launch

Do all four before a real user signs in.

- **SSL:** set `proxy.ssl: true` and `proxy.host` in `config/deploy.yml`, and
  turn on `config.assume_ssl` and `config.force_ssl` in
  `config/environments/production.rb`. Until then the session cookie has no
  `Secure` flag and travels over plain HTTP. `force_ssl` adds the flag to every
  cookie.
- **Email:** set SMTP in `config/environments/production.rb`. Password reset
  mail is not delivered without it.
- **Backups:** the PostgreSQL accessory keeps its data in a directory on the
  app server. Copy a daily `pg_dump` of all four databases off the server, and
  restore one copy into a scratch database once to prove it works.
- **Monitoring:** point an uptime check at `/up`, and send exceptions to a
  place someone reads.

## Known tradeoffs

- Sign-up answers "Email address has already been taken", so anyone can check
  whether an address has an account. Sign-in and password reset do not reveal
  this. Sign-up is limited to 10 attempts per 3 minutes per IP. If account
  existence must stay private, change sign-up to an email confirmation flow
  that answers the same way for new and existing addresses.
- Sessions do not expire on the server. A session lasts until sign-out. Add an
  age check in `find_session_by_cookie` if users must sign in again after a
  set time.

## Add when

- **Image variants:** add `image_processing` 2.0.3 or later, after
  `bin/rails active_storage:install`. Versions before 2.0.3 have critical
  security advisories.
- **Slow requests caused by jobs:** move jobs to `servers.job` in
  `config/deploy.yml`.
- **Files that do not belong on the server disk:** point Active Storage at R2
  or S3.
- **Search:** add a search service only after PostgreSQL full-text search is
  measured as too slow.

## Avoid by default

- A separate JavaScript frontend, GraphQL, or an API-only split
- Redis, Sidekiq, Devise, or a second job or cache system
- Writing the same record to two databases

## Known workaround

`test/application_system_test_case.rb` patches Capybara 3.40 so that session
reset works on Chrome 158 and later
([teamcapybara/capybara#2865](https://github.com/teamcapybara/capybara/issues/2865)).
The fix is merged upstream but not released. Remove the patch when you upgrade
Capybara past 3.40.0, then run `bin/rails test:system`.

## Deploy

- First time: `bin/kamal setup`. Every release after that: `bin/kamal deploy`.
- `.kamal/secrets` reads `RAILS_MASTER_KEY` from `config/master.key` and
  `BORING_BUSINESS_DATABASE_PASSWORD` from your shell environment.
- Never commit `config/master.key` or a real secret.
