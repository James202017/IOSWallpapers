import SwiftUI

@main
struct WallpaperAIApp: App {
    @StateObject private var authService = AuthService.shared
    @StateObject private var quotaService = QuotaService.shared
    @StateObject private var subscriptionService = SubscriptionService.shared
    
    init() {
        // Initialize services
        _ = AuthService.shared
        _ = QuotaService.shared
        _ = SubscriptionService.shared
        _ = GenerationService.shared
        _ = StorageService.shared
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(authService)
                .environmentObject(quotaService)
                .environmentObject(subscriptionService)
        }
    }
}

/// Root content view that handles authentication state
struct ContentView: View {
    @EnvironmentObject private var authService: AuthService
    
    var body: some View {
        Group {
            if authService.isAuthenticated {
                HomeView()
            } else {
                OnboardingView()
            }
        }
        .animation(.easeInOut, value: authService.isAuthenticated)
    }
}

#Preview {
    ContentView()
        .environmentObject(AuthService.shared)
        .environmentObject(QuotaService.shared)
        .environmentObject(SubscriptionService.shared)
}
