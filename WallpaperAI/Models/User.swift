import Foundation

/// Модель пользователя
struct User: Identifiable, Codable, Equatable {
    let id: String
    var email: String?
    var displayName: String?
    var avatarURL: String?
    var createdAt: Date
    var lastActiveAt: Date
    var subscriptionStatus: SubscriptionStatus
    var subscriptionMode: SubscriptionMode?
    var deviceFingerprint: String?
    
    init(
        id: String = UUID().uuidString,
        email: String? = nil,
        displayName: String? = nil,
        avatarURL: String? = nil,
        createdAt: Date = Date(),
        lastActiveAt: Date = Date(),
        subscriptionStatus: SubscriptionStatus = .free,
        subscriptionMode: SubscriptionMode? = nil,
        deviceFingerprint: String? = nil
    ) {
        self.id = id
        self.email = email
        self.displayName = displayName
        self.avatarURL = avatarURL
        self.createdAt = createdAt
        self.lastActiveAt = lastActiveAt
        self.subscriptionStatus = subscriptionStatus
        self.subscriptionMode = subscriptionMode
        self.deviceFingerprint = deviceFingerprint
    }
    
    var isPremium: Bool {
        subscriptionStatus == .active
    }
}

/// Статус подписки
enum SubscriptionStatus: String, Codable, CaseIterable {
    case free
    case active
    case expired
    case cancelled
    case inGracePeriod
    
    var displayName: String {
        switch self {
        case .free: return "Free"
        case .active: return "Premium"
        case .expired: return "Expired"
        case .cancelled: return "Cancelled"
        case .inGracePeriod: return "Grace Period"
        }
    }
}

/// Режим подписки для генераций
enum SubscriptionMode: String, Codable, CaseIterable {
    case immediate // 20 генераций сразу
    case daily // 5 генераций в день
    
    var displayName: String {
        switch self {
        case .immediate: return "20 immediately"
        case .daily: return "5 per day"
        }
    }
    
    var description: String {
        switch self {
        case .immediate: return "Get 20 generations each billing period"
        case .daily: return "Get 5 generations every day"
        }
    }
}
