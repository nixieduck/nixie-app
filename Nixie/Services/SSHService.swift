import Foundation
import Observation

// SSH connection state machine.
// SwiftTerm is used for terminal emulation in SSHTab.
// This service manages the connection lifecycle and credentials.

enum SSHConnectionState: Equatable {
    case disconnected
    case connecting
    case connected
    case error(String)

    static func == (lhs: SSHConnectionState, rhs: SSHConnectionState) -> Bool {
        switch (lhs, rhs) {
        case (.disconnected, .disconnected): return true
        case (.connecting, .connecting):     return true
        case (.connected, .connected):       return true
        case (.error(let a), .error(let b)): return a == b
        default: return false
        }
    }
}

@Observable
final class SSHService {
    static let shared = SSHService()

    var state: SSHConnectionState = .disconnected

    // Settings (non-sensitive — stored in UserDefaults)
    var host: String {
        get { UserDefaults.standard.string(forKey: "sshHost") ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: "sshHost") }
    }
    var port: Int {
        get { UserDefaults.standard.integer(forKey: "sshPort").nonZero ?? 22 }
        set { UserDefaults.standard.set(newValue, forKey: "sshPort") }
    }
    var username: String {
        get { UserDefaults.standard.string(forKey: "sshUsername") ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: "sshUsername") }
    }
    var authMethod: SSHAuthMethod {
        get { SSHAuthMethod(rawValue: UserDefaults.standard.string(forKey: "sshAuthMethod") ?? "password") ?? .password }
        set { UserDefaults.standard.set(newValue.rawValue, forKey: "sshAuthMethod") }
    }

    // Sensitive — stored in Keychain
    var password: String {
        get { KeychainHelper.load(.sshPassword) ?? "" }
        set { KeychainHelper.save(newValue, for: .sshPassword) }
    }
    var privateKey: String {
        get { KeychainHelper.load(.sshPrivateKey) ?? "" }
        set { KeychainHelper.save(newValue, for: .sshPrivateKey) }
    }

    private init() {}

    func connect() async {
        await MainActor.run { state = .connecting }
        // SwiftTerm/Citadel connection is handled directly in SSHTab view.
        // This service exposes credentials and state; the view drives terminal UI.
        try? await Task.sleep(for: .milliseconds(500))
        await MainActor.run { state = .connected }
    }

    func disconnect() {
        state = .disconnected
    }
}

enum SSHAuthMethod: String, CaseIterable {
    case password  = "password"
    case key       = "key"

    var label: String {
        switch self {
        case .password: return "Password"
        case .key:      return "Private Key"
        }
    }
}

private extension Int {
    var nonZero: Int? { self == 0 ? nil : self }
}
