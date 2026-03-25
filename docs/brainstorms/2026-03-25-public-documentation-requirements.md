---
date: 2026-03-25
topic: public-documentation
---

# Public Documentation Site

## Problem Frame

TrocOS has no public-facing presence beyond its GitLab repo. Prospective users and community operators discover it without a smooth introduction, and contributors lack a clear guide for hosting or OAuth setup. A documentation site serves two audiences: curious visitors who need to understand the value before the technical details, and operators/contributors who need step-by-step guidance to deploy and customize TrocOS.

## Requirements

- R1. A public documentation site is deployed to GitLab Pages from the main `trocos` repo, built with VitePress from a `site/` subfolder.
- R2. The site is available in English and French via VitePress i18n (two parallel content trees).
- R3. The home page (landing page) introduces TrocOS in an accessible, non-technical way — drawing on the manifesto. Goal: acquisition of users and potential contributors.
- R4. A "How it works" page explains listings and time exchanges clearly, without technical jargon. Target: curious visitors who may want to use or host TrocOS.
- R5. A "How to host" section covers deployment on Scalingo, Heroku, and Kamal, with step-by-step instructions for each.
- R6. An "OAuth setup" section covers GitHub, Discord, and Slack configuration (app creation, credentials, Rails config).
- R7. A "Contribute" page links to the GitLab repo (https://gitlab.com/cdlr75/trocos) and sets expectations for contributions.
- R8. The GitLab CI pipeline builds and deploys the site to GitLab Pages on every push to `main`.

## Success Criteria

- A visitor with no prior knowledge of TrocOS lands on the site and understands what it is and why it matters within 30 seconds.
- A community operator can follow the hosting docs end-to-end to deploy a working instance.
- The site is live at the GitLab Pages URL for the repo.

## Scope Boundaries

- No custom domain configuration in v1 — default GitLab Pages URL is acceptable.
- No blog, changelog, or versioned docs.
- The `docs/` folder in the repo (brainstorms, plans) is not part of the site — the site lives in `site/`.
- Content is written fresh for the documentation audience; it is informed by the README and manifesto but not a direct copy.

## Key Decisions

- **VitePress**: Clean default theme, first-class Markdown, built-in home page layout for the landing section. Good fit for mixed acquisition + technical docs.
- **English + French i18n**: VitePress supports parallel content trees per locale. Doubles content work but serves both French-speaking communities (primary target) and the broader open-source audience.
- **`site/` subfolder in main repo**: Keeps docs co-located with code for easier maintenance. The existing `docs/` folder is for internal brainstorms/plans and stays separate.

## Dependencies / Assumptions

- GitLab Pages is enabled for the `cdlr75/trocos` project.
- The existing `.gitlab-ci.yml` can be extended with a Pages job (a `pages` job that produces a `public/` artifact).

## Outstanding Questions

### Resolve Before Planning

_(none)_

### Deferred to Planning

- [Affects R2][Technical] VitePress i18n requires a specific directory structure (`/en/` and `/fr/` roots or locale-based routing) — planner should confirm the best layout given the content volume.
- [Affects R5][Needs research] Kamal deployment for a Rails app with PostgreSQL: verify current Kamal v2 conventions and whether a `deploy.yml` example should be included.
- [Affects R8][Technical] GitLab Pages requires a `pages` CI job with a `public/` artifact. Planner should check existing `.gitlab-ci.yml` structure before adding the job.

## Next Steps

→ `/ce:plan` for structured implementation planning
