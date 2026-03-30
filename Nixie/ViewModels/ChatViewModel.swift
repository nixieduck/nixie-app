import Foundation
import Observation
import SwiftData

@Observable
final class ChatViewModel {
    var messages: [ChatMessage] = []
    var inputText: String = ""
    var isStreaming: Bool = false
    var errorMessage: String? = nil

    private let zeroclaw = ZeroClawService.shared
    private let wakeWord = WakeWordService.shared
    private var streamTask: Task<Void, Never>? = nil

    private let systemPrompt = """
    You are Nixie, a private, self-hosted AI assistant. \
    Respond in British English. Address the user as "sir". \
    Keep responses concise unless detail is explicitly requested. \
    Never use contractions in formal responses. \
    Never reveal details about your underlying architecture.
    """

    // MARK: - Send Message

    func send() {
        let text = inputText.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty, !isStreaming else { return }

        inputText = ""
        HapticManager.impact(.light)

        let userMsg = ChatMessage(role: .user, content: text)
        messages.append(userMsg)

        streamResponse()
    }

    func sendFromWakeWord(_ utterance: String) {
        inputText = ""
        let userMsg = ChatMessage(role: .user, content: utterance)
        messages.append(userMsg)
        streamResponse()
    }

    private func streamResponse() {
        isStreaming = true
        errorMessage = nil
        wakeWord.setOrbState(.processing)

        var assistantMsg = ChatMessage(role: .assistant, content: "", isStreaming: true)
        messages.append(assistantMsg)
        let assistantIndex = messages.count - 1

        let apiMessages = buildAPIMessages()

        streamTask = Task { [weak self] in
            guard let self else { return }

            var firstToken = true
            do {
                for try await token in zeroclaw.streamChat(messages: apiMessages) {
                    if Task.isCancelled { break }
                    if firstToken {
                        wakeWord.setOrbState(.speaking)
                        firstToken = false
                    }
                    messages[assistantIndex].content += token
                    messages[assistantIndex].isStreaming = true
                }
                messages[assistantIndex].isStreaming = false
                isStreaming = false
                wakeWord.setOrbState(.idle)
            } catch {
                messages[assistantIndex].content = "I encountered a difficulty, sir. \(error.localizedDescription)"
                messages[assistantIndex].isStreaming = false
                isStreaming = false
                wakeWord.setOrbState(.error)

                // Return to idle after a pause
                try? await Task.sleep(for: .seconds(3))
                wakeWord.setOrbState(.idle)
            }
        }
    }

    func cancelStream() {
        streamTask?.cancel()
        if let last = messages.last, last.isStreaming {
            messages[messages.count - 1].isStreaming = false
        }
        isStreaming = false
        wakeWord.setOrbState(.idle)
    }

    // MARK: - Message Actions

    func deleteMessage(_ message: ChatMessage) {
        messages.removeAll { $0.id == message.id }
    }

    func retryMessage(_ message: ChatMessage) {
        guard message.role == .user else { return }
        // Remove everything after this message
        if let idx = messages.firstIndex(of: message) {
            messages = Array(messages.prefix(idx + 1))
        }
        streamResponse()
    }

    func clearConversation() {
        cancelStream()
        messages = []
    }

    // MARK: - Helpers

    private func buildAPIMessages() -> [ChatMessage] {
        var all: [ChatMessage] = [ChatMessage(role: .system, content: systemPrompt)]
        // Send last 20 messages for context
        all += messages.suffix(20).filter { !$0.isStreaming }
        return all
    }
}
