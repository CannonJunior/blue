import AppIntents
import SwiftUI

struct MorningBriefingIntent: AppIntent {
    static var title: LocalizedStringResource = "Morning Briefing"
    static var description = IntentDescription(
        "Get your personalized morning briefing from Green, incorporating your sleep, HRV, and local context.",
        categoryName: "Green"
    )

    // Run without opening the app — response is spoken by Siri or shown as a snippet.
    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let settings = AppSettings.shared
        guard settings.isConfigured else {
            return .result(dialog: "Blue isn't configured yet. Open the app and add your server settings.")
        }

        // Read HealthKit data in parallel with the intent running
        let healthData = await HealthKitManager.shared.readMorningData()

        let client = GreenClient(settings: settings)
        let messages = try await client.send(
            command: "/morning",
            data: healthData.isEmpty ? nil : healthData.mapValues { $0 as Any }
        )

        let text = messages.joined(separator: "\n\n")
        return .result(dialog: IntentDialog(stringLiteral: text))
    }
}
