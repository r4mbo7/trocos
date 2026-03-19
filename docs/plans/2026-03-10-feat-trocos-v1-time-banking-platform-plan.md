---
title: "feat: TrocOS v1 — Community Time Banking Platform"
type: feat
status: completed
date: 2026-03-10
origin: docs/brainstorms/2026-03-10-trocos-v1-brainstorm.md
---

# feat: TrocOS v1 — Community Time Banking Platform

## Overview

TrocOS is an open source, self-hosted platform that enables online communities to run time-based exchange economies. Members list skills they offer and services they need, then exchange time — 1 hour of coding = 1 hour of marketing — using a time bank ledger. No money changes hands.

Single-tenant (one instance per community). Built with Rails 8, PostgreSQL, and Bulma CSS. Targets communities that already communicate via Discord, Slack, or similar platforms.

(see brainstorm: docs/brainstorms/2026-03-10-trocos-v1-brainstorm.md)

## Problem Statement

Online communities have members with diverse skills but no structured way to exchange them. Member directories are passive lists. TrocOS turns them into active marketplaces where every member's time is valued equally.

## Proposed Solution

A Rails 8 application with:
- **Open registration** with email/password + OAuth (Discord, Slack, GitHub)
- **Member profiles** with skills, bio, and external platform links
- **Listings** (offers & requests) optionally tagged with admin-managed categories
- **Time bank ledger** using double-entry bookkeeping (via `double_entry` gem)
- **Exchange lifecycle** with dual-confirmation and email notifications
- **Admin dashboard** for community management

## Technical Approach

### Architecture

**Stack:**
- Rails 8 with built-in authentication generator (no Devise)
- PostgreSQL (single database for app + Solid Queue/Cache/Cable)
- Bulma CSS via `cssbundling-rails`
- Solid Queue for background jobs (email notifications)
- OmniAuth for OAuth providers

**Key gems:**

```ruby
# Auth
gem "bcrypt"                          # built-in auth generator
gem "omniauth"
gem "omniauth-rails_csrf_protection"
gem "omniauth-github"
gem "omniauth-discord"
gem "omniauth-slack-openid"

# Time bank ledger
gem "double_entry"

# UI & Forms
gem "cssbundling-rails"               # Bulma via npm
gem "simple_form"
gem "pagy"

# Authorization
gem "pundit"
```

### Data Model

```mermaid
erDiagram
    User ||--o{ Identity : "has many"
    User ||--o{ Listing : "has many"
    User ||--o{ Exchange : "provider"
    User ||--o{ Exchange : "receiver"
    Listing }o--o{ Category : "has and belongs to many"
    Exchange }o--o| Listing : "optionally linked"

    User {
        bigint id PK
        string email_address UK "not null"
        string password_digest "not null"
        string name "not null"
        text bio
        string external_profile_url
        integer role "default: member (enum)"
        boolean active "default: true"
        datetime created_at
        datetime updated_at
    }

    Identity {
        bigint id PK
        bigint user_id FK "not null"
        string provider "not null"
        string uid "not null"
        string email
        string name
    }

    Category {
        bigint id PK
        string name "not null, unique"
        integer position "for ordering"
        datetime created_at
        datetime updated_at
    }

    Listing {
        bigint id PK
        bigint user_id FK "not null"
        integer kind "not null (enum: offer/request)"
        string title "not null, max 100"
        text description "max 2000"
        boolean active "default: true"
        datetime created_at
        datetime updated_at
    }

    Exchange {
        bigint id PK
        bigint provider_id FK "not null (User)"
        bigint receiver_id FK "not null (User)"
        bigint listing_id FK "optional"
        decimal hours "not null, precision 5 scale 2"
        text description
        integer status "default: pending"
        bigint created_by_id FK "not null (User)"
        datetime confirmed_by_provider_at
        datetime confirmed_by_receiver_at
        datetime completed_at
        datetime cancelled_at
        datetime created_at
        datetime updated_at
    }

    Installation {
        bigint id PK
        string site_name "default: TrocOS"
        string site_url
        decimal seed_balance "default: 0.0"
        datetime created_at
        datetime updated_at
    }
```

**Key model notes:**

- `User.role` is an enum: `{ member: 0, admin: 1 }`.
- `Identity` stores OAuth provider data. Indexed on `[provider, uid]` unique.
- `Listing` uses a `kind` enum: `{ offer: 0, request: 1 }`. Single model avoids duplicating controllers, views, and policies. Scopes: `Listing.offers`, `Listing.requests`. Categories are optional and many-to-many via a `categories_listings` join table.
- `Exchange.status` enum: `{ pending: 0, provider_confirmed: 1, receiver_confirmed: 2, completed: 3, cancelled: 4 }`.
- `Exchange.created_by_id` tracks who initiated (for knowing who still needs to confirm).
- Exchanges are **freestanding** — `listing_id` is optional. Members can record exchanges for unlisted work.
- Balances are **not stored on the User model**. They live in `double_entry`'s ledger tables (`double_entry_account_balances`, `double_entry_lines`). Balances can go negative — no floor enforcement.
- `Installation` is a singleton config row for site-wide settings.

### Exchange State Machine

```
                    ┌──────────┐
                    │ pending  │
                    └────┬─────┘
                         │
              ┌──────────┼──────────┐
              ▼                     ▼
   ┌──────────────────┐  ┌──────────────────┐
   │provider_confirmed│  │receiver_confirmed│
   └────────┬─────────┘  └────────┬─────────┘
            │                      │
            └──────────┬───────────┘
                       ▼
                 ┌───────────┐
                 │ completed │  ← balances update here (atomic)
                 └───────────┘

   Any non-completed state → cancelled (by either party)
```

- **pending**: should never persist — on creation, the initiator's confirmation is recorded immediately, so the exchange transitions straight to `provider_confirmed` or `receiver_confirmed`.
- **provider_confirmed / receiver_confirmed**: one party has confirmed, waiting on the other.
- **completed**: both confirmed. `double_entry` transfer executes atomically in a transaction.
- **cancelled**: either party can cancel at any time before completion.

### Double-Entry Configuration

```ruby
# config/initializers/double_entry.rb
DoubleEntry.configure do |config|
  config.define_accounts do |accounts|
    user_scope = ->(user) do
      raise "Expected User, got #{user.class}" unless user.is_a?(User)
      user.id
    end

    accounts.define(identifier: :time_balance, scope_identifier: user_scope)
    accounts.define(identifier: :community_reserve)
  end

  config.define_transfers do |transfers|
    transfers.define(from: :time_balance, to: :time_balance, code: :exchange)
    transfers.define(from: :community_reserve, to: :time_balance, code: :seed_credit)
  end
end
```

- **`:exchange`** — transfer from receiver's balance to provider's balance when exchange completes.
- **`:seed_credit`** — transfer from community reserve to new member on registration (amount from `Installation.instance.seed_balance`).
- Balances can go negative (no floor). The community reserve starts at 0 and goes negative as it seeds members — this is by design (it represents the community's investment).

### Authentication & OAuth

Rails 8's built-in auth generator provides:
- `User` model with `has_secure_password`
- `Session` model for tracking sessions
- `SessionsController` for sign-in/sign-out

Extend with OmniAuth for Discord, Slack, GitHub:
- `Identity` model links OAuth providers to users
- `OauthCallbacksController` handles the callback: find-or-create user, link identity, start session
- If OAuth email matches an existing user, link to that account
- If no match, create a new user with a random password (they can set one later)

### Authorization (Pundit)

| Action | Member | Admin |
|---|---|---|
| Browse listings | Yes | Yes |
| Create/edit/delete own listings | Yes | Yes |
| View own balance | Yes | Yes |
| View other's balance | No | Yes |
| Create/confirm/cancel own exchanges | Yes | Yes |
| View own exchange history | Yes | Yes |
| View all exchanges | No | Yes |
| Manage categories | No | Yes |
| Manage members (deactivate) | No | Yes |
| Edit site settings (seed balance, site name) | No | Yes |

All pages require authentication. No public-facing pages except login/register.

### Implementation Phases

#### Phase 1: Project Setup & Auth

**Deliverables:** Running Rails 8 app with auth, OAuth, and admin setup.

**Tasks:**

- [x] `rails new trocos --database=postgresql --css=bulma`
- [x] Run `bin/rails generate authentication`
- [x] Add `role` enum to User model (`member`, `admin`)
- [x] Add `name`, `bio`, `external_profile_url` fields to User
- [x] Create `Installation` model (singleton) with `site_name`, `site_url`, `seed_balance`
- [x] Create `rake trocos:setup` task — prompts for admin email/password, creates admin user and Installation record
- [x] Set up OmniAuth with Discord, Slack, GitHub providers
- [x] Create `Identity` model and `OauthCallbacksController`
- [x] Registration page (email/password + OAuth buttons)
- [x] Login page (email/password + OAuth buttons)
- [x] Basic layout with Bulma: navbar, footer, flash messages
- [x] Pundit setup with base policies

**Files:**

```
app/models/user.rb
app/models/session.rb (generated)
app/models/identity.rb
app/models/installation.rb
app/controllers/sessions_controller.rb (generated, extended)
app/controllers/registrations_controller.rb
app/controllers/oauth_callbacks_controller.rb
app/policies/application_policy.rb
config/initializers/omniauth.rb
lib/tasks/trocos.rake
app/views/layouts/application.html.erb
app/views/sessions/new.html.erb
app/views/registrations/new.html.erb
```

#### Phase 2: Time Bank & Categories

**Deliverables:** Double-entry ledger, seed balance on registration, category management.

**Tasks:**

- [x] Add `double_entry` gem, run its migrations
- [x] Configure double-entry accounts and transfers (`config/initializers/double_entry.rb`)
- [x] Seed new members with `Installation.instance.seed_balance` hours on registration
- [x] Create `Category` model with `name` and `position`
- [x] Admin categories CRUD (`Admin::CategoriesController`)
- [x] Admin settings page to edit `Installation` (site name, seed balance)
- [x] Member dashboard showing current balance
- [x] Balance history page (list of ledger entries for current user)

**Files:**

```
config/initializers/double_entry.rb
app/models/category.rb
app/controllers/admin/categories_controller.rb
app/controllers/admin/settings_controller.rb
app/controllers/dashboard_controller.rb
app/views/admin/categories/
app/views/admin/settings/edit.html.erb
app/views/dashboard/show.html.erb
```

#### Phase 3: Listings (Offers & Requests)

**Deliverables:** Members can create, edit, deactivate, and delete listings. Browsing by category and kind.

**Tasks:**

- [x] Create `Listing` model with `kind` enum (`offer`, `request`), validations (title max 100, description max 2000), optional many-to-many categories
- [x] Scopes: `Listing.offers`, `Listing.requests`, `Listing.active`
- [x] `ListingsController` — CRUD for current user's listings + index for browsing all active listings
- [x] Filter by kind (offers/requests) and category on index page
- [x] Toggle active/inactive on listings
- [x] Member profile page showing their listings, bio, external link
- [x] Member directory page (list all active members)
- [x] Pagination with `pagy`

**Files:**

```
app/models/listing.rb
app/controllers/listings_controller.rb
app/controllers/members_controller.rb
app/views/listings/
app/views/members/index.html.erb
app/views/members/show.html.erb
app/policies/listing_policy.rb
```

#### Phase 4: Exchanges

**Deliverables:** Full exchange lifecycle with dual confirmation, balance transfers, and email notifications.

**Tasks:**

- [x] Create `Exchange` model with state machine (pending → confirmed → completed / cancelled)
- [x] `ExchangesController` — create, confirm, cancel, index (own exchanges)
- [x] `Exchange#confirm_by(user)` method implementing the state machine
- [x] On completion: atomic double-entry transfer in a transaction
- [x] Prevent self-exchanges (validation)
- [x] `ExchangeMailer` — email notification when exchange is pending your confirmation
- [x] Solid Queue job for sending exchange notification emails
- [x] Dashboard: pending exchanges indicator
- [x] Admin: view all exchanges page (`Admin::ExchangesController`)

**Files:**

```
app/models/exchange.rb
app/services/complete_exchange_service.rb
app/controllers/exchanges_controller.rb
app/controllers/admin/exchanges_controller.rb
app/mailers/exchange_mailer.rb
app/jobs/exchange_notification_job.rb
app/views/exchanges/
app/views/admin/exchanges/index.html.erb
app/views/exchange_mailer/
app/policies/exchange_policy.rb
```

#### Phase 5: Admin & Polish

**Deliverables:** Admin member management, deactivation, open source packaging.

**Tasks:**

- [x] Admin members list with deactivate/reactivate actions (`Admin::MembersController`)
- [x] Soft delete: deactivated members can't log in, their listings hidden from browse, exchange history preserved
- [x] Admin dashboard with stats (total members, total exchanges, total hours exchanged)
- [x] Handle category deletion: categories use many-to-many, deleting a category removes join records only
- [x] `bin/setup` script (idempotent: bundle, yarn, db:prepare, db:seed)
- [x] `docker-compose.yml` for self-hosting (app + PostgreSQL)
- [x] Seed file with sample categories
- [x] AGPL-3.0 license
- [x] README with quick start, requirements, configuration
- [x] CONTRIBUTING.md

**Files:**

```
app/controllers/admin/members_controller.rb
app/controllers/admin/dashboard_controller.rb
app/views/admin/members/
app/views/admin/dashboard/show.html.erb
docker-compose.yml
Dockerfile (Rails 8 generates this)
bin/setup
db/seeds.rb
LICENSE
README.md
CONTRIBUTING.md
```

## System-Wide Impact

### Interaction Graph

- **User registration** → creates User → triggers seed balance transfer (community_reserve → time_balance) via callback/service
- **Exchange confirmation** → second confirm triggers `CompleteExchangeService` → double_entry transfer (receiver → provider) → sends completion email to both parties
- **Member deactivation** → soft-deletes user → hides listings (scope query) → cancels pending exchanges → does NOT affect ledger history

### Error & Failure Propagation

- **Double-entry transfer failure** (e.g., database lock timeout) → exchange stays in confirmed state, does not reach completed → user sees error, can retry confirmation
- **Email delivery failure** → Solid Queue retries with backoff → exchange still proceeds (email is advisory, not blocking)
- **OAuth failure** → redirects to login with flash error → no partial user created

### State Lifecycle Risks

- **Partial exchange completion**: wrapping status update + double_entry transfer in a DB transaction ensures atomicity. If either fails, both roll back.
- **Deactivated member with pending exchanges**: deactivation should auto-cancel all pending exchanges for that member.
- **Orphaned identities**: if a user is deactivated, their OAuth identities remain but login is blocked at the session level.

## Acceptance Criteria

### Functional Requirements

- [x] Admin can be created via `rake trocos:setup`
- [x] Users can register with email/password or OAuth (Discord, Slack, GitHub)
- [x] New users receive configurable seed balance (default 0 hours)
- [x] Members can create, edit, deactivate, and delete their listings
- [x] Listings can optionally have multiple admin-managed categories
- [x] Members can browse all active listings, filtered by category
- [x] Members can view a directory of all active members
- [x] Either party can initiate an exchange specifying provider, receiver, hours, and description
- [x] Counterparty receives email notification and sees pending exchange on dashboard
- [x] Both parties must confirm for exchange to complete
- [x] On completion, provider balance increases and receiver balance decreases atomically
- [x] Either party can cancel a pending exchange
- [x] Balances can go negative (no floor)
- [x] Members can view their own balance and transaction history
- [x] Members cannot see other members' balances
- [x] Admin can manage categories (CRUD)
- [x] Admin can set seed balance and site name
- [x] Admin can view all exchanges
- [x] Admin can deactivate/reactivate members
- [x] Deactivated members cannot log in; their listings are hidden

### Non-Functional Requirements

- [x] Self-hostable via Docker Compose (single command: `docker compose up`)
- [x] No Redis dependency (Solid Queue/Cache/Cable on PostgreSQL)
- [x] Responsive UI via Bulma
- [x] AGPL-3.0 licensed

## Dependencies & Prerequisites

- Ruby 3.3+
- PostgreSQL 14+
- Node.js 20+ (for Bulma CSS build)
- SMTP server (for exchange notification emails; configurable via Rails credentials)

## Risk Analysis & Mitigation

| Risk | Mitigation |
|---|---|
| `double_entry` gem unmaintained | Gem is mature (Envato). Fallback: roll own ledger with PG triggers |
| OAuth provider changes | Slack OpenID is current standard. OmniAuth abstracts providers. |
| Negative balance abuse | Community self-regulation per brainstorm decision. Admin can view all exchanges for oversight. |
| Stale pending exchanges | v1: manual cancellation. v2: add auto-expiry. |

## Future Considerations (NOT in v1)

- Ratings/reviews for exchanges
- Project-based exchanges
- Free-text search
- Auto-expiry for pending exchanges
- Invitation emails (nice-to-have, not required for open registration)
- API for external integrations
- Multiple admin roles / permissions
- Bulk member import

## Sources & References

### Origin

- **Brainstorm document:** [docs/brainstorms/2026-03-10-trocos-v1-brainstorm.md](docs/brainstorms/2026-03-10-trocos-v1-brainstorm.md) — Key decisions carried forward: time bank with negative balances, offers+requests model, no built-in messaging, single-tenant, open registration.

### Internal References

- SpecFlow analysis identified 7 primary flows, 23 sub-flows. Critical gaps (admin setup, negative balances, exchange confirmation, registration model, notifications) resolved during planning.

### External References

- [Rails 8 authentication generator](https://guides.rubyonrails.org/)
- [double_entry gem (Envato)](https://github.com/envato/double_entry)
- [omniauth-slack-openid](https://github.com/amkisko/omniauth-slack-openid.rb) — current Slack OpenID Connect (legacy Slack OAuth deprecated, ending Nov 2026)
- [omniauth-discord](https://github.com/deanpcmad/omniauth-discord)
- [TimeOverflow](https://github.com/coopdevs/timeoverflow) — existing open source Rails time bank (reference implementation)
- [cssbundling-rails with Bulma](https://github.com/rails/cssbundling-rails)
- [Pundit authorization](https://github.com/varvet/pundit)
