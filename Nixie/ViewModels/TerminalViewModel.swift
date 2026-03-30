import Foundation
import Observation

struct TerminalEntry: Identifiable {
    let id = UUID()
    let command: String
    let output: String
    let timestamp: Date
    var isLoading: Bool
}

@Observable
final class TerminalViewModel {
    var entries: [TerminalEntry] = []
    var currentInput: String = ""
    var isProcessing: Bool = false
    var historyIndex: Int = -1

    private let zeroclaw = ZeroClawService.shared

    private static let historyKey = "nixie.terminal.history"
    private static let maxHistory = 500

    var commandHistory: [String] {
        get { UserDefaults.standard.stringArray(forKey: Self.historyKey) ?? [] }
        set {
            let capped = Array(newValue.suffix(Self.maxHistory))
            UserDefaults.standard.set(capped, forKey: Self.historyKey)
        }
    }

    // MARK: - Execute

    func execute() {
        let cmd = currentInput.trimmingCharacters(in: .whitespaces)
        guard !cmd.isEmpty, !isProcessing else { return }

        currentInput = ""
        historyIndex = -1
        HapticManager.impact(.light)

        // Save to history
        var history = commandHistory
        if history.last != cmd { history.append(cmd) }
        commandHistory = history

        let entry = TerminalEntry(command: cmd, output: "", timestamp: Date(), isLoading: true)
        entries.append(entry)
        let idx = entries.count - 1
        isProcessing = true

        Task {
            let messages = [
                ChatMessage(role: .system, content: "You are in terminal mode. Respond concisely with plain text output, no markdown formatting. Act on the command directly."),
                ChatMessage(role: .user, content: cmd)
            ]
            do {
                let output = try await zeroclaw.chat(messages: messages)
                await MainActor.run {
                    entries[idx] = TerminalEntry(command: cmd, output: output, timestamp: entries[idx].timestamp, isLoading: false)
                    isProcessing = false
                }
            } catch {
                await MainActor.run {
                    entries[idx] = TerminalEntry(command: cmd, output: "Error: \(error.localizedDescription)", timestamp: entries[idx].timestamp, isLoading: false)
                    isProcessing = false
                }
            }
        }
    }

    // MARK: - History Navigation

    func historyUp() {
        let history = commandHistory
        guard !history.isEmpty else { return }
        if historyIndex == -1 { historyIndex = history.count - 1 }
        else if historyIndex > 0 { historyIndex -= 1 }
        currentInput = history[historyIndex]
    }

    func historyDown() {
        let history = commandHistory
        if historyIndex == -1 { return }
        if historyIndex < history.count - 1 {
            historyIndex += 1
            currentInput = history[historyIndex]
        } else {
            historyIndex = -1
            currentInput = ""
        }
    }

    func clear() {
        entries = []
    }
}
