# AGENTS.md — WOA Agent Contract

This file is read automatically at the start of every Copilot Chat / Copilot
coding agent session — no `/command` required. It is an **always-on**
constraint layer, same tier as `.github/copilot-instructions.md`. Unlike
`.github/prompts/*.prompt.md`, nothing here depends on a feature prompt
being invoked, so these rules apply to every generation, edit, and refactor,
not just the ones that reference the architecture prompt.

## Platform constraint (hard rule, never overridable by a feature prompt)

WOA targets **macOS desktop only**. Never introduce iOS-only frameworks,
types, or modifiers — including inside "UI field" or form-input code, which
is where this has leaked before.
Target version is **macOS 14** or higher

Forbidden, regardless of context:

- `import UIKit`
- `UIColor`, `UIFont`, `UIImage`, `UIView`, `UIViewController`
- `UIApplication`, `UIScreen`, `UIDevice`
- SwiftUI modifiers that are iOS-only: `.navigationBarTitle`, `.navigationBarItems`,
  `.statusBar(hidden:)`, `.navigationViewStyle(StackNavigationViewStyle())`
- `UIKit`-backed `UIViewRepresentable` wrappers
- Any `#if os(iOS)` branch that contains real (non-stub) implementation code

Required instead:

- `import AppKit` when an AppKit bridge is genuinely needed
- `NSColor`, `NSFont`, `NSImage`, `NSView`, `NSViewController` for AppKit interop
- macOS-native SwiftUI navigation (`NavigationSplitView`, `.toolbar`, `.navigationTitle`)
- `NSOpenPanel` / `NSSavePanel` for file selection (already required by the
  database onboarding flow)

**If a requested UI behavior seems to need an iOS-only API, stop and ask for
the AppKit/macOS-SwiftUI equivalent instead of silently adding the iOS
import.** Do not "fix it later" — do not emit the iOS code at all.

## Layered architecture (always enforced)

View → ViewModel → Service → Repository → Storage. Views never contain
persistence, validation, or migration logic — see
`.github/copilot-instructions.md` for the full rule set (sandboxing, SQLite
location, error handling, logging, concurrency, path handling). That file
is the canonical source for those rules; this file does not duplicate them
to avoid drift between two "always-on" documents.

## Feature-first source organization

The source tree under `src/WOA` is organized primarily by business feature or
entity, not by architectural layer. Put a feature's related view, view model,
model, repository/service, and feature-specific utility in the same top-level
feature folder. Keep architectural suffixes and file names, for example
`PazienteDetailView.swift`, `PazienteDetailViewModel.swift`,
`PatientRepository.swift`, and `DatabaseMigrationService.swift`.

Use only a small set of cross-cutting technical folders:

- `Application` for app startup, shell navigation, and app-wide coordination
- `Shared` for components owned by no single feature
- `DesignSystem` for reusable visual primitives
- `Authentication` for Google/OAuth implementation
- `Database` for database workflow, persistence, migrations, and SQLite utilities
- `Infrastructure` for app-wide logging and infrastructure
- `Resources` for plist, entitlements, and other resource files

Do not recreate broad source roots such as `Views`, `ViewModels`, `Models`,
`Repositories`, `Services`, or `Utils`. Layered architecture remains a runtime
dependency rule; it does not determine the primary source folder. When adding
a file, identify its owning business feature first, then use a cross-cutting
folder only when no feature owns it.

## Plans and prompts

- `.github/prompts/00_woa-architecture.prompt.md` defines project scope and
  the data model reference. It is loaded only when a feature prompt
  references it — treat it as context, not as the source of hard
  constraints.
- `/plans` (or `.github/plans/`) holds approved architecture decisions.
  Check for a relevant plan before introducing new patterns.

## Self-check before finalizing any Swift file

Before returning generated or edited Swift code under `src/`, scan every
`import` statement and every type/modifier used against the forbidden list
above. If any match is found, remove it and substitute the macOS-native
equivalent before responding.

## SwiftUI navigation guardrails

When using `NavigationStack`, `navigationDestination(for:)`, or a typed route
path:

- Define a concrete route enum with explicit cases, not an implicit or
  loosely-typed payload.
- Ensure the route enum conforms to `Hashable`.
- Ensure each associated value type also conforms to `Hashable` when used as
  a destination payload (for example `URL`, `String`, `Int`, or a hashable
  model value).
- Prefer a typed stack such as `@State private var path: [Route] = []` with
  `NavigationStack(path: $path)`.
- Do not use ambiguous `NavigationPath` patterns when a concrete enum route is
  required for state changes and destination resolution.
- Before finalizing navigation code, check for compiler errors like:
  - `Type 'Decodable' has no member ...`
  - `does not conform to protocol 'Hashable'`
  - `NavigationPath` dynamic member access errors
