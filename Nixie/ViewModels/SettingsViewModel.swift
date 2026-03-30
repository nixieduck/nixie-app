import Foundation
import Observation

@Observable
final class SettingsViewModel {
    // Connection
    var zeroClawBaseURL: String {
        get { UserDefaults.standard.string(forKey: "zeroClawBaseURL") ?? "http://100.64.0.1:42617" }
        set { UserDefaults.standard.set(newValue, forKey: "zeroClawBaseURL") }
    }
    var bearerToken: String = ""    // loaded from Keychain
    var sshHost: String {
        get { UserDefaults.standard.string(forKey: "sshHost") ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: "sshHost") }
    }
    var sshPort: String {
        get { String(UserDefaults.standard.integer(forKey: "sshPort").nonZero ?? 22) }
        set { UserDefaults.standard.set(Int(newValue) ?? 22, forKey: "sshPort") }
    }
    var sshUsername: String {
        get { UserDefaults.standard.string(forKey: "sshUsername") ?? "" }
        set { UserDefaults.standard.set(newValue, forKey: "sshUsername") }
    }
    var sshPassword: String = ""    // loaded from Keychain
    var sshAuthMethod: SSHAuthMethod = .password

    // Voice
    var wakeWordEnabled: Bool {
        get { UserDefaults.standard.object(forKey: "wakeWordEnabled") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "wakeWordEnabled") }
    }
    var ttsEnabled: Bool {
        get { UserDefaults.standard.object(forKey: "ttsEnabled") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "ttsEnabled") }
    }

    // Appearance
    var miniOrbHidden: Bool {
        get { UserDefaults.standard.bool(forKey: "miniOrbHidden") }
        set { UserDefaults.standard.set(newValue, forKey: "miniOrbHidden") }
    }

    // Connection test state
    var connectionTestState: TestState = .idle

    enum TestState: Equatable {
        case idle
        case testing
        case success(String)
        case failure(String)
    }

    private let zeroclaw = ZeroClawService.shared

    func loadSecrets() {
        bearerToken = KeychainHelper.load(.bearerToken) ?? ""
        sshPassword = KeychainHelper.load(.sshPassword) ?? ""
    }

    func saveSecrets() {
        if !bearerToken.isEmpty {
            KeychainHelper.save(bearerToken, for: .bearerToken)
        } else {
            KeychainHelper.delete(.bearerToken)
        }
        if !sshPassword.isEmpty {
            KeychainHelper.save(sshPassword, for: .sshPassword)
        }
    }

    func testConnection() async {
        await MainActor.run { connectionTestState = .testing }
        await zeroclaw.checkHealth()
        await MainActor.run {
            switch zeroclaw.connectionState {
            case .connected:
                connectionTestState = .success("Connected successfully, sir.")
            case .slow:
                connectionTestState = .success("Connected — response is a bit slow, sir.")
            case .disconnected, .unknown:
                connectionTestState = .failure("Could not reach the server, sir. Please verify the URL and token.")
            }
        }
    }
}

private extension Int {
    var nonZero: Int? { self == 0 ? nil : self }
}
