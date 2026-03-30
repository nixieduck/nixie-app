import Foundation
import Observation

// MARK: - Chat Request / Response models

struct ChatCompletionRequest: Encodable {
    var model: String
    var messages: [APIMessage]
    var stream: Bool = true
    var temperature: Double = 0.7

    struct APIMessage: Encodable {
        var role: String
        var content: String
    }
}

struct ChatCompletionChunk: Decodable {
    var choices: [Choice]

    struct Choice: Decodable {
        var delta: Delta
        var finishReason: String?

        enum CodingKeys: String, CodingKey {
            case delta
            case finishReason = "finish_reason"
        }
    }

    struct Delta: Decodable {
        var content: String?
        var role: String?
    }
}

// MARK: - ZeroClaw Service

@Observable
final class ZeroClawService {
    static let shared = ZeroClawService()

    var connectionState: ConnectionState = .unknown
    var availableModels: [String] = []
    var currentModel: String = "nixie"

    private var baseURL: String {
        UserDefaults.standard.string(forKey: "zeroClawBaseURL") ?? "http://100.64.0.1:42617"
    }

    private var authHeader: String? {
        KeychainHelper.load(.bearerToken).map { "Bearer \($0)" }
    }

    private var session: URLSession = {
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30
        config.timeoutIntervalForResource = 120
        return URLSession(configuration: config)
    }()

    private init() {}

    // MARK: - Health Check

    func checkHealth() async {
        guard let url = URL(string: baseURL + "/health") else {
            await MainActor.run { connectionState = .disconnected }
            return
        }
        var request = URLRequest(url: url, timeoutInterval: 10)
        if let auth = authHeader { request.setValue(auth, forHTTPHeaderField: "Authorization") }

        let start = Date()
        do {
            let (_, response) = try await session.data(for: request)
            let ms = Date().timeIntervalSince(start) * 1000
            await MainActor.run {
                if (response as? HTTPURLResponse)?.statusCode == 200 {
                    connectionState = ms > 2000 ? .slow : .connected
                } else {
                    connectionState = .slow
                }
            }
        } catch {
            await MainActor.run { connectionState = .disconnected }
        }
    }

    // MARK: - Load Models

    func loadModels() async {
        guard let url = URL(string: baseURL + "/v1/models") else { return }
        var request = URLRequest(url: url)
        if let auth = authHeader { request.setValue(auth, forHTTPHeaderField: "Authorization") }

        do {
            let (data, _) = try await session.data(for: request)
            let response = try JSONDecoder().decode(ModelsResponse.self, from: data)
            await MainActor.run {
                availableModels = response.data.map(\.id)
            }
        } catch {}
    }

    // MARK: - Streaming Chat

    /// Streams an SSE response, yielding content chunks via AsyncThrowingStream.
    func streamChat(
        messages: [ChatMessage],
        model: String? = nil
    ) -> AsyncThrowingStream<String, Error> {
        AsyncThrowingStream { continuation in
            Task {
                do {
                    guard let url = URL(string: baseURL + "/v1/chat/completions") else {
                        continuation.finish(throwing: URLError(.badURL))
                        return
                    }

                    let apiMessages = messages.map {
                        ChatCompletionRequest.APIMessage(role: $0.role.rawValue, content: $0.content)
                    }
                    let body = ChatCompletionRequest(
                        model: model ?? currentModel,
                        messages: apiMessages,
                        stream: true
                    )

                    var request = URLRequest(url: url)
                    request.httpMethod = "POST"
                    request.setValue("application/json", forHTTPHeaderField: "Content-Type")
                    if let auth = authHeader {
                        request.setValue(auth, forHTTPHeaderField: "Authorization")
                    }
                    request.httpBody = try JSONEncoder().encode(body)

                    let (asyncBytes, response) = try await session.bytes(for: request)

                    guard let http = response as? HTTPURLResponse, http.statusCode == 200 else {
                        continuation.finish(throwing: URLError(.badServerResponse))
                        return
                    }

                    for try await line in asyncBytes.lines {
                        if Task.isCancelled { break }
                        guard line.hasPrefix("data: ") else { continue }
                        let jsonString = String(line.dropFirst(6))
                        if jsonString == "[DONE]" { break }

                        guard let data = jsonString.data(using: .utf8),
                              let chunk = try? JSONDecoder().decode(ChatCompletionChunk.self, from: data),
                              let content = chunk.choices.first?.delta.content
                        else { continue }

                        continuation.yield(content)
                    }
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }

    // MARK: - Non-streaming chat (for terminal commands)

    func chat(messages: [ChatMessage], model: String? = nil) async throws -> String {
        guard let url = URL(string: baseURL + "/v1/chat/completions") else {
            throw URLError(.badURL)
        }

        let apiMessages = messages.map {
            ChatCompletionRequest.APIMessage(role: $0.role.rawValue, content: $0.content)
        }
        var body = ChatCompletionRequest(model: model ?? currentModel, messages: apiMessages)
        body.stream = false

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        if let auth = authHeader { request.setValue(auth, forHTTPHeaderField: "Authorization") }
        request.httpBody = try JSONEncoder().encode(body)

        let (data, _) = try await session.data(for: request)

        // Non-streaming response: choices[0].message.content
        struct NonStreamResponse: Decodable {
            struct Choice: Decodable {
                struct Message: Decodable { var content: String }
                var message: Message
            }
            var choices: [Choice]
        }
        let decoded = try JSONDecoder().decode(NonStreamResponse.self, from: data)
        return decoded.choices.first?.message.content ?? ""
    }
}
