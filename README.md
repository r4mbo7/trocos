# TrocOS

An open-source, self-hosted time banking platform for communities. One hour of coding equals one hour of marketing — no money changes hands.

Communities have talents and needs in equal measure, yet projects stall from isolation and lack of resources. TrocOS turns a passive member directory into an active exchange economy where every member's time is valued equally. Read the [manifesto](MANIFESTO.md) to learn more.

Members post what they can offer and what they need, then exchange time through a dual-confirmation workflow backed by a double-entry ledger:

- **Listings** — publish offers and requests, organized by categories
- **Time bank** — double-entry bookkeeping tracks balances ([double_entry](https://github.com/envato/double_entry))
- **Exchanges** — both parties confirm before balances update atomically
- **Member directory** — browse members and their active listings
- **OAuth** — sign in with GitHub, Discord, or Slack (plus email/password)
- **Admin dashboard** — manage members, categories, exchanges, and site settings
- **Notifications** — email alerts when an exchange needs confirmation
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

OAuth providers are configured via environment variables. Only set the ones you want to enable:

```sh
GITHUB_CLIENT_ID=xxx
GITHUB_CLIENT_SECRET=xxx

DISCORD_CLIENT_ID=xxx
DISCORD_CLIENT_SECRET=xxx

SLACK_CLIENT_ID=xxx
SLACK_CLIENT_SECRET=xxx
```

OAuth buttons only appear when the corresponding variables are set. The app works fine with email/password only.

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
