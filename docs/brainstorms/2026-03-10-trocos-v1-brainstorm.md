---
date: 2026-03-10
topic: trocos-v1
---

# TrocOS v1

## What We're Building

TrocOS is an open source platform that turns passive community member directories into active, collaborative economies. Members list their skills (offers) and needs (requests), then exchange time — 1 hour of coding = 1 hour of marketing — using a time bank model, without exchanging money.

## Target

Online communities (Discord, Slack, etc.). Single-tenant: one deployment = one community.

## Core Concepts

- **Members** — community participants with a profile, skills, and a time bank balance
- **Offers** — skills/services a member is willing to provide (e.g., "Rails development", "Logo design")
- **Requests** — skills/services a member needs (e.g., "Need help with SEO", "Looking for copywriting")
- **Exchanges** — a recorded time transaction between two members; both parties confirm hours; the provider earns time, the requester spends it
- **Time Bank** — each member has a balance in hours; starts at a seed amount (admin-configurable, default 5 hours); goes up when you help, down when you receive help
- **Categories** — admin-managed predefined categories (e.g., Design, Development, Marketing) for organizing offers and requests

## Key Decisions

- **Offers + Requests model**: members post both what they can do and what they need. No project abstraction in v1.
- **Time bank balances**: flexible credit system — help anyone, earn hours, spend with anyone else. Not limited to direct swaps.
- **No built-in messaging**: communication happens on the community's existing platform (Discord/Slack). Members link to their external profiles.
- **Single-tenant**: no multi-tenancy. One instance per community. Simplifies auth, data model, and deployment.
- **Auth**: email/password + OAuth (Discord/Slack/GitHub). Supports both invite flows and social login.
- **Tech stack**: Rails 8, PostgreSQL, Bulma.

## Resolved Decisions

- **Seed balance**: admin-configurable, default 5 hours
- **Categories**: admin-managed predefined categories (no free-form tags)
- **Admin powers**: invite members, remove/deactivate members, manage categories, set seed balance, view all exchanges. No exchange approval — exchanges are peer-to-peer.
- **Ratings/reviews**: not in v1. Trust comes from existing community relationships.
- **Exchange hour limits**: no min/max in v1. Members self-regulate.

## Next Steps

-> `/ce:plan` for implementation details
