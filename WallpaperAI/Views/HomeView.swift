import SwiftUI

/// Главный экран приложения
struct HomeView: View {
    @StateObject private var viewModel = HomeViewModel()
    @State private var selectedWallpaper: Wallpaper?
    
    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    // Quick Generate Button
                    quickGenerateSection
                    
                    // Featured Section
                    if !viewModel.featuredWallpapers.isEmpty {
                        featuredSection
                    }
                    
                    // Categories
                    categoriesSection
                    
                    // Wallpapers Grid
                    wallpapersGrid
                }
                .padding()
            }
            .navigationTitle("WallpaperAI")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.showPaywall = true
                    } label: {
                        Image(systemName: "crown.fill")
                            .foregroundColor(.yellow)
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink {
                        SettingsView()
                    } label: {
                        Image(systemName: "gearshape.fill")
                    }
                }
            }
            .searchable(text: $viewModel.searchText, prompt: "Search wallpapers...")
            .refreshable {
                await viewModel.refresh()
            }
            .sheet(isPresented: $viewModel.showGenerator) {
                GeneratorView()
            }
            .sheet(isPresented: $viewModel.showPaywall) {
                PaywallView()
            }
        }
    }
    
    // MARK: - Sections
    
    private var quickGenerateSection: some View {
        Button {
            viewModel.startQuickGeneration()
        } label: {
            HStack {
                Image(systemName: "wand.and.stars")
                    .font(.title2)
                Text("Generate Wallpaper")
                    .font(.headline)
                Spacer()
                Image(systemName: "chevron.right")
            }
            .padding()
            .background(Color.accentColor)
            .foregroundColor(.white)
            .cornerRadius(12)
        }
    }
    
    private var featuredSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Featured")
                .font(.title2)
                .fontWeight(.bold)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.featuredWallpapers) { wallpaper in
                        FeaturedWallpaperCard(wallpaper: wallpaper)
                            .onTapGesture {
                                selectedWallpaper = wallpaper
                            }
                    }
                }
            }
        }
    }
    
    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Categories")
                .font(.title2)
                .fontWeight(.bold)
            
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(viewModel.categories, id: \.self) { category in
                        CategoryButton(
                            category: category,
                            isSelected: viewModel.selectedCategory == category
                        ) {
                            withAnimation {
                                if viewModel.selectedCategory == category {
                                    viewModel.selectedCategory = nil
                                } else {
                                    viewModel.selectedCategory = category
                                }
                            }
                        }
                    }
                }
            }
        }
    }
    
    private var wallpapersGrid: some View {
        let wallpapers = viewModel.filteredWallpapers
        
        return Group {
            if wallpapers.isEmpty {
                emptyStateView
            } else {
                LazyVGrid(columns: [
                    GridItem(.flexible(), spacing: 12),
                    GridItem(.flexible(), spacing: 12)
                ], spacing: 12) {
                    ForEach(wallpapers) { wallpaper in
                        WallpaperCard(wallpaper: wallpaper)
                            .onTapGesture {
                                selectedWallpaper = wallpaper
                            }
                    }
                }
            }
        }
    }
    
    private var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "photo.on.rectangle.angled")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("No Wallpapers Yet")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Generate your first wallpaper!")
                .font(.body)
                .foregroundColor(.secondary)
            
            Button {
                viewModel.showGenerator = true
            } label: {
                Text("Generate Now")
                    .font(.headline)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(Color.accentColor)
                    .foregroundColor(.white)
                    .cornerRadius(10)
            }
        }
        .padding(.vertical, 40)
    }
}

// MARK: - Featured Card

struct FeaturedWallpaperCard: View {
    let wallpaper: Wallpaper
    
    var body: some View {
        AsyncImage(url: URL(string: wallpaper.thumbnailURL)) { phase in
            switch phase {
            case .empty:
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 280, height: 160)
                    .overlay {
                        ProgressView()
                    }
            case .success(let image):
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
                    .frame(width: 280, height: 160)
                    .clipped()
                    .cornerRadius(12)
            case .failure:
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color.gray.opacity(0.2))
                    .frame(width: 280, height: 160)
                    .overlay {
                        Image(systemName: "exclamationmark.triangle")
                            .foregroundColor(.secondary)
                    }
            @unknown default:
                EmptyView()
            }
        }
        .frame(width: 280, height: 160)
        .cornerRadius(12)
    }
}

// MARK: - Category Button

struct CategoryButton: View {
    let category: WallpaperCategory
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 6) {
                Image(systemName: category.icon)
                Text(category.displayName)
            }
            .font(.subheadline)
            .padding(.horizontal, 14)
            .padding(.vertical, 8)
            .background(isSelected ? Color.accentColor : Color.secondary.opacity(0.1))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(20)
        }
    }
}

#Preview {
    HomeView()
}
