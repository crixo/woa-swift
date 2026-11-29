import Foundation

/// Persisted application configuration.
struct AppSettings: Codable, Equatable {

    enum AppConstants {
        static let lastModifiedPatientsLimit = 5
    }

    enum LogLevel: String, Codable, CaseIterable {
        case info
        case warning
        case error
    }

    enum Theme: String, Codable, CaseIterable {
        case system
        case light
        case dark
    }

    var databaseConnection: DatabaseConnection
    var logLevel: LogLevel
    var theme: Theme
    /// When `true`, the app requires a Google sign-in (checked via the default browser at every launch).
    /// Optional on purpose: settings files saved before this property existed have no such key,
    /// and a missing key decodes as `nil` (treated as `false`) instead of failing the whole decode.
    var googleAuthEnabled: Bool? = nil
    /// Number of recently modified patients shown in patient search.
    /// Optional for backward compatibility with settings JSON saved before this setting existed.
    var lastModifiedPatientsLimit: Int? = nil

    var effectiveLastModifiedPatientsLimit: Int {
        guard let lastModifiedPatientsLimit, lastModifiedPatientsLimit > 0 else {
            return AppConstants.lastModifiedPatientsLimit
        }
        return lastModifiedPatientsLimit
    }

    static let `default` = AppSettings(
        databaseConnection: .notConfigured,
        logLevel: .info,
        theme: .system
    )
}