// swift-tools-version: 5.9
import PackageDescription

let package = Package(
    name: "WOATesting",
    platforms: [.macOS(.v14)],
    products: [],
    targets: [
        .target(
            name: "WOARegressionSubject",
            path: "src/WOA",
            exclude: [
                "AnamnesiRemota",
                "Application",
                "Authentication",
                "Consulto",
                "Database/Models/DatabaseMigration.swift",
                "Database/Models/TableInfo.swift",
                "Database/Repositories",
                "Database/Services",
                "Database/Utilities/AppPaths.swift",
                "Database/Utilities/DatabaseInstaller.swift",
                "Database/Utilities/DatabaseMigrator.swift",
                "Database/Utilities/DatabaseURLProvider.swift",
                "Database/ViewModels",
                "Database/Views",
                "DesignSystem",
                "Esame",
                "Pazienti/ViewModels",
                "Pazienti/Views",
                "Resources",
                "Settings/Services",
                "Settings/ViewModels",
                "Settings/Views",
                "Shared",
                "Trattamento",
                "Valutazione",
                "ViewModels"
            ],
            sources: [
                "Settings/Models/AppSettings.swift",
                "Database/Models/DatabaseConnection.swift",
                "Pazienti/Models/PatientCreateRequest.swift",
                "Pazienti/Models/PatientDetail.swift",
                "Pazienti/Models/LookupProvince.swift",
                "Pazienti/Models/PatientSearchResult.swift",
                "Pazienti/Repositories/PatientRepository.swift",
                "Infrastracture/AppLogger.swift",
                "Database/Utilities/DatabaseValidator.swift",
                "Database/Utilities/SQLiteConnection.swift"
            ],
            linkerSettings: [.linkedLibrary("sqlite3")]
        ),
        .testTarget(
            name: "WOATests",
            dependencies: ["WOARegressionSubject"],
            path: "tests"
        )
    ]
)
