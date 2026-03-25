---
date: 2026-03-24
topic: my-profile-page
---

# My Profile Page — Consolidate Dashboard & Member Profile

## What We're Building

Replace the current empty-feeling dashboard with a richer "My Profile" page that combines dashboard stats, membership info, and a clear call-to-action to browse listings. Also fix navbar clarity by replacing the ambiguous "TrocOS" brand link with an explicit "My Profile" link.

## Why This Approach

The current dashboard is a dead end for new users — three zeros and an empty table. The most engaging page (listings index) is one click away but not obvious. Meanwhile, the "TrocOS" navbar link doesn't communicate that it leads to the dashboard. Consolidating dashboard + member profile into "My Profile" solves both problems: the page has useful content from day one (membership info, edit link, browse listings CTA), and the navbar link is self-explanatory.

## Key Decisions

- **Navbar:** Replace "TrocOS" brand link with "My Profile" nav link (root path). Branding stays in footer only.
- **My Profile page (root `/`)** combines:
  - Current dashboard stats (balance, pending exchanges, active interests)
  - Membership info from existing `/members/:id` view (bio, links, etc.)
  - Link to edit profile
  - Prominent "Browse Listings" call-to-action
- **No route changes:** Root still maps to the same controller action (renamed or kept).
- **`/members/:id` stays as-is** for viewing other members publicly.
- **Drop "TrocOS" from navbar** — already present in footer.

## Open Questions

- Should the controller be renamed from `dashboard` to `profile` (or keep `dashboard`)?
- Exact layout/arrangement of the combined sections on the page.

## Next Steps

→ `/ce:plan` for implementation details
