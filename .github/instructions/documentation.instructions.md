---
description: Documentation standards
applyTo: "**/*.md"
---

# Documentation Rules

## Storage Documentation

Always explain:

- UserDefaults = preferences
- Application Support = application data
- SQLite in Application Support
- Bookmarks for external user-selected resources

## Sandbox Documentation

Do not recommend:

```text
/Users/<user>
~/Documents
~/Downloads
```

for application-owned data.

Preferred explanation:

- Application Support for internal data
- NSOpenPanel for external files
- NSSavePanel for exports
- Security Scoped Bookmarks for persistent external access

## Code Samples

Prefer:

```swift
URL
```

over string paths.

Avoid:

```swift
try!
```

Avoid:

```swift
fatalError()
```

## Source Structure Documentation

Document source organization as feature-first:

- Business folders own each feature's views, view models, models, repositories,
  and feature-specific services/utilities.
- Use `Application`, `Shared`, `DesignSystem`, `Authentication`, `Database`,
  `Infrastructure`, and `Resources` for cross-cutting concerns.
- Preserve links to the actual feature or technical folder after source moves.
- Do not describe `Views`, `ViewModels`, `Models`, `Repositories`, `Services`,
  or `Utils` as the primary top-level source organization.