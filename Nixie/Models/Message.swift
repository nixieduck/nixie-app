import Foundation
import SwiftData

enum MessageRole: String, Codable {
    case user      = "user"
    case assistant = "assistant"
    case system    = "system"
}

@Model
final class Message {
    @Attribute(.unique) var id: UUID
    var roleRaw: String
    var content: String
    var timestamp: Date
    var isStreaming: Bool

    var conversation: Conversation?

    var role: MessageRole {
        get { MessageRole(rawValue: roleRaw) ?? .user }
        set { roleRaw = newValue.rawValue }
    }

    init(role: MessageRole, content: String, isStreaming: Bool = false) {
        self.id = UUID()
        self.roleRaw = role.rawValue
        self.content = content
        self.timestamp = Date()
        self.isStreaming = isStreaming
    }
}

// MARK: - Plain (non-persisted) message for in-memory streaming buffer

struct ChatMessage: Identifiable, Equatable {
    let id: UUID
    var role: MessageRole
    var content: String
    var isStreaming: Bool
    let timestamp: Date

    init(role: MessageRole, content: String = "", isStreaming: Bool = false) {
        self.id = UUID()
        self.role = role
        self.content = content
        self.isStreaming = isStreaming
        self.timestamp = Date()
    }
}
