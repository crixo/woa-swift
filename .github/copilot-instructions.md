# macOS Application Architecture

> Platform constraint (macOS-only, forbidden iOS APIs) and its enforcement
> now live in `AGENTS.md` at the repo root — always loaded, no need to
> restate here. This file remains the canonical source for the rules below.

## Technology Stack

- Swift
- SwiftUI
- SQLite
- App Sandbox Enabled

## Architecture

```text
View
ViewModel
Service
Repository
Storage
```

Rules:

- Views contain presentation logic only
- ViewModels manage UI state
- Services contain business logic
- Repositories contain persistence logic
- Storage services manage files and directories

## Feature-first source organization

Organize `src/WOA` primarily by business feature or entity. A feature folder
contains the feature's related views, view models, models, repositories,
services, and feature-specific utilities. Preserve the existing architectural
suffixes and file naming conventions.

Examples:

```text
Pazienti/
Consulto/
AnamnesiRemota/
Trattamento/
Valutazione/
Esame/
Impostazioni/
Database/
Shared/
Application/
Authentication/
DesignSystem/
Infrastructure/
Resources/
```

Use a cross-cutting folder only when no single feature owns the code. Do not
restore broad root folders such as `Views`, `ViewModels`, `Models`,
`Repositories`, `Services`, or `Utils` as the primary source organization.
The View → ViewModel → Service → Repository → Storage dependency rule still
applies within the feature-first structure.

## Navigation

The application is a **single main-window experience**. Feature views are
never presented as separate windows, sheets, or popups — they load inline
inside the main view that opens at launch unless explicitly requested by the user or by a given prompt. Follow the same criteria for the rules below.

Rules:

- Do not open a feature view via `.sheet(isPresented:)`, `.popover(isPresented:)`,
  a new `WindowGroup`, `openWindow`, or a per-feature `NSWindowController`.
- Feature views render inside the main view's content/detail area — prefer a
  single `NavigationSplitView` or `NavigationStack` whose detail pane swaps
  as the user navigates, rather than spawning independent view hierarchies.
- Reserve `.sheet` / `.popover` only for short-lived, transient interactions
  that are not full features: confirmations, alerts, quick single-field
  edits, or system pickers (`NSOpenPanel`, `NSSavePanel`). Never use them to
  host a feature's primary view.
- The main view must always expose, regardless of which feature view is
  currently loaded:
  - A **Home** link/button, always reachable, that returns to the main
    landing view.
  - A **Back / previous view** link that returns to whatever view the user
    navigated from.
  - Links to other **key or related views** relevant to the current
    context (e.g. a patient's detail view links to their treatment plans,
    appointments, or other associated entities).
- Keep this navigation chrome (Home, Back, related-view links) in a
  persistent location — sidebar or toolbar — owned by the main view, not
  re-implemented per feature view.

### SwiftUI Navigation Safety

- Define a concrete, typed route enum for any `NavigationStack` feature flow.
- Ensure the route enum and any associated value payloads conform to `Hashable`.
- Prefer `@State private var path: [Route] = []` with `NavigationStack(path: $path)`
  over ambiguous `NavigationPath` patterns when a feature needs routed detail views.
- Re-check route payload types before finalizing navigation code; avoid compile-time
  errors such as `Type 'Decodable' has no member ...` or `does not conform to protocol 'Hashable'`.

## Planning Driven Development

The repository contains a `/plans` folder.

Plan files represent approved requirements, architecture decisions, and implementation roadmaps.

Before generating, modifying, or refactoring code:

- Review relevant plan files.
- Follow existing plans before introducing new patterns.
- Reuse architecture, services, repositories, and storage strategies already documented in plans.
- Preserve documented design decisions unless explicitly instructed otherwise.

When implementation changes a documented behavior:

- Update the corresponding plan.
- Keep plans and implementation aligned.

When no relevant plan exists:

- Prefer creating or extending a plan before introducing significant new architecture.

Plans should capture:

- Scope
- Requirements
- Architecture decisions
- Storage decisions
- Database decisions
- Implementation phases
- Acceptance criteria

Treat plans as the primary source of project-specific architectural guidance.

## Sandbox First

Assume App Sandbox is enabled.

Never use:

```text
~/Documents
~/Downloads
~/Desktop
/Users/<user>
```

Never hardcode filesystem paths.

## Application Data

Application-owned data must be stored in:

```swift
FileManager.default.urls(
    for: .applicationSupportDirectory,
    in: .userDomainMask
)
```

Preferred layout:

```text
Application Support/
└── AppName/
    ├── database/
    ├── configuration/
    ├── logs/
    └── cache/
```

## UserDefaults

Use UserDefaults only for:

- Theme
- Language
- Window size
- Window position
- Selected tab
- Small preferences

Never use UserDefaults for:

- Database
- Logs
- Files
- Cache
- Documents

## SQLite

Store SQLite in:

```text
Application Support/AppName/database/application.db
```

Do not require routine user selection of the application database.
Project-specific onboarding or import workflows may require an initial user-selected database that is subsequently copied into Application Support.

Never store SQLite in Documents or Downloads.

## Security Scoped Bookmarks

Use Security Scoped Bookmarks only for:

- User-selected files
- User-selected folders
- Imports
- Exports
- Git repositories

Never use bookmarks for internal application data.

## Error Handling

Do not generate:

```swift
try!
fatalError()
```

Prefer:

```swift
do {

} catch {

}
```

## Logging

Use:

```swift
import OSLog
```

Avoid:

```swift
print()
```

## Concurrency

Prefer:

```swift
async
await
Task
```

Avoid blocking the main thread.

## Path Handling

Use URL based APIs.

Preferred:

```swift
url.appendingPathComponent(...)
```

Never build paths using string concatenation.

## Github Copilot Instructions

### Generated code validation.
On Windows, skip both build and test commands and report that the macOS/Xcode
validation environment is unavailable.

After changing application code, run `bash scripts/build.sh` from the repository
root. Treat a nonzero exit code as a build failure; do not report success unless
the script exits with code 0. For changes to tests or SwiftPM test configuration,
also run `bash scripts/test.sh`. If the required tools or local Xcode
configuration are unavailable, report that validation could not be completed.
Documentation-only changes do not require a build.

### Plan Files
- Plan files must be stored in the `.github/plans/` folder at the root of the repository
- The plan should be named as following: `<prompt_file_name>.plan.md` where `<prompt_file_name>` is the name of the prompt file that generated the code
- Example: if the prompt file is named `01_woa-db-selector.prompt.md`, the plan file should be named `01_woa-db-selector.plan.md`

### Xcode Project Management
**Critical:** After creating or modifying any Swift source files, **always update the Xcode project file** (`src/WOA.xcodeproj/project.pbxproj`) to include all changes. Failure to do so creates "ghost files" that compile in the IDE but are missing from the project configuration.

For each new file created:
1. **Add PBXFileReference entry** in the `/* Begin PBXFileReference section */` with:
   - Unique identifier (8 hex chars + 16 hex chars)
   - `lastKnownFileType = sourcecode.swift`
   - Correct file path relative to the group
2. **Add PBXBuildFile entry** in the `/* Begin PBXBuildFile section */` with:
   - Unique identifier
   - Reference to the PBXFileReference
3. **Add to group children** in the appropriate feature or technical PBXGroup
   (for example `Pazienti`, `Consulto`, `Database`, or `Shared`)
4. **Add to Sources build phase** in the `/* Begin PBXSourcesBuildPhase section */`

**Never skip this step.** Missing entries cause:
- Files not being compiled in Xcode builds
- Inconsistent state between filesystem and project configuration
- Build failures in CI/CD pipelines
- Xcode not recognizing file changes

**Verification:** After updating project.pbxproj, run `xcodebuild -list` or open in Xcode to confirm all files are recognized. Do this check only if you are on macOS or a CI/CD environment that supports Xcode. On Windows, use `git diff --check` and inspect the project file manually.

## Generated quality reports

`quality-reports/` contains generated analysis artifacts, not authoritative repository content.

Unless the current task explicitly asks to read, summarize, compare, or process a quality report:

- do not inspect or search `quality-reports/`;
- do not use files under `quality-reports/` as context for code analysis or implementation;
- do not use previous review findings as evidence for new findings;
- do not infer defects, expected behavior, architecture decisions, or coding conventions from these reports;
- establish conclusions independently from source code, tests, configuration, authoritative documentation, repository instructions, and validation performed during the current task.