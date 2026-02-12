import Foundation

@MainActor
class QuotaService: ObservableObject {
    static let shared = QuotaService()

    @Published private(set) var quota: Quota?
    @Published private(set) var isLoading = false
    @Published private(set) var error: Error?

    private let userDefaults = UserDefaults.standard
    private let quotaKey = "user_quota"

    private init() {
        loadCachedQuota()
    }

    func fetchQuota() async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            let dto = try await APIClient.shared.getQuota()
            var q = quota ?? Quota(userId: AuthService.shared.currentUser?.id ?? AuthService.shared.deviceFingerprint)
            q.freeGenerationsUsed = max(0, q.freeGenerationsTotal - dto.freeLeft)
            q.premiumMode = dto.mode.flatMap { SubscriptionMode(rawValue: $0) }
            q.premiumGenerationsRemaining = dto.premiumLeft
            q.dailyGenerationsCount = dto.dailyUsed
            quota = q
            saveQuotaLocally(q)

            if var user = AuthService.shared.currentUser {
                user.isPremium = dto.isPremium
                user.subscriptionMode = dto.mode.flatMap { SubscriptionMode(rawValue: $0) }
                await AuthService.shared.updateUser(user)
            }
        } catch {
            self.error = error
            if quota == nil {
                let userId = AuthService.shared.currentUser?.id ?? AuthService.shared.deviceFingerprint
                quota = Quota(userId: userId)
                saveQuotaLocally(quota!)
            }
            resetDailyQuotaIfNeeded()
        }
    }

    func checkCanGenerate() -> (canGenerate: Bool, reason: String?) {
        guard var quota else { return (false, "Quota not loaded") }
        quota.resetIfNeeded()
        self.quota = quota

        let user = AuthService.shared.currentUser
        let isPremium = user?.isPremium ?? false
        let mode = user?.subscriptionMode

        if !isPremium {
            if quota.hasFreeGenerationsLeft {
                return (true, "\(quota.freeGenerationsLeft) free generations left")
            }
            return (false, "No free generations left. Upgrade to Premium!")
        }

        switch mode {
        case .immediate:
            if quota.hasPremiumGenerations {
                return (true, "\(quota.premiumGenerationsRemaining ?? 0) generations left")
            }
            return (false, "No generations left. Wait for next billing period.")

        case .daily:
            if quota.hasDailyGenerationsLeft {
                return (true, "\(quota.dailyGenerationsLeft) generations left today")
            }
            return (false, "Daily limit reached. Come back tomorrow!")

        case .none:
            return (false, "Please select a subscription mode")
        }
    }

    func useGeneration() async throws {
        guard var currentQuota = quota else { throw QuotaError.notLoaded }

        currentQuota.resetIfNeeded()
        let user = AuthService.shared.currentUser
        let isPremium = user?.isPremium ?? false
        let mode = user?.subscriptionMode

        if isPremium {
            switch mode {
            case .immediate:
                guard let remaining = currentQuota.premiumGenerationsRemaining, remaining > 0 else {
                    throw QuotaError.noGenerationsLeft
                }
                currentQuota.premiumGenerationsRemaining = remaining - 1
            case .daily:
                let used = currentQuota.dailyGenerationsCount ?? 0
                guard used < currentQuota.dailyGenerationsLimit else {
                    throw QuotaError.noGenerationsLeft
                }
                currentQuota.dailyGenerationsCount = used + 1
            case .none:
                throw QuotaError.serverError("Subscription mode is not selected")
            }
        } else {
            guard currentQuota.freeGenerationsUsed < currentQuota.freeGenerationsTotal else {
                throw QuotaError.noGenerationsLeft
            }
            currentQuota.freeGenerationsUsed += 1
        }

        quota = currentQuota
        saveQuotaLocally(currentQuota)
    }

    func resetDailyQuotaIfNeeded() {
        guard var currentQuota = quota else { return }
        currentQuota.resetIfNeeded()
        quota = currentQuota
        saveQuotaLocally(currentQuota)
    }

    func grantPremiumGenerations(mode: SubscriptionMode) async {
        var currentQuota = quota ?? Quota(userId: AuthService.shared.currentUser?.id ?? AuthService.shared.deviceFingerprint)
        currentQuota.premiumMode = mode

        switch mode {
        case .immediate:
            if currentQuota.premiumGenerationsRemaining == nil || (currentQuota.premiumGenerationsRemaining ?? 0) <= 0 {
                currentQuota.premiumGenerationsRemaining = 20
                currentQuota.premiumGenerationsTotal = 20
            }
            currentQuota.lastPremiumResetDate = Date()
        case .daily:
            currentQuota.dailyGenerationsCount = 0
            currentQuota.dailyGenerationsLimit = 5
            currentQuota.lastDailyResetDate = Date()
        }

        quota = currentQuota
        saveQuotaLocally(currentQuota)
    }

    func clearPremiumGenerations() async {
        var currentQuota = quota ?? Quota(userId: AuthService.shared.currentUser?.id ?? AuthService.shared.deviceFingerprint)
        currentQuota.premiumMode = nil
        currentQuota.premiumGenerationsRemaining = nil
        currentQuota.premiumGenerationsTotal = nil
        currentQuota.dailyGenerationsCount = nil
        currentQuota.lastDailyResetDate = nil
        quota = currentQuota
        saveQuotaLocally(currentQuota)
    }

    private func loadCachedQuota() {
        guard let data = userDefaults.data(forKey: quotaKey),
              let cached = try? JSONDecoder().decode(Quota.self, from: data) else { return }
        var q = cached
        q.resetIfNeeded()
        quota = q
    }

    private func saveQuotaLocally(_ quota: Quota) {
        if let data = try? JSONEncoder().encode(quota) {
            userDefaults.set(data, forKey: quotaKey)
        }
    }
}

enum QuotaError: LocalizedError {
    case notLoaded
    case noGenerationsLeft
    case serverError(String)

    var errorDescription: String? {
        switch self {
        case .notLoaded: return "Quota not loaded. Please try again."
        case .noGenerationsLeft: return "No generations left. Upgrade to Premium!"
        case .serverError(let message): return "Server error: \(message)"
        }
    }
}
