# TimeGuard

TimeGuard is a deterministic planning core that turns onboarding goals into guardrails, weekly calendar blocks, and actionable daily briefs.

## Implemented Core Modules

- `CoreModels`: shared domain models for goals, guardrails, timeline, violations, and briefs.
- `RulesEngine`: canonical label detection and guardrails evaluation.
- `CalendarKit`: calendar ingest normalization, automatic transition/travel buffers, and `CalendarClient` adapters (`InMemoryCalendarClient`, `EventKitCalendarClient`).
- `Templates`: canonical Apple Notes project template rendering.
- `NotesInterop`: async `NotesClient` abstraction with `InMemoryNotesClient` and `ShortcutsNotesClient` (App Intents/Shortcuts bridge).
- `TimeGuardCore`: onboarding orchestration, ingest/evaluate flow, project creation, and daily brief generation.

## Build and Test

```bash
swift test
```

## MVP Flow

1. Run onboarding interview input through `OnboardingService`.
2. Normalize calendar events with `CalendarIngestor`.
3. Evaluate timeline against profile via `GuardrailsEvaluator`.
4. Generate `DailyBrief` with one highest-leverage recommendation.
5. Persist project and daily-brief notes with `NotesClient`.
