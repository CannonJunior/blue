import SwiftUI

/// Persisted settings for the Blue app, backed by UserDefaults via @AppStorage.
/// Shared via AppSettings.shared so AppIntents (running outside SwiftUI) can access them.
final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    @AppStorage("serverURL") var serverURL: String = ""
    @AppStorage("authToken") var authToken: String = ""

    /// True once the user has entered both a server URL and a token.
    var isConfigured: Bool {
        !serverURL.isEmpty && !authToken.isEmpty
    }
}
