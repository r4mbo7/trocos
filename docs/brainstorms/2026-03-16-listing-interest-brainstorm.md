---
date: 2026-03-16
topic: listing-interest
---

# Listing Interest — Engage with Announces

## What We're Building

A lightweight engagement flow that lets users express interest in a listing (announce) and connect with the author. This bridges the gap between **discovery** (browsing listings) and **recording** (creating an exchange after work is done).

The workflow becomes: **announce → interest → coordination (via email) → exchange**.

## Why This Approach

Currently, listings and exchanges are disconnected — there's no way to go from "I see an announce" to "let's coordinate." Building full in-app messaging would be overkill. Instead, we use email for the actual conversation and a simple in-app record to keep track of who's interested in what.

## Design

### 1. "I'm Interested" Button

- Appears on each listing card in the index page
- Hidden on the current user's own listings
- Opens a modal with two engagement options:

**Option A: Send a message**
- Small text field for a custom message
- Sends an email to the listing author with: the message, listing context, and the sender's contact info

**Option B: Ask to be contacted**
- One-click, no text needed
- Sends an email to the listing author: "X is interested in your announce Y — here's how to reach them"

### 2. Interest Model

A lightweight record to track engagement in-app:

- `listing_id` — which announce
- `user_id` — who is interested
- `message` — optional custom message
- `created_at`

Constraints:
- A user can only express interest once per listing (unique on `listing_id` + `user_id`)
- Minimal status: `active` / `withdrawn` / `dismissed`

### Actions on Interests

- **Interested user** can withdraw their interest (sets status to `withdrawn`, hides from author's view)
- **Listing author** can dismiss an interest (sets status to `dismissed`, hides from their view but user still sees it as sent)

### 3. Email Notifications

Two templates using existing mailer infrastructure:
- **With message:** "X sent you a message about your announce 'Y': [message]. Contact them at [email]."
- **Without message:** "X is interested in your announce 'Y'. Contact them at [email]."

Both emails include a link back to the listing.

### 4. Visibility

- **Listing author** sees interest count/details on the `my_listings` page
- **Interested user** sees which announces they've engaged with on the dashboard
- This creates a natural bridge to exchange creation

### 5. Exchanges

Exchanges remain independent — they can still be created without a listing. No added complexity to the exchange model or workflow.

## Key Decisions

- **No in-app messaging** — email handles the conversation, the app tracks the connection
- **Interest is a lightweight trace** — minimal status (active/withdrawn/dismissed), not a full workflow
- **One interest per user per listing** — prevents spam, keeps it clean
- **Hidden on own listings** — no reason to express interest in your own announce
- **No Slack dependency** — self-contained, uses existing mailer infrastructure
- **Exchanges stay independent** — no forced coupling between interests and exchanges

## Future Enhancements

- Interest could lead to a pre-filled exchange form (provider/receiver based on listing kind, description from listing, linked via `listing_id`)

## Next Steps

→ `/ce:plan` for implementation details
