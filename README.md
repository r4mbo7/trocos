# TrocOS

Community time banking platform. Members list skills they offer and services they need, then exchange time — 1 hour of coding = 1 hour of marketing — using a double-entry time bank ledger. No money changes hands.

Built for online communities (Discord, Slack, etc.) that want to turn passive member directories into active, collaborative economies.

## Features

- **Listings** — members post offers and requests organized by categories
- **Time bank** — double-entry bookkeeping tracks balances (powered by [double_entry](https://github.com/envato/double_entry))
- **Exchanges** — dual-confirmation workflow ensures both parties agree
- **Member directory** — browse members and their active listings
- **OAuth** — sign in with GitHub, Discord, or Slack (plus email/password)
- **Admin dashboard** — manage members, categories, exchanges, and site settings
- **Email notifications** — members get notified when an exchange needs confirmation
- **Self-hosted** — single-tenant, one instance per community

## Requirements

- Ruby 3.2+
- PostgreSQL 14+
- Node.js 20+ (for Bulma CSS build)

## Setup

```sh
git clone https://github.com/your-org/trocos.git
cd trocos
bin/setup
```

Start PostgreSQL (e.g., via Docker):

```sh
docker run -d --name trocos_postgres \
  -e POSTGRES_USER=trocos \
  -e POSTGRES_PASSWORD=trocos \
  -e POSTGRES_DB=trocos_development \
  -p 5432:5432 postgres:16
```

Create the database and run migrations:

```sh
bin/rails db:create db:migrate db:seed
```

Create the first admin account:

```sh
bin/rails trocos:setup
```

Start the app:

```sh
bin/dev
```

## OAuth Configuration

Store OAuth credentials in Rails credentials (`bin/rails credentials:edit`):

```yaml
github:
  client_id: xxx
  client_secret: xxx
discord:
  client_id: xxx
  client_secret: xxx
slack:
  client_id: xxx
  client_secret: xxx
```

OAuth buttons only appear when credentials are configured. The app works fine with email/password only.

## How Exchanges Work

1. Either party creates an exchange (specifying provider, receiver, and hours)
2. The initiator's confirmation is recorded automatically
3. The counterparty receives an email and confirms (or cancels)
4. On dual confirmation, balances update atomically via double-entry transfer
5. Balances can go negative — no floor enforcement

New members receive a configurable seed balance (default: 5 hours).

## Admin

Admins can:

- View dashboard with community stats
- Manage categories (CRUD)
- View all exchanges
- Deactivate/reactivate members
- Configure site name and seed balance

Create the first admin with `bin/rails trocos:setup`. Promote existing users by setting `role: :admin` in the console.

## Stack

- Rails 8
- PostgreSQL
- Bulma CSS
- Hotwire (Turbo + Stimulus)
- Solid Queue (background jobs)
- OmniAuth (GitHub, Discord, Slack)
- Pundit (authorization)
- Pagy (pagination)
- double_entry (time bank ledger)

## Tests

```sh
bin/rails test
```

## License

[AGPL-3.0](LICENSE)
