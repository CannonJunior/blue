import AppIntents

/// Registers Blue's AppIntents with the system so they appear in Siri and the Shortcuts app
/// automatically — no manual shortcut configuration required.
struct BlueShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: MorningBriefingIntent(),
            phrases: [
                "Morning briefing with \(.applicationName)",
                "Start my day with \(.applicationName)",
                "What's my briefing in \(.applicationName)",
            ],
            shortTitle: "Morning Briefing",
            systemImageName: "sun.and.horizon"
        )
        AppShortcut(
            intent: MoodIntent(),
            phrases: [
                "Log my mood in \(.applicationName)",
                "How I'm feeling in \(.applicationName)",
            ],
            shortTitle: "Log Mood",
            systemImageName: "face.smiling"
        )
        AppShortcut(
            intent: ClipIntent(),
            phrases: [
                "Send clipboard to \(.applicationName)",
                "Process my clipboard with \(.applicationName)",
            ],
            shortTitle: "Send Clipboard",
            systemImageName: "clipboard"
        )
    }
}
