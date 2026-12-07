# Boring Business

A Rails 8 starter for business apps that a coding agent can work on without
guessing: one process, one database, sign-in on day one, and one command that
says whether a change is done.

[한국어](README.ko.md)

## What you get

| Part | Choice |
|---|---|
| Framework | Rails 8.1 on Ruby 3.4 |
| UI | Hotwire (Turbo, Stimulus) with importmap, Tailwind CSS 4 |
| Data | PostgreSQL only. Solid Queue, Solid Cache, and Solid Cable live in PostgreSQL. No Redis. |
| Accounts | Rails authentication generator, plus sign-up and password reset |
| Tests | Minitest, Capybara system tests, and `bin/ci` |
| Deploy | Kamal 2 and Thruster, with PostgreSQL as a Kamal accessory |
| Agents | `AGENTS.md`: commands, defaults, "add when" triggers, and what to avoid |

## Start

You need Ruby 3.4.13, a running PostgreSQL, and Chrome for the system tests.

```bash
git clone https://github.com/robfold/boring-business my-app
cd my-app
bin/setup
bin/dev
```

Open http://localhost:3000 and sign up.

## Check a change

```bash
bin/ci
```

It runs setup, RuboCop, the gem audit, the importmap audit, Brakeman, the
tests, the seeds, and the system tests. The change is done when every step
passes.

## Rename the app

The app is called `BoringBusiness`. Replace the four spellings in every tracked
file. This example renames it to `MyApp`:

```bash
git grep -lz -e BoringBusiness -e boring_business -e BORING_BUSINESS -e "Boring Business" \
  | xargs -0 perl -pi -e 's/BoringBusiness/MyApp/g; s/boring_business/my_app/g; s/BORING_BUSINESS/MY_APP/g; s/Boring Business/My App/g'
bin/setup
```

## Deploy

1. Run `bin/rails credentials:edit` once. It creates your own
   `config/master.key` and `config/credentials.yml.enc`. Commit the `.enc`
   file. Never commit the key.
2. Set your server IP in `config/deploy.yml` under `servers` and
   `accessories.db.host`.
3. Export `BORING_BUSINESS_DATABASE_PASSWORD` in your shell.
4. Run `bin/kamal setup` once, then `bin/kamal deploy` for every release.

Before a real user signs in, do the four steps in "Before launch" in
`AGENTS.md`: SSL so the session cookie is `Secure`, SMTP so password reset mail
is delivered, off-server database backups, and monitoring. "Known tradeoffs" in
the same file lists what this starter accepts on purpose.

## What was checked

Checked on 2026-12-07 with Ruby 3.4.13, Rails 8.1.4.1, PostgreSQL 17, and
Chrome 158:

- `bin/ci` passed all eight steps: 22 tests and 2 system tests, with 0
  RuboCop offenses, 0 vulnerable gems, and 0 Brakeman warnings.
- The production Docker image booted against a `postgres:17` container.
  `db:prepare` created all four databases. A sign-up over HTTP wrote the user
  row. Solid Queue ran inside Puma.

Not checked: a real `kamal deploy` to a server.

## Sources

- [Rails 8.1 release notes](https://guides.rubyonrails.org/8_1_release_notes.html)
- [Kamal documentation](https://kamal-deploy.org/docs/installation/)
- [Rails reference apps](https://rubyonrails.org/docs/reference-apps): Campfire,
  Writebook, and Fizzy, for idiomatic Rails worth reading
- [teamcapybara/capybara#2865](https://github.com/teamcapybara/capybara/issues/2865):
  why `test/application_system_test_case.rb` patches session reset until a
  Capybara release after 3.40.0 includes the fix

## License

MIT. See [LICENSE](LICENSE).
