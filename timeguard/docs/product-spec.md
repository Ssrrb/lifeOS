# Product Spec (Implemented MVP Core)

## Scope

This repository now implements the deterministic core for:

1. Onboarding: goals -> guardrails profile -> weekly plan -> seed projects.
2. Calendar ingest + normalization with protected block detection and buffers.
3. Guardrails enforcement over today + next 7 days.
4. Daily brief generation with one highest-leverage adjustment.
5. Notes-backed project and daily brief write paths through `NotesClient` abstraction.

## Non-goals in this code layer

- Live Apple Calendar adapters.
- Direct Apple Notes API wiring.
- Continuous activity tracking.
- Notification delivery.
