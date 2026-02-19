# Onboarding Interview Contract

`OnboardingInterviewInput` captures:

- Goals (`GoalInput`): name, domain, purpose, weekly sessions, session minutes.
- Guardrails defaults: bedtime cutoff, meeting cap/window, focus targets.
- Buffer rules: transition and travel minutes.
- Scheduling preference: preferred practice start hour.
- Non-negotiables (`NonNegotiableCommitment`).

`OnboardingService` outputs:

- `GuardrailsProfile`
- `WeeklyPlanBlock[]`
- `Project[]` (top 3 seeded projects)
