# Repository Guidelines

## Project Structure & Module Organization
This repository is a Swift package centered on deterministic planning logic.

- `Sources/` contains production modules: `CoreModels`, `RulesEngine`, `CalendarKit`, `Templates`, `NotesInterop`, `TimeGuardCore`.
- `docs/` holds product and domain references (`product-spec.md`, `conventions.md`, `data-model.md`).
- `apps/` contains app shells/integration surfaces (`ios/`, `macos-helper/`).
- `scripts/` is reserved for automation (`bootstrap.sh`, `lint.sh`, `export-shortcuts.sh`), but scripts are currently placeholders.
- `packages/` currently contains empty module folders; use `Sources/` as the source of truth.

## Build, Test, and Development Commands
- `swift build` compiles all package targets defined in `Package.swift`.
- `swift test` runs the test suite (add tests before relying on this in CI).
- `swift package describe` prints target/dependency structure for quick verification.

Run commands from repo root:

```bash
swift build
swift test
```

## Coding Style & Naming Conventions
- Language: Swift 6 (`// swift-tools-version: 6.0`), target macOS 14 / iOS 17.
- Indentation: 4 spaces; keep lines readable and parameter lists vertically aligned.
- Naming: `UpperCamelCase` for types/protocols, `lowerCamelCase` for vars/functions, expressive enum cases (for example `meetingCapExceeded`).
- Prefer `let` over `var` unless mutation is required; keep services focused and deterministic.
- Keep cross-module models in `CoreModels`; avoid duplicating domain structs in feature modules.

## Testing Guidelines
- Framework: XCTest via SwiftPM (`swift test`).
- Place tests in `Tests/<ModuleName>Tests/`.
- File naming: `<TypeName>Tests.swift`; test method naming: `test<Behavior>()`.
- Prioritize pure logic coverage in `RulesEngine` and `TimeGuardCore` before adapter layers.

## Commit & Pull Request Guidelines
- Follow Conventional Commits (observed: `feat: ...`), e.g. `fix: guardrail bedtime comparison`.
- Keep commits scoped to one concern; include docs updates when behavior changes.
- PRs should include a concise summary.
- PRs should list affected modules/paths (for example `Sources/RulesEngine`).
- PRs should include test evidence (`swift test` output or rationale if no tests).
- PRs should link the relevant issue or spec section.
- PRs should include screenshots only for UI changes in `apps/`.
