import Foundation

@MainActor
final class APIClient {
    static let shared = APIClient()
    private init() {}

    private var baseURL: URL { URL(string: Constants.API.baseURL)! }

    private var userId: String {
        AuthService.shared.currentUser?.id ?? AuthService.shared.deviceFingerprint
    }

    private func request(path: String, method: String = "GET", body: Data? = nil) -> URLRequest {
        var req = URLRequest(url: baseURL.appendingPathComponent(path))
        req.httpMethod = method
        req.timeoutInterval = Constants.API.timeout
        req.setValue("application/json", forHTTPHeaderField: "Content-Type")
        req.setValue(userId, forHTTPHeaderField: "X-User-Id")
        req.httpBody = body
        return req
    }

    func getQuota() async throws -> QuotaDTO {
        let (data, resp) = try await URLSession.shared.data(for: request(path: "quota"))
        try Self.ensureOK(resp, data: data)
        return try JSONDecoder().decode(QuotaDTO.self, from: data)
    }

    func createJob(prompt: String, style: WallpaperStyle, aspectRatio: AspectRatio, isLive: Bool) async throws -> CreateJobResponse {
        let payload = CreateJobRequest(prompt: prompt, style: style.rawValue, aspectRatio: aspectRatio.rawValue, isLive: isLive)
        let body = try JSONEncoder().encode(payload)
        let (data, resp) = try await URLSession.shared.data(for: request(path: "generation/jobs", method: "POST", body: body))
        try Self.ensureOK(resp, data: data)
        return try JSONDecoder().decode(CreateJobResponse.self, from: data)
    }

    func completeMockJob(jobId: String) async throws {
        let (_, resp) = try await URLSession.shared.data(for: request(path: "generation/jobs/\(jobId)/mock-complete", method: "POST"))
        try Self.ensureOK(resp, data: nil)
    }

    func getJob(jobId: String) async throws -> JobStatusResponse {
        let (data, resp) = try await URLSession.shared.data(for: request(path: "generation/jobs/\(jobId)"))
        try Self.ensureOK(resp, data: data)
        return try JSONDecoder().decode(JobStatusResponse.self, from: data)
    }

    func consume(jobId: String) async throws {
        let body = try JSONEncoder().encode(ConsumeRequest(jobId: jobId))
        let (_, resp) = try await URLSession.shared.data(for: request(path: "quota/consume", method: "POST", body: body))
        try Self.ensureOK(resp, data: nil)
    }

    private static func ensureOK(_ response: URLResponse, data: Data?) throws {
        guard let http = response as? HTTPURLResponse else { throw URLError(.badServerResponse) }
        guard (200..<300).contains(http.statusCode) else {
            let msg = data.flatMap { String(data: $0, encoding: .utf8) } ?? "HTTP \(http.statusCode)"
            throw NSError(domain: "API", code: http.statusCode, userInfo: [NSLocalizedDescriptionKey: msg])
        }
    }
}

struct QuotaDTO: Codable {
    let isPremium: Bool
    let mode: String?
    let freeLeft: Int
    let premiumLeft: Int?
    let dailyUsed: Int
    let canGenerate: Bool
    let message: String
}

struct CreateJobRequest: Codable {
    let prompt: String
    let style: String
    let aspectRatio: String
    let isLive: Bool
}

struct CreateJobResponse: Codable {
    let jobId: String
    let status: String
}

struct JobStatusResponse: Codable {
    let jobId: String?
    let status: String?
    let imageUrl: String?
    let previewUrl: String?
    let livePhotoZipUrl: String?
    let error: String?
}

private struct ConsumeRequest: Codable { let jobId: String }
