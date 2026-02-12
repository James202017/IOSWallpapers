import SwiftUI
import StoreKit

/// Экран Paywall
struct PaywallView: View {
    @StateObject private var viewModel = PaywallViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 32) {
                    // Header
                    headerSection
                    
                    // Mode Selection
                    modeSelectionSection
                    
                    // Benefits
                    benefitsSection
                    
                    // Subscription Plans
                    plansSection
                    
                    // Restore
                    restoreSection
                    
                    // Terms
                    termsSection
                }
                .padding()
            }
            .navigationTitle("Premium")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Close") {
                        dismiss()
                    }
                }
            }
            .alert("Success!", isPresented: $viewModel.showSuccess) {
                Button("OK") {
                    dismiss()
                }
            } message: {
                Text("Welcome to Premium!")
            }
        }
    }
    
    // MARK: - Header
    
    private var headerSection: some View {
        VStack(spacing: 16) {
            Image(systemName: "crown.fill")
                .font(.system(size: 60))
                .foregroundColor(.yellow)
            
            Text("Unlock Premium")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Get unlimited creative wallpapers")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }
    
    // MARK: - Mode Selection
    
    private var modeSelectionSection: some View {
        VStack(spacing: 12) {
            Text("Choose your generation mode")
                .font(.headline)
            
            HStack(spacing: 12) {
                ModeButton(
                    title: "20 at once",
                    description: "20 generations per month",
                    isSelected: viewModel.selectedMode == .immediate
                ) {
                    viewModel.selectMode(.immediate)
                }
                
                ModeButton(
                    title: "5 per day",
                    description: "5 generations every day",
                    isSelected: viewModel.selectedMode == .daily
                ) {
                    viewModel.selectMode(.daily)
                }
            }
        }
    }
    
    // MARK: - Benefits
    
    private var benefitsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Premium Benefits")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                ForEach(viewModel.premiumBenefits, id: \.self) { benefit in
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text(benefit)
                            .font(.subheadline)
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Plans
    
    private var plansSection: some View {
        VStack(spacing: 16) {
            if let yearlyProduct = viewModel.yearlyProduct {
                PlanCard(
                    product: yearlyProduct,
                    isRecommended: true
                ) {
                    Task {
                        await viewModel.purchaseYearly()
                    }
                }
            }
            
            if let monthlyProduct = viewModel.monthlyProduct {
                PlanCard(
                    product: monthlyProduct,
                    isRecommended: false
                ) {
                    Task {
                        await viewModel.purchaseMonthly()
                    }
                }
            }
        }
    }
    
    // MARK: - Restore
    
    private var restoreSection: some View {
        Button {
            Task {
                await viewModel.restorePurchases()
            }
        } label: {
            Text("Restore Purchases")
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
    }
    
    // MARK: - Terms
    
    private var termsSection: some View {
        VStack(spacing: 8) {
            Text("Subscriptions auto-renew unless cancelled at least 24 hours before the end of the current period.")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            HStack(spacing: 16) {
                Button("Privacy Policy") {
                    // Open privacy policy
                }
                .font(.caption)
                .foregroundColor(.secondary)
                
                Button("Terms of Service") {
                    // Open terms
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
        }
    }
}

// MARK: - Mode Button

struct ModeButton: View {
    let title: String
    let description: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 4) {
                Text(title)
                    .font(.headline)
                Text(description)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .padding()
            .background(isSelected ? Color.accentColor : Color(.secondarySystemBackground))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.accentColor : Color.clear, lineWidth: 2)
            )
        }
    }
}

// MARK: - Plan Card

struct PlanCard: View {
    let product: Product
    let isRecommended: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    if isRecommended {
                        Text("BEST VALUE")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.white)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.yellow)
                            .cornerRadius(4)
                    }
                    
                    Text(displayName)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(product.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                Text(formattedPrice)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isRecommended ? Color.yellow : Color.clear, lineWidth: 2)
            )
        }
    }
    
    var displayName: String {
        switch product.id {
        case "wallpaperai.yearly":
            return "Yearly"
        case "wallpaperai.monthly":
            return "Monthly"
        case "wallpaperai.weekly":
            return "Weekly"
        default:
            return "Subscription"
        }
    }
    
    var formattedPrice: String {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.locale = product.priceLocale
        let priceString = formatter.string(from: product.price as NSDecimalNumber) ?? "\(product.price)"
        
        switch product.id {
        case "wallpaperai.yearly":
            return "\(priceString)/year"
        case "wallpaperai.monthly":
            return "\(priceString)/month"
        case "wallpaperai.weekly":
            return "\(priceString)/week"
        default:
            return priceString
        }
    }
