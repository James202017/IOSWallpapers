import Foundation

/// Константы приложения
enum Constants {
    /// Bundle ID
    enum Bundle {
        static let identifier = "com.wallpaperai.app"
        static let groupIdentifier = "group.com.wallpaperai.app"
    }
    
    /// API
    enum API {
        static let baseURL = "http://127.0.0.1:8000"
        static let timeout: TimeInterval = 30
    }
    
    /// Storage
    enum Storage {
        static let maxCachedImages = 100
        static let maxHistoryItems = 50
        static let cacheExpirationDays = 7
    }
    
    /// Generation
    enum Generation {
        static let maxPromptLength = 500
        static let minPromptLength = 3
        static let defaultAspectRatio = "portrait"
        static let maxConcurrentGenerations = 1
    }
    
    /// Quotas
    enum Quota {
        static let freeGenerations = 5
        static let premiumImmediate = 20
        static let premiumDaily = 5
    }
    
    /// Animations
    enum Animation {
        static let standard = 0.3
        static let fast = 0.2
        static let slow = 0.5
    }
    
    /// UI
    enum UI {
        static let cornerRadius: CGFloat = 12
        static let smallCornerRadius: CGFloat = 8
        static let padding: CGFloat = 16
        static let smallPadding: CGFloat = 8
    }
    
    /// Errors
    enum Error {
        static let unknownError = "An unknown error occurred"
        static let networkError = "Network error. Please check your connection."
        static let serverError = "Server error. Please try again later."
        static let quotaExceeded = "Quota exceeded. Upgrade to Premium!"
    }
}

/// Product IDs для App Store
enum ProductIDs {
    static let weekly = "wallpaperai.weekly"
    static let monthly = "wallpaperai.monthly"
    static let yearly = "wallpaperai.yearly"
}

/// UserDefaults Keys
enum UserDefaultsKeys {
    static let currentUser = "current_user"
    static let userQuota = "user_quota"
    static let generationHistory = "generation_history"
    static let savedWallpapers = "saved_wallpapers"
    static let favorites = "favorites"
    static let deviceFingerprint = "device_fingerprint"
    static let hasCompletedOnboarding = "has_completed_onboarding"
    static let selectedLanguage = "selected_language"
}

/// Notification Names
extension Notification.Name {
    static let subscriptionStatusChanged = Notification.Name("subscriptionStatusChanged")
    static let quotaUpdated = Notification.Name("quotaUpdated")
    static let userDidSignIn = Notification.Name("userDidSignIn")
    static let userDidSignOut = Notification.Name("userDidSignOut")
}
