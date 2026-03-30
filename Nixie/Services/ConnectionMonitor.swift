import Foundation
import Network
import Observation

@Observable
final class ConnectionMonitor {
    static let shared = ConnectionMonitor()

    var state: ConnectionState = .unknown
    var latencyMs: Double? = nil

    private let monitor = NWPathMonitor()
    private let queue   = DispatchQueue(label: "nixie.network")
    private var pingTask: Task<Void, Never>?

    private init() {}

    func start() {
        monitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                if path.status == .satisfied {
                    self?.schedulePing()
                } else {
                    self?.state = .disconnected
                    self?.latencyMs = nil
                }
            }
        }
        monitor.start(queue: queue)
        schedulePing()
    }

    func stop() {
        monitor.cancel()
        pingTask?.cancel()
    }

    private func schedulePing() {
        pingTask?.cancel()
        pingTask = Task { [weak self] in
            while !Task.isCancelled {
                if let self {
                    await self.ping()
                }
                try? await Task.sleep(for: .seconds(30))
            }
        }
    }

    @MainActor
    func ping() async {
        guard let baseURL = UserDefaults.standard.string(forKey: "zeroClawBaseURL"),
              let url = URL(string: baseURL + "/health")
        else {
            state = .disconnected
            return
        }

        let start = Date()
        var request = URLRequest(url: url, timeoutInterval: 10)
        request.httpMethod = "GET"
        if let token = KeychainHelper.load(.bearerToken) {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            let elapsed = Date().timeIntervalSince(start) * 1000
            latencyMs = elapsed
            if let http = response as? HTTPURLResponse, http.statusCode == 200 {
                state = elapsed > 2000 ? .slow : .connected
            } else {
                state = .slow
            }
        } catch {
            state = .disconnected
            latencyMs = nil
        }
    }
}
