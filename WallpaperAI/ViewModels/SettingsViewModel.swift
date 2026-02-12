import Foundation
import SwiftUI

/// ViewModel для экрана настроек
@MainActor
class SettingsViewModel: ObservableObject {
    @Published var isPremium = false
    @Published var subscriptionDaysRemaining: Int = 0
    @Published var freeGenerationsLeft: Int = 0
    @Published var premiumGenerationsLeft: Int = 0
    
    @Published var selectedLanguage = "en"
    @Published var notificationsEnabled = true
    @Published var hapticFeedbackEnabled = true
    
    @Published var showDeleteConfirmation = false
    @Published var showRestoreAlert = false
    @Published var restoreMessage = ""
    
    private let authService = AuthService.shared
    private let subscriptionService = SubscriptionService.shared
    private let quotaService = QuotaService.shared
    
    init() {
        loadSettings()
    }
    
    // MARK: - Load Settings
    
    func loadSettings() {
        isPremium = authService.currentUser?.isPremium ?? false
        subscriptionDaysRemaining = subscriptionService.subscriptionDaysRemaining()
        
        if let quota = quotaService.quota {
            freeGenerationsLeft = quota.freeGenerationsLeft
            premiumGenerationsLeft = quota.premiumGenerationsRemaining ?? 0
        }
        
        selectedLanguage = Locale.current.language.languageCode?.identifier ?? "en"
    }
    
    // MARK: - Subscription
    
    var subscriptionStatus: String {
        if isPremium {
            if subscriptionDaysRemaining > 0 {
                return "Premium - \(subscriptionDaysRemaining) days remaining"
            }
            return "Premium"
        }
        return "Free"
    }
    
    func manageSubscription() {
        // Открыть App Store Subscription Management
        if let url = URL(string: "https://apps.apple.com/account/subscriptions") {
            UIApplication.shared.open(url)
        }
    }
    
    func restorePurchases() async {
        await subscriptionService.restorePurchases()
        
        if subscriptionService.isSubscribed() {
            restoreMessage = "Subscription restored successfully!"
        } else {
            restoreMessage = "No active subscription found."
        }
        
        showRestoreAlert = true
        loadSettings()
    }
    
    // MARK: - Account
    
    var userEmail: String? {
        authService.currentUser?.email
    }
    
    var userName: String? {
        authService.currentUser?.displayName
    }
    
    func signOut() async {
        await authService.signOut()
    }
    
    func deleteAccount() {
        showDeleteConfirmation = true
    }
    
    func confirmDeleteAccount() async {
        // TODO: Реализовать удаление аккаунта на сервере
        await authService.signOut()
        showDeleteConfirmation = false
    }
    
    // MARK: - Privacy Policy
    
    func openPrivacyPolicy() {
        if let url = URL(string: "https://yourapp.com/privacy") {
            UIApplication.shared.open(url)
        }
    }
    
    func openTermsOfService() {
        if let url = URL(string: "https://yourapp.com/terms") {
            UIApplication.shared.open(url)
        }
    }
    
    func openSupport() {
        if let url = URL(string: "mailto:support@yourapp.com") {
            UIApplication.shared.open(url)
        }
    }
    
    // MARK: - Data
    
    func clearCache() {
        // Очистка кэша изображений
        URLCache.shared.removeAllCachedResponses()
    }
    
    func clearHistory() {
        GenerationService.shared.clearHistory()
    }
}
