---
title: "feat: Consolidate dashboard into My Profile page"
type: feat
status: completed
date: 2026-03-24
origin: docs/brainstorms/2026-03-24-my-profile-page-brainstorm.md
---

# feat: Consolidate dashboard into My Profile page

## Overview

Replace the empty-feeling dashboard with a "My Profile" page that combines dashboard stats, membership info, edit profile link, and a prominent "Browse Listings" CTA. Fix navbar clarity by replacing the "TrocOS" brand link with "My Profile" for authenticated users.

## Problem Statement / Motivation

New users sign up and land on a dashboard showing three zeros and an empty interests table — a dead end. The most engaging page (listings index) is one click away but not obvious. The "TrocOS" navbar link doesn't communicate it leads to the dashboard. (see brainstorm: docs/brainstorms/2026-03-24-my-profile-page-brainstorm.md)

## Proposed Solution

### Navbar Changes

**File:** `app/views/layouts/application.html.erb`

- **Authenticated users:** Replace "TrocOS" brand text with "My Profile" (still links to `root_path`)
- **Unauthenticated users:** Keep "TrocOS" branding in `navbar-brand` (they see sign-in/sign-up pages where "My Profile" is meaningless)
- Implementation: conditional render inside the existing `navbar-brand` div based on `authenticated?`

### My Profile Page (root `/`)

**Files:** `app/controllers/dashboard_controller.rb`, `app/views/dashboard/show.html.erb`

Keep the `DashboardController` name to minimize diff. The view combines:

**Layout:** Two-column, mirroring `members/show.html.erb` pattern:

- **Left column (is-4):** Profile info box
  - User name (as heading)
  - Bio (or "No bio yet — Edit profile" prompt if blank)
  - External profile URL (or "No link yet — Edit profile" prompt if blank)
  - "Member since" date
  - "Edit Profile" button → `edit_profile_path`

- **Right column (is-8):**
  - **"Browse Listings" CTA** — `button is-primary is-medium` linking to `listings_path`, placed prominently at top
  - **Three stat boxes** (existing: balance, pending exchanges, interests count)
  - **Pending exchange alert** (existing warning notification)
  - **Interests table** (existing)

Remove the "Welcome, [name]" heading — the profile card shows the user's name, making it redundant.

### Controller Changes

**File:** `app/controllers/dashboard_controller.rb`

Add to `show` action:
- `@listings` — current user's active listings with categories (for the profile sidebar listing count, matching what members#show loads)

Actually, we do NOT need to load listings — the brainstorm decided not to show own listings here (My Listings nav item already handles that). The existing `Current.user` provides name, bio, external_profile_url, created_at directly — no new instance variables needed.

### I18n

**Files:** `config/locales/en.yml`, `config/locales/fr.yml`

New keys needed:
- `layouts.navbar.my_profile` — "My Profile" / "Mon profil"
- `dashboard.show.edit_profile` — "Edit Profile" / "Modifier le profil"
- `dashboard.show.browse_listings` — "Browse Listings" / "Parcourir les annonces"
- `dashboard.show.no_bio` — "No bio yet" / "Pas encore de bio"
- `dashboard.show.no_link` — "No link yet" / "Pas encore de lien"
- `dashboard.show.member_since` — "Member since %{date}" / "Membre depuis %{date}"

### What Stays Unchanged

- Root route (`root "dashboard#show"`)
- `/members/:id` public view (stays as-is for viewing other members)
- Post-login/signup redirect (still lands on root)
- Footer TrocOS branding
- All other nav items (Listings, Members, My Listings, Exchanges)
- Username link in navbar-end (still goes to `edit_profile_path`)

## Acceptance Criteria

- [x] Authenticated users see "My Profile" instead of "TrocOS" in navbar brand
- [x] Unauthenticated users still see "TrocOS" in navbar brand
- [x] My Profile page shows user's name, bio, external URL, and member since date
- [x] Empty bio/URL show prompts linking to edit profile
- [x] "Edit Profile" button links to `edit_profile_path`
- [x] "Browse Listings" CTA button links to `listings_path`
- [x] Existing dashboard stats (balance, pending exchanges, interests) still display
- [x] Existing pending exchange alert still displays
- [x] Existing interests table still displays
- [x] All new text uses I18n keys with both en and fr translations
- [x] Page renders correctly in both English and French locales
- [x] Tests cover: page renders for authenticated user, profile info displayed, navbar text change

## Files to Modify

| File | Change |
|---|---|
| `app/views/layouts/application.html.erb` | Conditional navbar brand (TrocOS vs My Profile) |
| `app/views/dashboard/show.html.erb` | Restructure into 2-column layout with profile sidebar |
| `config/locales/en.yml` | Add new I18n keys |
| `config/locales/fr.yml` | Add new I18n keys |
| `test/controllers/dashboard_controller_test.rb` | Add tests for new page content |

## Open Questions (deferred)

- Should `/members/<own_id>` show a banner linking to My Profile? (can be a follow-up)
- Should the mobile navbar get a burger menu toggle? (pre-existing gap, separate concern)

## Sources

- **Origin brainstorm:** [docs/brainstorms/2026-03-24-my-profile-page-brainstorm.md](docs/brainstorms/2026-03-24-my-profile-page-brainstorm.md) — key decisions: replace TrocOS with My Profile in navbar, combine dashboard + member info, add Browse Listings CTA
- **Existing patterns:** `app/views/members/show.html.erb` (2-column layout), `app/views/dashboard/show.html.erb` (stat boxes + interests table)
- **Test pattern:** `test/controllers/profiles_controller_test.rb` (auth gating + content assertions)
