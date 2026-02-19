# LIFEOS (TimeGuard) — Professional Project Structure

## 1. Product Overview

### 1.1 Purpose
LIFEOS converts user intent (goals) into enforceable scheduling constraints (guardrails) and a default weekly time map. The MVP uses:
- **Calendar** as the only live signal (schedule truth).
- **Apple Notes** as the only project memory (project database).
- **Deterministic rules** for enforcement and recommendations (LLM optional, non-authoritative).

### 1.2 Core User Outcomes
- A weekly plan that protects focus and practice time aligned to goals.
- A daily brief that is purpose-driven, calendar-derived, and guardrails-compliant.
- Lightweight project creation and updates stored in Notes and reflected in calendar blocks.
- A decision queue that highlights conflicts and recommends one high-leverage adjustment.

### 1.3 Non-Goals (MVP)
- Continuous activity tracking.
- Complex task management or time logging.
- Notifications beyond calendar-risk alerts.
- Multiple “live” data sources beyond calendar events.

---

## 2. Functional Scope (Modules)

### Module 0 — Onboarding (Goals → Guardrails → Weekly Plan → Seed Projects) **(NEW)**
**Purpose:** Convert goals and preferences into a stored Guardrails Profile and an initial Weekly Calendar Plan.

**Inputs**
- User goals across domains (e.g., Engineering, Tennis, Violin, Reading, Writing)
- Goal descriptions (why now, desired cadence, constraints/preferences)
- Current calendar(s), working hours, commute/travel buffer defaults
- Energy profile (morning/evening focus), days to avoid meetings, preferred practice times
- Non-negotiables (family time, eating, workouts, religious commitments, etc.)

**Outputs**
1. **Guardrails Profile** (stored, editable)
   - Sleep window / bedtime cutoff
   - Max meetings per day + meeting-hours window
   - Minimum focus blocks per day (count + duration)
   - Minimum domain blocks per week (e.g., Tennis 3×60m)
   - Buffer rules (before/after meetings, travel buffers)
   - “Do not schedule” zones (protected blocks + personal constraints)

2. **Personalized Weekly Calendar Plan**
   - Proposes and optionally writes recurring:
     - Protected focus blocks
     - Domain practice blocks aligned to goals/cadence
     - Weekly review block (project review cadence)
   - Labels + tagging conventions (for reliable detection)

3. **Project Seed List**
   - Initializes top 1–3 “active” projects from goals (Notes-backed)

**Interaction**
- Setup interview (5–10 prompts) → generate guardrails + proposed weekly blocks → user approves → write to calendar + create seeded project notes.

---

### Module 1 — Calendar Ingest + Guardrails Enforcement
**Purpose:** Read the schedule horizon and compute a normalized timeline, protected blocks, and violations.

**Responsibilities**
- Read **today + next 7 days** from calendar(s)
- Apply Guardrails Profile:
  - bedtime cutoff
  - max meetings/day and meeting-hours window
  - minimum focus blocks/day (and minimum focus minutes)
  - buffer rules (travel/transition)
  - preserve protected blocks (“do not book”)

**Outputs**
- Normalized timeline (events + buffers)
- Violations list
- Availability windows for adjustments

---

### Module 2 — Daily Brief (Purpose-Driven, One Screen)
**Purpose:** Provide a 30-second, goal-aware summary and one recommended adjustment.

**Inputs**
- Today’s events + travel buffers
- Existing protected blocks (focus/practice)
- Guardrails Profile (sleep cutoff, meeting caps, focus mins, buffers)
- Project priorities (from Notes metadata)
- Weekly Plan adherence (domain blocks vs target this week)

**Outputs**
1. Today’s Mission (1–3 outcomes mapped to projects/goals)
2. Protected blocks (start/stop + do-not-book)
3. Commitments (non-negotiables)
4. Operational alerts
   - overbooked
   - no focus time
   - late meetings violating bedtime
   - off-track domain practice vs weekly plan
5. One adjustment suggestion (highest-leverage single change)

Optional: Write the Daily Brief to Notes.

---

### Module 3 — Project Creation Across Domains (Notes-Backed)
**Purpose:** Create and advance projects via canonical Apple Notes templates and optional calendar block creation.

**Capabilities**
- Single “Create Project” command generates a project note from template
- Optional: create first focus blocks/milestones on calendar (guardrails + weekly plan)
- Ongoing: “append update” to project note as decisions are made

---

### Module 4 — Apple Notes Connectivity (MVP)
**Purpose:** Make Apple Notes the project database without overbuilding.

**Integration Options**
- **Option A (Recommended): Shortcuts**
  - Create Project Note
  - Append Project Update
  - Daily Brief to Notes
- **Option B: macOS AppleScript helper**
  - Deterministic note creation, folder placement, consistent formatting
- **Option C (Nice-to-have): Linking/navigation**
  - Deep links for cross-referencing notes

---

## 3. Standards and Conventions

### 3.1 Apple Notes Canonical Project Note Template
**One note per project. Standard header for reliable parsing:**
- Project: (name)
- Domain: Engineering / Tennis / Violin / etc.
- Purpose: (why this matters now)
- Definition of Done: (clear exit)
- Next 3 Actions: (not a task dump)
- Milestones: (optional)
- Cadence: weekly review day/time
- Links: calendar links, docs, reference notes
- Decision Log: append-only entries (date → decision → rationale)

---

### 3.2 Calendar Labeling and Detection Rules **(NEW)**
**Block types (labels)**
- Protected Focus: `FOCUS — <Project/Outcome>`
- Practice/Training: `PRACTICE — <Domain> — <Goal>`
- Review: `REVIEW — Weekly Projects`
- Commitment: `COMMITMENT — <Name>`

**Detection rules**
- Protected blocks: events with `FOCUS —` prefix (or dedicated calendar)
- Practice blocks: events with `PRACTICE —`
- Review blocks: events with `REVIEW —`
- Detected protected blocks become “do not book” unless explicitly overridden

---

## 4. MVP Interaction Model (User Flows)

### 4.1 First Run: Onboarding
1) Capture goals + descriptions + constraints  
2) Generate:
- Guardrails Profile
- Proposed Weekly Calendar Plan
- Seed 1–3 project notes  
3) User approves → system writes recurring blocks

---

### 4.2 Daily: Morning Brief
- Read calendar
- Read top 3 active projects (from Notes folder/metadata)
- Produce Daily Brief
- Optionally write Daily Brief to a “Daily Brief” note (or display in lightweight UI)

---

### 4.3 Ongoing: Create/Advance Projects
**Command:** `create project "<Name>" domain "<Domain>" purpose "<Purpose>" ...`
- Creates a canonical project note from template
- Optionally creates 2–3 calendar blocks this week labeled with the project name (protected), consistent with guardrails + weekly plan

**Project is “real” if**
- It exists as a Notes project note with standard header
- Calendar blocks reference it via `FOCUS — <Project/Outcome>`

---

### 4.4 Decision Queue (Calendar-First)
Instead of logging activity, triage conflicts and choices:
- “Two meetings removed your only focus block”
- “No tennis blocks scheduled this week (weekly plan expects 3×60m)”
- “Late meeting threatens bedtime constraint”

Each item includes:
- Decision → impact → recommendation → approve action

---

## 5. Implementation Boundaries (High-Leverage Constraints)
- Calendar is the only live signal in MVP.
- Notes are the only project memory.
- No continuous tracking.
- No notifications except calendar-risk alerts.
- Onboarding is the only place preferences/guardrails are defined; everything else executes against them.

---

## 6. Post-MVP Increment (Still No Activity Tracking)
### Weekly Project Review Generator
- Scan project notes
- Summarize status
- Propose next week’s focus/practice blocks
- Update the personalized weekly calendar plan

---

## 7. Technical Architecture (Apple-First)

### 7.1 Client
- Language/UI: Swift 5.9+ / SwiftUI
- Architecture: TCA (preferred for speed + testability) or MVVM + Swift Concurrency
- Calendar integration: EventKit (read/write, recurring rules, availability windows)
- Automations/commands: App Intents (Siri/Shortcuts actions)
- Storage (local-first): SQLite via GRDB (or Core Data), Keychain for sensitive items
- Parsing:
  - Deterministic parsers for `FOCUS —`, `PRACTICE —`, `REVIEW —`
  - Deterministic parsers for Notes project template headers

### 7.2 Notes Integration (MVP-Ready)
- **Shortcuts-first** (recommended)
  - Ship shortcut pack: Create Note / Append Update / Write Daily Brief
  - Trigger via URL scheme / App Intents where possible
- Optional macOS helper (AppleScript) for deterministic folder placement/formatting

### 7.3 Brain Layer (Rules First, AI Optional)
- Rules engine: pure Swift module computes:
  - guardrails compliance
  - schedule feasibility
  - alerts + single best adjustment
- LLM optional: onboarding interview synthesis/wording only; enforcement remains deterministic

### 7.4 Distribution / DevOps
- Repo: GitHub + Actions
- CI: build + unit tests + lint (SwiftFormat/SwiftLint)
- Release: TestFlight (iOS), notarized DMG (macOS helper) if shipped

---

## 8. Repository Structure (Monorepo: Apps + Packages)

### 8.1 Layout
timeguard/
  README.md
  docs/
    product-spec.md
    conventions.md              # FOCUS/PRACTICE/REVIEW rules, parsing
    onboarding-interview.md     # prompts + data capture
    data-model.md               # GuardrailsProfile, WeeklyPlan, Project model
    shortcuts/
      create-project.shortcut
      append-update.shortcut
      daily-brief-to-notes.shortcut

  apps/
    ios/
      TimeGuardApp/
      TimeGuardApp.xcodeproj
    macos-helper/
      NotesBridge/
      NotesBridge.xcodeproj

  packages/
    CoreModels/                 # types + serialization
    RulesEngine/                # guardrails, scoring, suggestions
    CalendarKit/                # EventKit adapters + recurrence helpers
    NotesInterop/               # Shortcut payloads + parsers (no Notes SDK)
    Templates/                  # note templates + brief templates
    Utilities/                  # logging, time math, string parsing

  scripts/
    bootstrap.sh
    export-shortcuts.sh
    lint.sh

  .github/
    workflows/
      ci.yml
      release.yml

### 8.2 Branching + Releases
- main always green
- feature/* short-lived
- tags: ios-v0.1.0, macos-v0.1.0
- schema migrations in packages/CoreModels/Migrations

---

## 9. MVP Build Plan (Fastest Path)
1) Calendar read + tag detection (FOCUS/PRACTICE/REVIEW)
2) GuardrailsProfile storage + editor
3) Daily Brief generation (even before writing anything)
4) Onboarding that writes recurring blocks
5) Shortcuts pack for Notes (Create/Append/Brief)

Result: define preferences once → calendar is the live signal → notes are memory → brief + decisions drive daily behavior.

---

## 10. Data Model (Minimal, Stable)
- Goal { id, domain, name, description, desiredCadence, constraints }
- GuardrailsProfile {
    sleepWindow,
    bedtimeCutoff,
    meetingCapPerDay,
    meetingHoursWindow,
    minFocusBlocksPerDay,
    minFocusMinutesPerDay,
    domainMinimums,
    buffers,
    doNotScheduleZones
  }
- WeeklyCalendarPlan { recurringRules[], labels, detectionRules }
- ProjectRef { name, domain, purpose, cadence, noteIdentifier(optional), priorityRank }
