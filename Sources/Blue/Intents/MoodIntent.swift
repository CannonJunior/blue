import AppIntents

struct MoodIntent: AppIntent {
    static var title: LocalizedStringResource = "Log Mood"
    static var description = IntentDescription(
        "Log your current mood to Green's personal log.",
        categoryName: "Green"
    )

    static var openAppWhenRun: Bool = false

    @Parameter(title: "Mood", description: "Rate your mood 1–5, or use an emoji like 😊 or 😔")
    var mood: String

    @Parameter(title: "Note", description: "Optional note about how you're feeling")
    var note: String?

    func perform() async throws -> some IntentResult & ProvidesDialog {
        let settings = AppSettings.shared
        guard settings.isConfigured else {
            return .result(dialog: "Blue isn't configured. Open the app to set up your server.")
        }

        let command: String
        if let note, !note.isEmpty {
            command = "/mood \(mood) \(note)"
        } else {
            command = "/mood \(mood)"
        }

        let client = GreenClient(settings: settings)
        let messages = try await client.send(command: command)
        return .result(dialog: IntentDialog(stringLiteral: messages.first ?? "Mood logged."))
    }
}
