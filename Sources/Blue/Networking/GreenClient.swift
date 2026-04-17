import Foundation

// MARK: - Types

struct GreenResponse: Decodable {
    let messages: [String]
}

enum GreenError: LocalizedError {
    case notConfigured
    case invalidURL
    case invalidResponse
    case unauthorized
    case serverError(Int, String)

    var errorDescription: String? {
        switch self {
        case .notConfigured:
            return "Blue isn't configured. Open Settings and enter your server URL and token."
        case .invalidURL:
            return "Invalid server URL. Check Settings."
        case .invalidResponse:
            return "Unexpected response from Green."
        case .unauthorized:
            return "Auth failed. Check your token in Settings."
        case .serverError(let code, let body):
            return "Server error \(code): \(body)"
        }
    }
}

// MARK: - Client

/// Sends commands to the Green server over HTTP and returns the response messages.
/// Thread-safe; can be called from any context including AppIntents.
final class GreenClient {
    private let settings: AppSettings
    private let session: URLSession

    init(settings: AppSettings = .shared) {
        self.settings = settings
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 60
        config.timeoutIntervalForResource = 120
        self.session = URLSession(configuration: config)
    }

    /// Sends a command (e.g. "/morning") with optional structured data and returns all
    /// response messages from Green.
    func send(command: String, data: [String: Any]? = nil) async throws -> [String] {
        guard settings.isConfigured else { throw GreenError.notConfigured }

        let baseURL = settings.serverURL.hasSuffix("/")
            ? String(settings.serverURL.dropLast())
            : settings.serverURL

        guard let url = URL(string: "\(baseURL)/api/message") else {
            throw GreenError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("Bearer \(settings.authToken)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")

        var body: [String: Any] = ["command": command]
        if let data { body["data"] = data }
        request.httpBody = try JSONSerialization.data(withJSONObject: body)

        let (responseData, response) = try await session.data(for: request)

        guard let http = response as? HTTPURLResponse else {
            throw GreenError.invalidResponse
        }

        switch http.statusCode {
        case 200:
            break
        case 401:
            throw GreenError.unauthorized
        default:
            let body = String(data: responseData, encoding: .utf8) ?? ""
            throw GreenError.serverError(http.statusCode, body)
        }

        let decoded = try JSONDecoder().decode(GreenResponse.self, from: responseData)
        return decoded.messages
    }
}
