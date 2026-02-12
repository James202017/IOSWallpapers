import Foundation
import StoreKit

@MainActor
class SubscriptionService: ObservableObject {
    static let shared = SubscriptionService()

    enum ProductID {
        static let monthly = "wallpaperai.monthly"
        static let yearly = "wallpaperai.yearly"
        static let weekly = "wallpaperai.weekly"
    }

    @Published private(set) var products: [Product] = []
    @Published private(set) var currentSubscription: Subscription?
    @Published private(set) var isLoading = false
    @Published private(set) var error: Error?
    @Published private(set) var showPaywall = false

    private var updateListenerTask: Task<Void, Never>?

    private init() {
        startTransactionListener()
        Task {
            await loadProducts()
            await verifySubscriptionStatus()
        }
    }

    deinit { updateListenerTask?.cancel() }

    private func startTransactionListener() {
        updateListenerTask = Task.detached { [weak self] in
            guard let self else { return }
            for await update in Transaction.updates {
                do {
                    let transaction = try Self.checkVerified(update)
                    await self.processVerifiedTransaction(transaction)
                    await transaction.finish()
                } catch {
                    await MainActor.run { self.error = error }
                }
            }
        }
    }

    static func checkVerified<T>(_ result: VerificationResult<T>) throws -> T {
        switch result {
        case .verified(let safe): return safe
        case .unverified: throw StoreKitError.notEntitled
        }
    }

    func loadProducts() async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            let ids = Set([ProductID.monthly, ProductID.yearly, ProductID.weekly])
            products = try await Product.products(for: ids).sorted { $0.price < $1.price }
        } catch {
            self.error = error
        }
    }

    func purchase(_ product: Product) async throws {
        isLoading = true
        error = nil
        defer { isLoading = false }

        let result = try await product.purchase()
        switch result {
        case .success(let verification):
            let transaction = try Self.checkVerified(verification)
            await processVerifiedTransaction(transaction)
            await transaction.finish()
        case .pending, .userCancelled:
            break
        @unknown default:
            break
        }
    }

    func restorePurchases() async {
        isLoading = true
        error = nil
        defer { isLoading = false }

        do {
            try await AppStore.sync()
            await verifySubscriptionStatus()
        } catch {
            self.error = error
        }
    }

    func verifySubscriptionStatus() async {
        do {
            var latest: Transaction?
            for await entitlement in Transaction.currentEntitlements {
                let transaction = try Self.checkVerified(entitlement)
                guard [ProductID.monthly, ProductID.yearly, ProductID.weekly].contains(transaction.productID) else { continue }
                if latest == nil || transaction.purchaseDate > latest!.purchaseDate {
                    latest = transaction
                }
            }

            if let latest { await processVerifiedTransaction(latest) }
            else { await clearSubscription() }
        } catch {
            self.error = error
        }
    }

    private func processVerifiedTransaction(_ transaction: Transaction) async {
        let billing: BillingPeriod = {
            switch transaction.productID {
            case ProductID.weekly: return .weekly
            case ProductID.yearly: return .yearly
            default: return .monthly
            }
        }()

        let revoked = transaction.revocationDate != nil
        let expired = (transaction.expirationDate ?? .distantFuture) < Date()
        let status: SubscriptionTransactionStatus = revoked ? .revoked : (expired ? .expired : .active)

        let sub = Subscription(
            userId: AuthService.shared.currentUser?.id ?? "",
            productId: transaction.productID,
            status: status,
            startedAt: transaction.purchaseDate,
            expiresAt: transaction.expirationDate ?? Date().addingTimeInterval(30 * 24 * 3600),
            renewalAt: transaction.expirationDate,
            billingPeriod: billing,
            originalTransactionId: String(transaction.originalID),
            autoRenewStatus: true
        )

        currentSubscription = sub

        if let user = AuthService.shared.currentUser {
            var updatedUser = user
            updatedUser.subscriptionStatus = sub.isActive ? .active : .expired
            await AuthService.shared.updateUser(updatedUser)

            if sub.isActive {
                await QuotaService.shared.grantPremiumGenerations(mode: updatedUser.subscriptionMode ?? .immediate)
            } else {
                await QuotaService.shared.clearPremiumGenerations()
            }
        }

        showPaywall = false
    }

    private func clearSubscription() async {
        currentSubscription = nil
        if let user = AuthService.shared.currentUser {
            var updatedUser = user
            updatedUser.subscriptionStatus = .free
            await AuthService.shared.updateUser(updatedUser)
        }
        await QuotaService.shared.clearPremiumGenerations()
    }

    var monthlyProduct: Product? { products.first { $0.id == ProductID.monthly } }
    var yearlyProduct: Product? { products.first { $0.id == ProductID.yearly } }
    var weeklyProduct: Product? { products.first { $0.id == ProductID.weekly } }

    func isSubscribed() -> Bool { currentSubscription?.isActive ?? false }
    func subscriptionDaysRemaining() -> Int { currentSubscription?.daysRemaining ?? 0 }
}
