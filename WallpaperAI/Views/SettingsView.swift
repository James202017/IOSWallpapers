import SwiftUI

/// Экран настроек
struct SettingsView: View {
    @StateObject private var viewModel = SettingsViewModel()
    @State private var showDeleteAlert = false
    
    var body: some View {
        NavigationStack {
            List {
                // Subscription Section
                Section {
                    HStack {
                        Image(systemName: "crown.fill")
                            .foregroundColor(.yellow)
                            .font(.title2)
                        VStack(alignment: .leading, spacing: 4) {
                            Text(viewModel.subscriptionStatus)
                                .font(.headline)
                            
                            if viewModel.isPremium && viewModel.subscriptionDaysRemaining > 0 {
                                Text("\(viewModel.subscriptionDaysRemaining) days remaining")
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                        
                        Spacer()
                        
                        Button("Manage") {
                            viewModel.manageSubscription()
                        }
                        .font(.subheadline)
                    }
                    .padding(.vertical, 4)
                } header: {
                    Text("Subscription")
                } footer: {
                    Text("Upgrade to Premium for unlimited generations and 4K quality.")
                }
                
                // Usage Section
                Section {
                    HStack {
                        Label("Free Generations", systemImage: "sparkles")
                        Spacer()
                        Text("\(viewModel.freeGenerationsLeft) left")
                            .foregroundColor(.secondary)
                    }
                    
                    if viewModel.isPremium {
                        HStack {
                            Label("Premium Generations", systemImage: "crown")
                            Spacer()
                            Text("\(viewModel.premiumGenerationsLeft) left")
                                .foregroundColor(.secondary)
                        }
                    }
                } header: {
                    Text("Usage")
                }
                
                // Account Section
                Section {
                    if let email = viewModel.userEmail {
                        HStack {
                            Label("Email", systemImage: "envelope")
                            Spacer()
                            Text(email)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    if let name = viewModel.userName {
                        HStack {
                            Label("Name", systemImage: "person")
                            Spacer()
                            Text(name)
                                .foregroundColor(.secondary)
                        }
                    }
                    
                    Button(role: .destructive) {
                        showDeleteAlert = true
                    } label: {
                        Label("Delete Account", systemImage: "trash")
                    }
                } header: {
                    Text("Account")
                }
                
                // Preferences Section
                Section {
                    Toggle("Notifications", isOn: $viewModel.notificationsEnabled)
                    
                    Toggle("Haptic Feedback", isOn: $viewModel.hapticFeedbackEnabled)
                    
                    Picker("Language", selection: $viewModel.selectedLanguage) {
                        Text("English").tag("en")
                        Text("Русский").tag("ru")
                        Text("Deutsch").tag("de")
                        Text("Français").tag("fr")
                        Text("Español").tag("es")
                        Text("中文").tag("zh")
                        Text("日本語").tag("ja")
                        Text("한국어").tag("ko")
                    }
                } header: {
                    Text("Preferences")
                }
                
                // Data Section
                Section {
                    Button {
                        viewModel.clearCache()
                    } label: {
                        Label("Clear Cache", systemImage: "trash")
                    }
                    
                    Button {
                        viewModel.clearHistory()
                    } label: {
                        Label("Clear History", systemImage: "clock.arrow.circlepath")
                    }
                    
                    Button {
                        Task {
                            await viewModel.restorePurchases()
                        }
                    } label: {
                        Label("Restore Purchases", systemImage: "arrow.clockwise")
                    }
                } header: {
                    Text("Data")
                }
                
                // Support Section
                Section {
                    Button {
                        viewModel.openSupport()
                    } label: {
                        Label("Contact Support", systemImage: "envelope")
                    }
                    
                    Button {
                        viewModel.openPrivacyPolicy()
                    } label: {
                        Label("Privacy Policy", systemImage: "hand.raised")
                    }
                    
                    Button {
                        viewModel.openTermsOfService()
                    } label: {
                        Label("Terms of Service", systemImage: "doc.text")
                    }
                } header: {
                    Text("Support")
                }
                
                // App Info
                Section {
                    HStack {
                        Label("Version", systemImage: "info.circle")
                        Spacer()
                        Text("1.0.0")
                            .foregroundColor(.secondary)
                    }
                }
            }
            .navigationTitle("Settings")
            .alert("Delete Account", isPresented: $showDeleteAlert) {
                Button("Cancel", role: .cancel) { }
                Button("Delete", role: .destructive) {
                    Task {
                        await viewModel.confirmDeleteAccount()
                    }
                }
            } message: {
                Text("Are you sure you want to delete your account? This action cannot be undone.")
            }
            .alert("Restore Purchases", isPresented: $viewModel.showRestoreAlert) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(viewModel.restoreMessage)
            }
        }
    }
}

#Preview {
    SettingsView()
}
