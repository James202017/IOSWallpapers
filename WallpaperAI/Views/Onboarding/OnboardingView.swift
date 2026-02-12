import SwiftUI

/// Onboarding экран
struct OnboardingView: View {
    @State private var currentPage = 0
    
    var body: some View {
        VStack(spacing: 0) {
            TabView(selection: $currentPage) {
                WelcomePage()
                    .tag(0)
                
                FeaturesPage()
                    .tag(1)
                
                SignInPage()
                    .tag(2)
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            
            // Page Indicator
            HStack(spacing: 8) {
                ForEach(0..<3, id: \.self) { index in
                    Circle()
                        .fill(index == currentPage ? Color.accentColor : Color.gray.opacity(0.3))
                        .frame(width: 8, height: 8)
                }
            }
            .padding(.bottom, 32)
            
            // Navigation Buttons
            HStack(spacing: 16) {
                if currentPage > 0 {
                    Button("Back") {
                        withAnimation {
                            currentPage -= 1
                        }
                    }
                    .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if currentPage < 2 {
                    Button {
                        withAnimation {
                            currentPage += 1
                        }
                    } label: {
                        Text("Next")
                            .fontWeight(.semibold)
                            .padding(.horizontal, 32)
                            .padding(.vertical, 12)
                            .background(Color.accentColor)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                } else {
                    NavigationLink {
                        SignInView()
                    } label: {
                        Text("Get Started")
                            .fontWeight(.semibold)
                            .padding(.horizontal, 32)
                            .padding(.vertical, 12)
                            .background(Color.accentColor)
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                }
            }
            .padding(.horizontal, 24)
            .padding(.bottom, 48)
        }
    }
}

// MARK: - Welcome Page

struct WelcomePage: View {
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            Image(systemName: "wand.and.stars")
                .font(.system(size: 80))
                .foregroundColor(.purple)
            
            VStack(spacing: 16) {
                Text("Welcome to WallpaperAI")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .multilineTextAlignment(.center)
                
                Text("Create stunning wallpapers with AI")
                    .font(.title3)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
            Spacer()
        }
        .padding()
    }
}

// MARK: - Features Page

struct FeaturesPage: View {
    var body: some View {
        VStack(spacing: 24) {
            Spacer()
            
            Text("Features")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            VStack(spacing: 20) {
                FeatureRow(
                    icon: "wand.and.stars",
                    title: "AI Generation",
                    description: "Create unique wallpapers from your descriptions"
                )
                
                FeatureRow(
                    icon: "photo.on.rectangle.angled",
                    title: "Live Photos",
                    description: "Animated wallpapers for iOS 17+"
                )
                
                FeatureRow(
                    icon: "crown.fill",
                    title: "Premium Quality",
                    description: "4K resolution and exclusive styles"
                )
            }
            .padding(.horizontal)
            
            Spacer()
            Spacer()
        }
        .padding()
    }
}

// MARK: - Feature Row

struct FeatureRow: View {
    let icon: String
    let title: String
    let description: String
    
    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(.purple)
                .frame(width: 40)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Sign In Page

struct SignInPage: View {
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            Text("Get Started")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Sign in to access your generations and manage your subscription")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            VStack(spacing: 16) {
                SignInWithAppleButton {
                    Task {
                        await AuthService.shared.signInWithApple()
                    }
                }
                .padding(.horizontal)
                
                Text("By continuing, you agree to our Terms of Service and Privacy Policy")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Spacer()
        }
        .padding()
    }
}

// MARK: - Sign In View

struct SignInView: View {
    var body: some View {
        VStack(spacing: 32) {
            Spacer()
            
            VStack(spacing: 16) {
                Image(systemName: "apple.logo")
                    .font(.system(size: 60))
                
                Text("Sign In")
                    .font(.largeTitle)
                    .fontWeight(.bold)
            }
            
            VStack(spacing: 16) {
                SignInWithAppleButton {
                    Task {
                        await AuthService.shared.signInWithApple()
                    }
                }
                
                Button {
                    Task {
                        await AuthService.shared.signInAnonymously()
                    }
                } label: {
                    Text("Continue as Guest")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .frame(height: 50)
                        .background(Color(.secondarySystemBackground))
                        .foregroundColor(.primary)
                        .cornerRadius(10)
                }
            }
            .padding(.horizontal)
            
            Spacer()
        }
    }
}

#Preview {
    OnboardingView()
}
