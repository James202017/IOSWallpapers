import Foundation
import SwiftUI
import StoreKit

/// ViewModel для экрана Paywall
@MainActor
class PaywallViewModel: ObservableObject {
    @Published var selectedMode: SubscriptionMode = .immediate
    @Published var isLoading = false
    @Published var error: Error?
    @Published var showSuccess = false
    
    private let subscriptionService = SubscriptionService.shared
    private let authService = AuthService.shared
    
    // MARK: - Subscription Plans
    
    var monthlyProduct: Product? {
        subscriptionService.monthlyProduct
    }
    
    var yearlyProduct: Product? {
        subscriptionService.yearlyProduct
    }
    
    var weeklyProduct: Product? {
        subscriptionService.weeklyProduct
    }
    
    var products: [Product] {
        subscriptionService.products
    }
    
    // MARK: - Purchase
    
    func purchaseMonthly() async {
        guard let product = monthlyProduct else { return }
        await purchase(product)
    }
    
    func purchaseYearly() async {
        guard let product = yearlyProduct else { return }
        await purchase(product)
    }
    
    func purchaseWeekly() async {
        guard let product = weeklyProduct else { return }
        await purchase(product)
    }
    
    func purchase(_ product: Product) async {
        isLoading = true
        error = nil
        
        do {
            try await subscriptionService.purchase(product)
            showSuccess = true
        } catch {
            self.error = error
        }
        
        isLoading = false
    }
    
    // MARK: - Restore
    
    func restorePurchases() async {
        isLoading = true
        error = nil
        
        await subscriptionService.restorePurchases()
        
        isLoading = false
    }
    
    // MARK: - Mode Selection
    
    func selectMode(_ mode: SubscriptionMode) {
        selectedMode = mode
        
        // Сохраняем выбор пользователя
        if var user = authService.currentUser {
            user.subscriptionMode = mode
            Task {
                await authService.updateUser(user)
            }
        }
    }
    
    // MARK: - Benefits
    
    var freeBenefits: [String] {
        [
            "5 free generations",
            "Basic styles",
            "Standard quality",
            "Save to Photos"
        ]
    }
    
    var premiumBenefits: [String] {
        switch selectedMode {
        case .immediate:
            return [
                "20 generations per month",
                "All styles unlocked",
                "4K quality",
                "Priority generation",
                "No watermarks",
                "Live Photo support"
            ]
        case .daily:
            return [
                "5 generations per day",
                "All styles unlocked",
                "4K quality",
                "Priority generation",
                "No watermarks",
                "Live Photo support"
            ]
        }
    }
}
