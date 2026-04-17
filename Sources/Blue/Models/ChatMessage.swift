import Foundation

enum MessageRole {
    case user
    case green
    case error
}

struct ChatMessage: Identifiable {
    let id = UUID()
    let text: String
    let role: MessageRole
    let timestamp: Date

    init(text: String, role: MessageRole) {
        self.text = text
        self.role = role
        self.timestamp = Date()
    }
}
