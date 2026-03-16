---
title: "feat: Add Interest engagement flow for listings"
type: feat
status: active
date: 2026-03-16
origin: docs/brainstorms/2026-03-16-listing-interest-brainstorm.md
---

# feat: Add Interest engagement flow for listings

## Overview

Add an "I'm interested" button on listing cards that takes users to a dedicated page where they can engage with the listing author — either by sending a custom message or requesting to be contacted. This creates an in-app Interest record for tracking and sends an email notification to the author.

## Problem Statement / Motivation

Currently, listings and exchanges are disconnected. A user browsing announces has no way to signal interest or connect with the author through the app. The only path to collaboration is manually creating an exchange, which skips the discovery/coordination step entirely.

(see brainstorm: `docs/brainstorms/2026-03-16-listing-interest-brainstorm.md`)

## Proposed Solution

A dedicated Interest resource with:
- A **new interest page** (not a modal — consistent with existing full-page patterns)
- Two engagement options: "Send a message" / "Ask to be contacted"
- An Interest model tracking `listing_id`, `user_id`, `message`, `status`
- Email notifications to the listing author
- Visibility on **my_listings** (author side) and **dashboard** (interested user side)
- Withdraw/dismiss actions for each party

## Technical Considerations

### Architecture

Follows existing patterns exactly:
- Model: like Exchange (enum status, belongs_to associations, custom validations)
- Controller: like ExchangesController (scope-based auth, `current_user` helper, redirect with flash)
- Mailer: like ExchangeMailer (locale-aware, background job)
- Views: full-page ERB with Bulma classes (no modals, no Stimulus, no Turbo Frames)
- Routes: nested under listings for `create`; standalone for `withdraw`/`dismiss`

### Data Model

```
interests
├── id (bigint, PK)
├── user_id (bigint, FK → users, null: false)
├── listing_id (bigint, FK → listings, null: false)
├── message (text, nullable)
├── status (integer, default: 0, null: false)
├── created_at (datetime, null: false)
└── updated_at (datetime, null: false)

Indexes:
├── unique index on [user_id, listing_id]
├── index on listing_id
└── index on user_id
```

### ERD

```mermaid
erDiagram
    USER ||--o{ LISTING : "has many"
    USER ||--o{ INTEREST : "has many"
    LISTING ||--o{ INTEREST : "has many"
    LISTING }o--|| CATEGORY : "belongs to"

    USER {
        bigint id PK
        string name
        string email
    }
    LISTING {
        bigint id PK
        string title
        integer kind
        boolean active
        bigint user_id FK
        bigint category_id FK
    }
    INTEREST {
        bigint id PK
        bigint user_id FK
        bigint listing_id FK
        text message
        integer status
    }
```

## System-Wide Impact

- **Interaction graph**: Creating an interest triggers `InterestNotificationJob`, which calls `InterestMailer.new_interest.deliver_later`. No callbacks or observers.
- **Error propagation**: Unique constraint violation handled via model validation before hitting DB. Listing deletion cascades to interests via `dependent: :destroy`.
- **State lifecycle risks**: Withdrawn interest keeps record in DB (status change, not deletion). No orphan risk since listing deletion cascades. Race condition on withdraw+dismiss resolved by "last write wins" — both are hiding operations, order doesn't matter.
- **API surface parity**: No other interfaces affected. Exchanges remain independent.

## Acceptance Criteria

### Model: `Interest`

- [ ] `belongs_to :user`, `belongs_to :listing`
- [ ] `enum :status, { active: 0, withdrawn: 1, dismissed: 2 }`
- [ ] Validates uniqueness of `user_id` scoped to `listing_id` (only among non-withdrawn — user can re-express interest after withdrawing by toggling status back to active)
- [ ] Validates user is not the listing author (`user_id != listing.user_id`)
- [ ] Validates listing is active on creation
- [ ] Message length max 2000 characters (matches listing description limit)
- [ ] `Listing has_many :interests, dependent: :destroy`
- [ ] `User has_many :interests`
- [ ] Scopes: `active`, `for_user(user)`, `for_listing(listing)`

### Routes

- [ ] `POST /listings/:listing_id/interests` — create interest
- [ ] `GET /listings/:listing_id/interests/new` — new interest form page
- [ ] `PATCH /interests/:id/withdraw` — interested user withdraws
- [ ] `PATCH /interests/:id/dismiss` — listing author dismisses

### Controller: `InterestsController`

- [ ] `new` — shows listing context + form with two options (message field + submit, or "ask to be contacted" button)
- [ ] `create` — creates interest, enqueues notification job, redirects to listings index with flash
- [ ] `withdraw` — sets status to `withdrawn`, redirects to dashboard
- [ ] `dismiss` — sets status to `dismissed`, redirects to my_listings
- [ ] Authorization: only authenticated users, not the listing author, listing must be active
- [ ] Handle duplicate interest gracefully (redirect with notice if already interested)

### View: New Interest Page (`interests/new.html.erb`)

- [ ] Shows full listing content at top as a reminder: title, kind tag (offer/request), category, author name (linked to member profile), full description, posted date
- [ ] **Option A: "Send a message"** — text area + submit button
- [ ] **Option B: "Ask to be contacted"** — single button, no text field (submits form with empty message)
- [ ] Both submit to the same `create` action
- [ ] Back link to listings index

### View: Listings Index Changes (`listings/index.html.erb`)

- [ ] Add "I'm interested" link on each listing card (links to `new_listing_interest_path(listing)`)
- [ ] Hidden on current user's own listings
- [ ] Show "Already interested" (disabled) if user has an active interest on that listing
- [ ] Button label adapts to listing kind: "Offer my help" for requests, "Request this service" for offers (or a generic "I'm interested")

### View: My Listings Changes (`listings/my_listings.html.erb`)

- [ ] Add "Interests" column to the table showing count of active interests per listing
- [ ] Count links to an inline details section or a dedicated page showing: interested user name (linked to member profile), message (if any), date, dismiss button

### View: Dashboard Changes (`dashboard/show.html.erb`)

- [ ] Add a new box showing count of user's active interests (sent)
- [ ] Below boxes: list of active interests as a flat chronological list showing: listing title, author name, date, withdraw button
- [ ] Empty state: "You haven't expressed interest in any announces yet."

### Mailer: `InterestMailer`

- [ ] `new_interest(interest)` method
- [ ] Sends to `interest.listing.user` (the author)
- [ ] Uses `I18n.with_locale(recipient.locale)` (follows ExchangeMailer pattern)
- [ ] **With message template**: "X sent you a message about your announce 'Y': [message]. Contact them at [email]. [link to member profile]"
- [ ] **Without message template**: "X is interested in your announce 'Y'. Contact them at [email]. [link to member profile]"
- [ ] Contact info shared: name, email, link to member profile page

### Job: `InterestNotificationJob`

- [ ] Receives interest, guards against withdrawn/dismissed status
- [ ] Calls `InterestMailer.new_interest(interest).deliver_later`
- [ ] Follows `ExchangeNotificationJob` pattern

### I18n

- [ ] Add `interests:` section to both `en.yml` and `fr.yml`
- [ ] Keys for: new page, create success, already interested, withdraw success, dismiss success, mailer subjects/body, dashboard section, my_listings column
- [ ] Both locale files kept in sync

### Migration

- [ ] `CreateInterests` migration with schema as defined above
- [ ] Unique index on `[user_id, listing_id]`
- [ ] Foreign keys to `users` and `listings`

### Tests

- [ ] **Model test** (`test/models/interest_test.rb`): uniqueness validation, cannot interest own listing, listing must be active, status enum, message length
- [ ] **Controller test** (`test/controllers/interests_controller_test.rb`): create with/without message, duplicate handling, authorization (own listing rejected, unauthenticated rejected), withdraw, dismiss (only by author)
- [ ] **Mailer test**: email sent with correct template, locale-aware, content includes contact info
- [ ] **Fixture**: at least one interest record for test setup

## Implementation Phases

### Phase 1: Model + Migration
- Interest model, migration, validations, associations, fixtures
- Files: `db/migrate/xxx_create_interests.rb`, `app/models/interest.rb`, `test/models/interest_test.rb`, `test/fixtures/interests.yml`

### Phase 2: Controller + Routes
- InterestsController with create/new/withdraw/dismiss
- Routes configuration
- Controller tests
- Files: `app/controllers/interests_controller.rb`, `config/routes.rb`, `test/controllers/interests_controller_test.rb`

### Phase 3: Mailer + Job
- InterestMailer with two templates
- InterestNotificationJob
- Files: `app/mailers/interest_mailer.rb`, `app/views/interest_mailer/`, `app/jobs/interest_notification_job.rb`

### Phase 4: Views + I18n
- New interest page, listing index changes, my_listings changes, dashboard changes
- I18n keys for both locales
- Files: `app/views/interests/new.html.erb`, `app/views/listings/index.html.erb`, `app/views/listings/my_listings.html.erb`, `app/views/dashboard/show.html.erb`, `config/locales/en.yml`, `config/locales/fr.yml`

## Dependencies & Risks

- **No new gems or JS dependencies** — uses existing Rails + Bulma stack
- **Email deliverability** — relies on existing mailer setup working correctly
- **Privacy**: sharing user email in notification — users should be aware their email is shared when expressing interest. The act of clicking "I'm interested" implies consent.

## Key Decisions Carried Forward from Brainstorm

- No in-app messaging — email handles conversation, app tracks the connection
- Interest is a lightweight trace with minimal status (active/withdrawn/dismissed)
- One interest per user per listing — prevents spam
- Hidden on own listings — server-side validation backs up UI hiding
- Exchanges stay independent — no forced coupling
- Withdrawal is reversible — user can re-express interest (toggles status back to active)
- Listing deletion cascades to interests (`dependent: :destroy`)

## Sources

- **Origin brainstorm:** [docs/brainstorms/2026-03-16-listing-interest-brainstorm.md](docs/brainstorms/2026-03-16-listing-interest-brainstorm.md)
- ExchangeMailer pattern: `app/mailers/exchange_mailer.rb`
- ExchangeNotificationJob pattern: `app/jobs/exchange_notification_job.rb`
- ExchangesController pattern: `app/controllers/exchanges_controller.rb`
- Dashboard view: `app/views/dashboard/show.html.erb`
- My listings view: `app/views/listings/my_listings.html.erb`
