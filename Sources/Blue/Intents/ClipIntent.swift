import AppIntents
import UIKit

struct ClipIntent: AppIntent {
    static var title: LocalizedStringResource = "Send Clipboard to Green"
    static var description = IntentDescription(
        "Send your clipboard content to Green for AI processing. URLs are summarized, addresses show nearby events, code is explained.",
        categoryName: "Green"
    )

    static var openAppWhenRun: Bool = false

    func perform() async throws -> some IntentResult & ProvidesDialog {
        guard let content = await UIPasteboard.general.string, !content.isEmpty else {
            return .result(dialog: "Your clipboard is empty.")
        }

        let settings = AppSettings.shared
        guard settings.isConfigured else {
            return .result(dialog: "Blue isn't configured. Open the app to set up your server.")
        }

        let client = GreenClient(settings: settings)
        let messages = try await client.send(
            command: "/clip",
            data: ["content": content]
        )

        let text = messages.joined(separator: "\n\n")
        return .result(dialog: IntentDialog(stringLiteral: text.isEmpty ? "Done." : text))
    }
}
