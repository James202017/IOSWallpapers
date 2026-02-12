import Foundation
import UIKit

@MainActor
class GenerationService: ObservableObject {
    static let shared = GenerationService()

    @Published private(set) var currentJob: GenerationJob?
    @Published private(set) var jobHistory: [GenerationJob] = []
    @Published private(set) var isGenerating = false
    @Published private(set) var progress: Double = 0.0
    @Published private(set) var error: Error?

    private let userDefaults = UserDefaults.standard
    private let historyKey = "generation_history"

    private init() { loadHistory() }

    func generateWallpaper(
        prompt: String,
        style: WallpaperStyle,
        aspectRatio: AspectRatio = .portrait,
        quality: GenerationQuality = .standard,
        isAnimated: Bool = false
    ) async throws -> GenerationJob {
        let (canGenerate, reason) = QuotaService.shared.checkCanGenerate()
        guard canGenerate else { throw GenerationError.quotaExceeded(reason ?? "Unknown") }

        isGenerating = true
        progress = 0.0
        error = nil
        defer { isGenerating = false }

        let uid = AuthService.shared.currentUser?.id ?? AuthService.shared.deviceFingerprint
        var localJob = GenerationJob(userId: uid, prompt: prompt, style: style, status: .queued, isAnimated: isAnimated)
        currentJob = localJob
        jobHistory.insert(localJob, at: 0)
        saveHistory()

        do {
            let created = try await APIClient.shared.createJob(prompt: prompt, style: style, aspectRatio: aspectRatio, isLive: isAnimated)
            localJob = GenerationJob(id: created.jobId, userId: uid, prompt: prompt, style: style, status: .queued, isAnimated: isAnimated)
            currentJob = localJob

            try await APIClient.shared.completeMockJob(jobId: created.jobId)

            for i in 1...8 {
                try await Task.sleep(nanoseconds: 300_000_000)
                progress = Double(i) / 10.0
            }

            let status = try await APIClient.shared.getJob(jobId: created.jobId)
            guard status.status == "succeeded" else { throw GenerationError.serverError("Job not completed") }

            try await APIClient.shared.consume(jobId: created.jobId)
            await QuotaService.shared.fetchQuota()

            localJob.status = .completed
            localJob.resultURL = status.imageUrl
            localJob.thumbnailURL = status.previewUrl ?? status.imageUrl
            localJob.previewURL = status.previewUrl
            localJob.completedAt = Date()
            localJob.generationTimeSeconds = 2.4
            progress = 1.0

            currentJob = localJob
            if let idx = jobHistory.firstIndex(where: { $0.id == created.jobId || $0.id == localJob.id }) {
                jobHistory[idx] = localJob
            } else {
                jobHistory.insert(localJob, at: 0)
            }
            saveHistory()
            return localJob
        } catch {
            self.error = error
            throw error
        }
    }

    func cancelGeneration() {
        if var job = currentJob {
            job.status = .cancelled
            currentJob = job
            if let index = jobHistory.firstIndex(where: { $0.id == job.id }) {
                jobHistory[index] = job
                saveHistory()
            }
        }
        currentJob = nil
        isGenerating = false
        progress = 0.0
    }

    func retryGeneration(_ job: GenerationJob) async throws {
        _ = try await generateWallpaper(prompt: job.prompt, style: job.style, aspectRatio: .portrait, isAnimated: job.isAnimated)
    }

    func deleteJob(_ job: GenerationJob) { jobHistory.removeAll { $0.id == job.id }; saveHistory() }
    func clearHistory() { jobHistory.removeAll(); saveHistory() }

    private func loadHistory() {
        guard let data = userDefaults.data(forKey: historyKey), let history = try? JSONDecoder().decode([GenerationJob].self, from: data) else { return }
        jobHistory = history
    }

    private func saveHistory() {
        let limitedHistory = Array(jobHistory.prefix(50))
        if let data = try? JSONEncoder().encode(limitedHistory) { userDefaults.set(data, forKey: historyKey) }
    }
}

enum GenerationError: LocalizedError {
    case quotaExceeded(String)
    case serverError(String)
    case cancelled
    case invalidResponse

    var errorDescription: String? {
        switch self {
        case .quotaExceeded(let reason): return "Quota exceeded: \(reason)"
        case .serverError(let message): return "Server error: \(message)"
        case .cancelled: return "Generation was cancelled"
        case .invalidResponse: return "Invalid server response"
        }
    }
}
