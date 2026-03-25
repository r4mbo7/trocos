---
title: "feat: Add public documentation site with GitLab Pages"
type: feat
status: completed
date: 2026-03-25
origin: docs/brainstorms/2026-03-25-public-documentation-requirements.md
---

# feat: Add public documentation site with GitLab Pages

## Overview

Create a bilingual (EN/FR) public documentation site for TrocOS using VitePress, hosted on GitLab Pages. The site serves two audiences: curious visitors (non-technical landing page + how it works) and operators/contributors (hosting guides, OAuth setup, contribute). Built in a `site/` subfolder of the main repo, deployed via a new `pages` job in `.gitlab-ci.yml`.

## Problem Frame

TrocOS has no public-facing presence. Prospective users discover it via the GitLab repo without any smooth introduction. Community operators who want to self-host have no step-by-step guide. A public docs site addresses acquisition and operator enablement in one artifact. (see origin: `docs/brainstorms/2026-03-25-public-documentation-requirements.md`)

## Requirements Trace

- R1. VitePress site in `site/` subfolder, deployed to GitLab Pages
- R2. English + French via VitePress i18n (parallel content trees)
- R3. Home page: accessible, non-technical TrocOS introduction — acquisition goal
- R4. How it works: listings and time exchanges, no technical jargon
- R5. How to host: Scalingo, Heroku, Kamal with step-by-step instructions
- R6. OAuth setup: GitHub, Discord, Slack configuration guide
- R7. Contribute page linking to `https://gitlab.com/cdlr75/trocos`
- R8. GitLab CI `pages` job deploys on every push to `main`

## Scope Boundaries

- No custom domain — default GitLab Pages URL (`cdlr75.gitlab.io/trocos/`)
- No blog, changelog, or versioned docs
- `docs/` folder (brainstorms, plans) is internal-only; not part of the site
- Content is written for the docs audience, informed by README/manifesto but not a verbatim copy

## Context & Research

### Relevant Code and Patterns

- `MANIFESTO.md` — primary copy source for home page: tagline, four pillars, CTA
- `README.md` — authoritative source for hosting setup, OAuth config, and exchange flow
- `.gitlab-ci.yml` — currently `test` stage only (rubocop + rails tests); must be extended
- `config/initializers/omniauth.rb` — GitHub/Discord/Slack scopes for the OAuth guide
- Root `package.json` — belongs to Rails/Bulma (`"name": "app"`); VitePress must be isolated in `site/package.json`
- `.ruby-version`: Ruby 3.2.2 / `.node-version`: Node 24.13.0 (use `node:24` in CI job)

### Institutional Learnings

- No `docs/solutions/` directory exists yet.

### External References

- VitePress i18n: root locale lives directly under `site/` (no `/en/` subdir); only non-root locales get subdirectories
- VitePress `outDir: '../public'` (relative to `site/`) writes built output to repo-root `public/`
- GitLab Pages: job must be named exactly `pages`, artifact path must be `public`
- Kamal v2: `proxy:` replaces `traefik:`, `.kamal/secrets` replaces `.env`, SSL is automatic via `ssl: true`
- VitePress `base` must be `/trocos/` for project Pages URL (`cdlr75.gitlab.io/trocos/`)

## Key Technical Decisions

- **Isolated VitePress install**: `site/package.json` is a separate npm project. Do not merge with root `package.json` (which is Rails-specific, named `"app"`).
- **Root locale = English**: English content lives directly under `site/` (no `/en/` subdir). French at `site/fr/`. Avoids the redirect-from-`/` problem that the `/en/` approach requires.
- **`outDir: '../public'`**: VitePress writes built output to repo-root `public/`, matching GitLab Pages convention without a copy step in CI.
- **`base: '/trocos/'`**: Required for project Pages URL. Without this, all assets and links break on deployment. Must be set in `site/.vitepress/config.ts`.
- **`node:24-alpine` in CI**: Matches local `.node-version` (24.13.0). Avoids the `curl | bash nodesource` pattern used in the `tests` job.
- **`pages` as a separate CI stage**: GitLab Pages requires the job to be named `pages` and run in a dedicated stage. The stage must be declared in `stages:`.

## Open Questions

### Resolved During Planning

- **VitePress i18n layout**: Root locale at `site/`, French at `site/fr/`. No `/en/` prefix to avoid redirect complexity.
- **`base` path**: `/trocos/` for project GitLab Pages URL. Will need updating if a custom domain is added later.
- **`outDir`**: `../public` (relative to `site/.vitepress/`) — writes to `trocos/public/`. GitLab Pages artifact `paths: [public]` captures it correctly.

### Deferred to Implementation

- **Scalingo-specific setup steps**: Scalingo buildpack behavior for Rails 8 may differ from standard Heroku. Verify during content writing.
- **`base` in i18n context**: Confirm VitePress applies `base` correctly to language-switcher links and sidebar paths in i18n mode (test locally before pushing).
- **Node version in `tests` job**: The existing job installs Node 20 but `.node-version` pins 24. Fixing this mismatch is out of scope for this plan but should be tracked.

## High-Level Technical Design

> *This illustrates the intended approach and is directional guidance for review, not implementation specification. The implementing agent should treat it as context, not code to reproduce.*

**Content tree (final state of `site/`):**

```
site/
├── .vitepress/
│   └── config.ts              ← i18n defineConfig: root (EN) + fr locale
├── index.md                   ← EN home page (layout: home, hero from manifesto)
├── how-it-works.md            ← EN listings + exchanges explanation
├── hosting/
│   ├── index.md               ← EN hosting overview
│   ├── scalingo.md
│   ├── heroku.md
│   └── kamal.md
├── oauth.md                   ← EN GitHub/Discord/Slack guide
├── contribute.md              ← EN contribute + repo link
├── fr/
│   ├── index.md               ← FR home page
│   ├── how-it-works.md
│   ├── hosting/
│   │   ├── index.md
│   │   ├── scalingo.md
│   │   ├── heroku.md
│   │   └── kamal.md
│   ├── oauth.md
│   └── contribute.md
└── package.json
```

**VitePress `config.ts` shape (directional):**

```
defineConfig({
  base: '/trocos/',
  outDir: '../public',
  locales: {
    root: { label: 'English', lang: 'en-US', themeConfig: { nav, sidebar } },
    fr:   { label: 'Français', lang: 'fr-FR', link: '/fr/', themeConfig: { nav, sidebar } }
  },
  themeConfig: { socialLinks: [{ icon: 'gitlab', link: '...' }] }
})
```

Each locale has its own `nav` and `sidebar`. Sidebar keys must be fully qualified per locale (e.g., `/hosting/` for EN, `/fr/hosting/` for FR).

## Implementation Units

- [ ] **Unit 1: VitePress scaffolding**

  **Goal:** Create the `site/` VitePress project: `package.json`, `config.ts` with i18n + base/outDir, placeholder `index.md` files, and update `.gitignore`.

  **Requirements:** R1, R2

  **Dependencies:** None

  **Files:**
  - Create: `site/package.json`
  - Create: `site/.vitepress/config.ts`
  - Create: `site/index.md` (EN stub)
  - Create: `site/fr/index.md` (FR stub)
  - Modify: `.gitignore` — add `site/node_modules/`, `site/.vitepress/cache/`, `public/` (built output)

  **Approach:**
  - `site/package.json`: name it `trocos-site`, add `vitepress` as dev dependency, add `docs:dev` and `docs:build` scripts pointing at the `site/` directory
  - `config.ts`: set `base: '/trocos/'`, `outDir: '../public'`, define `locales` for `root` (EN) and `fr` (FR) with nav and sidebar matching the content structure
  - Both stubs need `layout: home` frontmatter to verify the home layout renders
  - The existing root `package.json` (Rails/Bulma) must not be modified

  **Patterns to follow:**
  - VitePress 1.x `defineConfig` with `locales` object
  - Locale-specific `themeConfig.nav` and `themeConfig.sidebar`; shared items (socialLinks, logo) at top-level `themeConfig`

  **Test scenarios:**
  - `cd site && npm install && npx vitepress dev` starts a local dev server without errors
  - The language switcher appears in the navbar and navigates to `/fr/`
  - Built output (`npx vitepress build`) writes to repo-root `public/` directory

  **Verification:**
  - `site/node_modules/` exists after `npm install`
  - Dev server starts at `localhost:5173` (or similar) without config errors
  - `vitepress build` completes and `public/index.html` exists at repo root

---

- [ ] **Unit 2: Acquisition content — home page and how it works (EN + FR)**

  **Goal:** Write the two non-technical pages (home + how it works) in both languages. These are the acquisition-focused pages targeting curious visitors.

  **Requirements:** R3, R4

  **Dependencies:** Unit 1 (VitePress config and directory structure in place)

  **Files:**
  - Modify: `site/index.md` — EN home page with `layout: home`, hero, features sections
  - Modify: `site/fr/index.md` — FR home page
  - Create: `site/how-it-works.md` — EN
  - Create: `site/fr/how-it-works.md` — FR

  **Approach:**
  - **Home page hero**: draws from manifesto tagline ("Talent is everywhere, budget is elsewhere"), a concise one-sentence description of TrocOS, and two CTAs: "How it works" (internal link) and "Get started on GitLab" (external link to repo)
  - **Home page features section**: three feature blocks mapping to the manifesto pillars — time as currency, asynchronous reciprocity, open-source self-hosted
  - **How it works**: prose + short numbered steps. Cover: (1) what a listing is (offer vs request), (2) browsing the member directory, (3) creating an exchange, (4) dual confirmation, (5) balance update. No code, no technical terms. Use the "How Exchanges Work" section of `README.md` as source but rewrite for a non-technical visitor.
  - French translation should be idiomatic, not machine-translated. Tone: warm and collaborative (consistent with the manifesto).

  **Test scenarios:**
  - Home page renders with hero, feature blocks, and both CTA buttons
  - Language switcher navigates between EN and FR home pages without 404
  - "How it works" link from home page navigates correctly (accounting for `base: '/trocos/'`)
  - No broken internal links on either page

  **Verification:**
  - Both home pages display correctly in `vitepress dev`
  - All internal links resolve (VitePress warns on broken links by default)

---

- [ ] **Unit 3: Operator/contributor docs (hosting, OAuth, contribute) — EN + FR**

  **Goal:** Write the technical sections targeting community operators and contributors.

  **Requirements:** R5, R6, R7

  **Dependencies:** Unit 1

  **Files:**
  - Create: `site/hosting/index.md` — EN overview + comparison table
  - Create: `site/hosting/scalingo.md` — EN
  - Create: `site/hosting/heroku.md` — EN
  - Create: `site/hosting/kamal.md` — EN
  - Create: `site/oauth.md` — EN
  - Create: `site/contribute.md` — EN
  - Create: `site/fr/hosting/index.md`, `site/fr/hosting/scalingo.md`, `site/fr/hosting/heroku.md`, `site/fr/hosting/kamal.md` — FR
  - Create: `site/fr/oauth.md` — FR
  - Create: `site/fr/contribute.md` — FR

  **Approach:**
  - **Hosting overview** (`hosting/index.md`): brief comparison of the three deployment options — managed PaaS (Scalingo, Heroku) vs self-managed (Kamal). Help operators choose based on their situation.
  - **Scalingo**: step-by-step — create app, add PostgreSQL add-on, set env vars (RAILS_MASTER_KEY, DATABASE_URL), deploy from GitLab, run `bin/rails trocos:setup`
  - **Heroku**: same structure as Scalingo — create app, Heroku Postgres add-on, config vars, deploy, setup task
  - **Kamal**: Kamal v2 conventions — annotated `config/deploy.yml` covering `service`, `image`, `proxy` (with `ssl: true`), `env.secret`, `accessories.postgres`. `.kamal/secrets` setup. Commands: `kamal setup`, `kamal deploy`, `kamal app exec 'bin/rails db:migrate'`. Note that Kamal v2 uses `proxy:` not `traefik:` and `.kamal/secrets` not `.env`.
  - **OAuth**: one section per provider (GitHub, Discord, Slack). Each section: (1) create OAuth app in the provider's developer console, (2) set redirect URL to `https://your-domain.com/auth/PROVIDER/callback`, (3) add credentials to `bin/rails credentials:edit`. Copy the YAML structure from `README.md`. Reference `config/initializers/omniauth.rb` for scopes (GitHub: `user:email`, Discord: `identify email`, Slack: `openid,email,profile`).
  - **Contribute**: short page — what TrocOS is built with (Rails 8, Bulma, Hotwire, Solid Queue, Pundit), how to run tests (`bin/rails test`), link to the GitLab repo, note that issues/MRs are welcome
  - French translations follow same content as English; idiomatic tone

  **Test scenarios:**
  - All hosting pages reachable via sidebar nav in both locales
  - OAuth guide includes correct callback URL pattern and credentials YAML structure
  - Contribute page GitLab link (`https://gitlab.com/cdlr75/trocos`) is correct
  - No broken internal links (VitePress build check)

  **Verification:**
  - `vitepress build` completes without broken-link warnings
  - All sidebar nav items in both EN and FR resolve to existing pages

---

- [ ] **Unit 4: GitLab CI Pages job**

  **Goal:** Extend `.gitlab-ci.yml` with a `pages` stage and job that builds the VitePress site and publishes it to GitLab Pages on every push to `main`.

  **Requirements:** R8

  **Dependencies:** Unit 1 (VitePress build must work locally before wiring CI)

  **Files:**
  - Modify: `.gitlab-ci.yml`

  **Approach:**
  - Add `pages` to the `stages` list (after `test`)
  - Add a `pages` job:
    - `image: node:24-alpine` — matches local `.node-version` (24.13.0)
    - `stage: pages`
    - `cache:` keyed on `site/package-lock.json`, paths `site/node_modules/`
    - `before_script:` — `cd site && npm ci`
    - `script:` — `npx vitepress build`
    - `artifacts: paths: [public]`
    - `rules:` — only on `$CI_COMMIT_BRANCH == $CI_DEFAULT_BRANCH` (avoids deploying from feature branches)
  - The job does not need PostgreSQL, Ruby, or the Rails test infrastructure — it is fully isolated

  **Test scenarios:**
  - CI `pages` job runs on push to `main` and completes successfully
  - CI `pages` job does not run on non-`main` branches
  - GitLab Pages URL (`cdlr75.gitlab.io/trocos/`) serves the built site
  - The `test` stage jobs are unaffected by the new stage

  **Verification:**
  - Pipeline passes with the `pages` job green
  - GitLab project → Deploy → Pages shows the site as active
  - Home page loads at the Pages URL with correct assets (no 404s from missing `base` prefix)

## System-Wide Impact

- **Rails app**: None. VitePress is entirely static, isolated in `site/`, and does not touch any Rails code, routes, or assets.
- **Root `package.json`**: Not modified. The Bulma CSS build continues to work independently.
- **`.gitignore`**: Needs entries for `site/node_modules/`, `site/.vitepress/cache/`, and `public/` (the built output). The Rails app has its own `public/` directory but it's static error pages only — built VitePress output will be generated at deploy time and should not be committed.
- **CI pipeline**: Adding a `pages` stage increases total pipeline time slightly. The `pages` job is independent of `test` jobs and can run in parallel with `test` if `pages` is added to the `test` stage — but keeping it separate is clearer and allows `pages` to only run on `main`.
- **GitLab Pages `public/` artifact**: This is the repo-root `public/` directory. The Rails app also has `public/` (error pages, assets). Since the VitePress output goes to `public/` only during CI (not committed to git), and the GitLab Pages artifact is ephemeral, there is no conflict. However, the Rails `public/` content (404.html, 500.html) will not appear in the Pages site. This is acceptable — the static site has its own error handling.

## Risks & Dependencies

- **GitLab Pages must be enabled** on the `cdlr75/trocos` project settings. Verify in GitLab → Settings → Pages before the first push.
- **`base: '/trocos/'` coupling**: If the project is later moved to a group, renamed, or given a custom domain, `base` must be updated in `config.ts`. Document this in the contribute page or a comment in the config.
- **VitePress i18n sidebar gotcha**: Sidebar paths must be fully qualified per locale (e.g., `/hosting/` for EN, `/fr/hosting/` for FR). Missing this causes broken sidebar navigation.
- **Rails `public/` conflict in dev**: Running `vitepress build` locally writes to `public/` at the repo root, which is also tracked by Rails. Add `public/` to `.gitignore` (already planned in Unit 1), but verify that Rails static file serving and tests are not affected.
- **`package-lock.json` in `site/`**: Must be committed so CI cache key is stable and `npm ci` works deterministically.

## Documentation / Operational Notes

- After first successful deployment, document the Pages URL in the `README.md` (add a "Documentation" or "Docs" link near the top). This is a small follow-up task, not part of this plan.
- If a custom domain is added later, update `base` in `config.ts` and configure the domain in GitLab → Settings → Pages → Custom domains.

## Sources & References

- **Origin document:** [docs/brainstorms/2026-03-25-public-documentation-requirements.md](docs/brainstorms/2026-03-25-public-documentation-requirements.md)
- Manifesto copy: [MANIFESTO.md](MANIFESTO.md)
- Setup and OAuth source: [README.md](README.md)
- OmniAuth scopes: [config/initializers/omniauth.rb](config/initializers/omniauth.rb)
- Existing CI: [.gitlab-ci.yml](.gitlab-ci.yml)
- VitePress i18n docs: https://vitepress.dev/guide/i18n
- VitePress deploy (GitLab Pages): https://vitepress.dev/guide/deploy
- Kamal v2 docs: https://kamal-deploy.org/docs/upgrading/overview/
