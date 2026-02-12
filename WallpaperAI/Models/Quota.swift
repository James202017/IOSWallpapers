import Foundation

/// Модель квот пользователя
struct Quota: Codable, Equatable {
    let userId: String

    // Free tier
    var freeGenerationsUsed: Int
    var freeGenerationsTotal: Int

    // Premium mode
    var premiumMode: SubscriptionMode?

    // Premium immediate mode (20 per billing cycle)
    var premiumGenerationsRemaining: Int?
    var premiumGenerationsTotal: Int?
    var lastPremiumResetDate: Date?

    // Premium daily mode (5/day)
    var dailyGenerationsCount: Int?
    var dailyGenerationsLimit: Int
    var lastDailyResetDate: Date?

    init(
        userId: String,
        freeGenerationsUsed: Int = 0,
        freeGenerationsTotal: Int = 5,
        premiumMode: SubscriptionMode? = nil,
        premiumGenerationsRemaining: Int? = nil,
        premiumGenerationsTotal: Int? = nil,
        lastPremiumResetDate: Date? = nil,
        dailyGenerationsCount: Int? = nil,
        dailyGenerationsLimit: Int = 5,
        lastDailyResetDate: Date? = nil
    ) {
        self.userId = userId
        self.freeGenerationsUsed = freeGenerationsUsed
        self.freeGenerationsTotal = freeGenerationsTotal
        self.premiumMode = premiumMode
        self.premiumGenerationsRemaining = premiumGenerationsRemaining
        self.premiumGenerationsTotal = premiumGenerationsTotal
        self.lastPremiumResetDate = lastPremiumResetDate
        self.dailyGenerationsCount = dailyGenerationsCount
        self.dailyGenerationsLimit = dailyGenerationsLimit
        self.lastDailyResetDate = lastDailyResetDate
    }

    var freeGenerationsLeft: Int { max(0, freeGenerationsTotal - freeGenerationsUsed) }
    var hasFreeGenerationsLeft: Bool { freeGenerationsLeft > 0 }
    var hasPremiumGenerations: Bool { (premiumGenerationsRemaining ?? 0) > 0 }

    var dailyGenerationsLeft: Int {
        let used = dailyGenerationsCount ?? 0
        return max(0, dailyGenerationsLimit - used)
    }

    var hasDailyGenerationsLeft: Bool { dailyGenerationsLeft > 0 }

    mutating func resetIfNeeded(now: Date = Date()) {
        let calendar = Calendar.current
        if let lastDailyResetDate, !calendar.isDate(lastDailyResetDate, inSameDayAs: now) {
            dailyGenerationsCount = 0
            self.lastDailyResetDate = now
        }
    }
}
