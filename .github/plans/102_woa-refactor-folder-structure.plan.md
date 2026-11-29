# Plan: Feature-first folder structure

## Scope

Refactor the organization of `src/WOA` by business functionality while preserving
Swift file names and architectural suffixes. This plan does not move or edit
Swift source files. The approved manual refactor will update Xcode project
groups and file references after source moves.

## Target tree

```text
src/WOA/
├── Application/
│   ├── WOA.swift
│   ├── MainView.swift
│   ├── MainNavigationView.swift
│   ├── LaunchScreenView.swift
│   └── DataChangeCoordinator.swift
├── Pazienti/
│   ├── Models/
│   │   ├── LookupProvince.swift
│   │   ├── PatientCreateRequest.swift
│   │   ├── PatientDetail.swift
│   │   └── PatientSearchResult.swift
│   ├── Views/
│   │   ├── PazienteAddView.swift
│   │   ├── PazienteDetailView.swift
│   │   ├── PazienteEditView.swift
│   │   ├── PazienteSearchView.swift
│   │   └── LastModifiedPatientsView.swift
│   ├── ViewModels/
│   │   ├── PazienteAddViewModel.swift
│   │   ├── PazienteDetailViewModel.swift
│   │   ├── PazienteEditViewModel.swift
│   │   └── PazienteSearchViewModel.swift
│   └── Repositories/
│       └── PatientRepository.swift
├── Consulto/
│   ├── Views/
│   │   ├── ConsultoAddView.swift
│   │   ├── ConsultoDetailView.swift
│   │   └── ConsultoEditView.swift
│   └── ViewModels/
│       ├── ConsultoAddViewModel.swift
│       ├── ConsultoDetailViewModel.swift
│       └── ConsultoEditViewModel.swift
├── AnamnesiRemota/
│   ├── Views/
│   │   ├── AnamnesiRemotaAddView.swift
│   │   └── AnamnesiRemotaDetailEditView.swift
│   └── ViewModels/
│       ├── AnamnesiRemotaAddViewModel.swift
│       └── AnamnesiRemotaDetailViewModel.swift
├── Trattamento/
│   ├── Views/
│   │   ├── TrattamentoAddView.swift
│   │   └── TrattamentoDetailEditView.swift
│   └── ViewModels/
│       ├── TrattamentoAddViewModel.swift
│       └── TrattamentoDetailEditViewModel.swift
├── Valutazione/
│   ├── Views/
│   │   ├── ValutazioneAddView.swift
│   │   └── ValutazioneDetailEditView.swift
│   └── ViewModels/
│       ├── ValutazioneAddViewModel.swift
│       └── ValutazioneDetailEditViewModel.swift
├── Esame/
│   ├── Views/
│   │   ├── EsameAddView.swift
│   │   └── EsameDetailEditView.swift
│   └── ViewModels/
│       ├── EsameAddViewModel.swift
│       ├── EsameDetailEditViewModel.swift
│       └── EsameDetailEditViewModel 2.swift
├── Settings/
│   ├── Models/AppSettings.swift
│   ├── Views/
│   │   ├── SettingsView.swift
│   │   └── SettingsWidgetView.swift
│   ├── ViewModels/SettingsViewModel.swift
│   └── Services/
│       ├── AppSettingsStore.swift
│       └── ConfigurationService.swift
├── Database/
│   ├── Models/
│   │   ├── DatabaseConnection.swift
│   │   ├── DatabaseMigration.swift
│   │   └── TableInfo.swift
│   ├── Views/
│   │   ├── DatabaseSelectorView.swift
│   │   ├── DatabaseManagementView.swift
│   │   ├── MigrationHistoryView.swift
│   │   └── TableStatusView.swift
│   ├── ViewModels/
│   │   ├── DatabaseManagementViewModel.swift
│   │   └── MigrationHistoryViewModel.swift
│   ├── Repositories/
│   │   ├── DatabaseMigrationRepository.swift
│   │   └── TableRepository.swift
│   ├── Services/DatabaseMigrationService.swift
│   └── Utilities/
│       ├── AppPaths.swift
│       ├── DatabaseInstaller.swift
│       ├── DatabaseMigrator.swift
│       ├── DatabaseURLProvider.swift
│       ├── DatabaseValidator.swift
│       └── SQLiteConnection.swift
├── Shared/
│   ├── Views/
│   │   ├── EntityAddTemplate.swift
│   │   ├── EntityDetailEditTemplate.swift
│   │   ├── EntityEditTemplate.swift
│   │   ├── EntityLabelForEdit.swift
│   │   ├── FormActionBar.swift
│   │   ├── FormField.swift
│   │   ├── OptionalDatePicker.swift
│   │   ├── ResponsiveHeader.swift
│   │   ├── SaveResultModal.swift
│   │   ├── SaveResultState.swift
│   │   └── SummaryRow.swift
│   ├── ViewModels/_protocols/
│   │   ├── EntityAddViewModel.swift
│   │   ├── EntityDetailEditViewModel.swift
│   │   └── EntityEditViewModel.swift
│   └── Utilities/
│       ├── FormValidators.swift
│       ├── NullUtils.swift
│       └── StringExtensions.swift
├── Authentication/
│   ├── AuthGate.swift
│   ├── DefaultBrowserUserAgent.swift
│   ├── GmailService.swift
│   ├── GoogleAuthService.swift
│   ├── KeychainStore.swift
│   └── NetworkMonitor.swift
├── DesignSystem/
│   ├── AppDesignSystem.swift
│   └── FormFieldStyle.swift
├── Infrastructure/AppLogger.swift
└── Resources/
    ├── Info.plist
    └── WOA.entitlements
```

## Placement rules

- Primary business entity folders own entity-specific views, view models,
  models, repositories, and services.
- `Database` owns database workflow, migrations, SQLite utilities, and database
  repositories.
- `Application` owns startup, shell navigation, and app-wide coordination.
- `Shared` owns components with no single feature owner.
- `Authentication`, `DesignSystem`, `Infrastructure`, and `Resources` are
  cross-cutting technical folders.
- Existing file names and architectural suffixes remain unchanged.
- Broad architecture-only root folders must not be recreated.

## Planned manual refactor phases

1. Create the target feature and technical folders.
2. Move each source file without changing source behavior.
3. Update Xcode PBX groups and file references for every moved file.
4. Reconcile `EsameDetailEditViewModel 2.swift` before its final placement.
5. Decide whether multi-entity methods in `PatientRepository.swift` remain
   centralized or move to separate repositories in a later persistence plan.
6. Verify project membership with `xcodebuild -list`, then run the smallest
   relevant macOS build/test command.

## Repository and documentation updates

- `AGENTS.md`, `.github/copilot-instructions.md`, and scoped instruction files
  now describe feature-first source organization.
- `docs/architecture.md` documents the target feature-first structure.
- Database, migration, theme, authentication, Sparkle, project-settings, and
  Copilot guidance now point to feature or technical folders where relevant.
- Swift source files and `src/WOA.xcodeproj/project.pbxproj` remain unchanged
  in this planning task.

## Acceptance criteria

- Every Swift/resource file has an owning feature or technical folder.
- No architecture-only root folder remains under `src/WOA`.
- Existing runtime layering remains intact.
- Xcode project groups mirror the target folders.
- Instructions and documentation contain no obsolete primary folder strategy.
- The macOS-only and App Sandbox constraints remain unchanged.
