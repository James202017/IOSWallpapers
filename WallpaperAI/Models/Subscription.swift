import Foundation

/// Модель подписки
struct Subscription: Codable, Identifiable, Equatable {
    let id: String
    let userId: String
    let productId: String
    let status: SubscriptionTransactionStatus
    let startedAt: Date
    var expiresAt: Date
    var renewalAt: Date?
    var cancelledAt: Date?
    var billingPeriod: BillingPeriod
    var originalTransactionId: String?
    let autoRenewStatus: Bool

    init(
        id: String = UUID().uuidString,
        userId: String,
        productId: String,
        status: SubscriptionTransactionStatus = .active,
        startedAt: Date = Date(),
        expiresAt: Date,
        renewalAt: Date? = nil,
        cancelledAt: Date? = nil,
        billingPeriod: BillingPeriod = .monthly,
        originalTransactionId: String? = nil,
        autoRenewStatus: Bool = true
    ) {
        self.id = id
        self.userId = userId
        self.productId = productId
        self.status = status
        self.startedAt = startedAt
        self.expiresAt = expiresAt
        self.renewalAt = renewalAt
        self.cancelledAt = cancelledAt
        self.billingPeriod = billingPeriod
        self.originalTransactionId = originalTransactionId
        self.autoRenewStatus = autoRenewStatus
    }

    var isActive: Bool {
        status == .active || status == .inGracePeriod
    }

    var daysRemaining: Int {
        let now = Date()
        guard now < expiresAt else { return 0 }
        return Calendar.current.dateComponents([.day], from: now, to: expiresAt).day ?? 0
    }
}

/// Статус транзакции подписки
enum SubscriptionTransactionStatus: String, Codable {
    case active
    case expired
    case cancelled
    case inGracePeriod
    case inBillingRetry
    case refunded
    case revoked

    var displayName: String {
        switch self {
        case .active: return "Active"
        case .expired: return "Expired"
        case .cancelled: return "Cancelled"
        case .inGracePeriod: return "Grace Period"
        case .inBillingRetry: return "Billing Retry"
        case .refunded: return "Refunded"
        case .revoked: return "Revoked"
        }
    }
}

/// Биллинг период
enum BillingPeriod: String, Codable, CaseIterable {
    case weekly
    case monthly
    case yearly
    case custom

    var displayName: String {
        switch self {
        case .weekly: return "Weekly"
        case .monthly: return "Monthly"
        case .yearly: return "Yearly"
        case .custom: return "Custom"
        }
    }

    var days: Int {
        switch self {
        case .weekly: return 7
        case .monthly: return 30
        case .yearly: return 365
        case .custom: return 30
        }
    }
}

/// Продукт подписки из App Store
struct SubscriptionProduct: Identifiable, Codable, Equatable {
    let id: String
    let productId: String
    let title: String
    let description: String
    let price: Decimal
    let priceLocaleIdentifier: String
    let billingPeriod: BillingPeriod

    var formattedPrice: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = Locale(identifier: priceLocaleIdentifier)
        return formatter.string(from: price as NSDecimalNumber) ?? "\(price)"
    }

    var displayTitle: String {
        "\(title) - \(formattedPrice)/\(billingPeriod.displayName.lowercased())"
    }
}
