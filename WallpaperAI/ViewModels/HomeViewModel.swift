import Foundation
import SwiftUI

/// ViewModel для главного экрана
@MainActor
class HomeViewModel: ObservableObject {
    @Published var wallpapers: [Wallpaper] = []
    @Published var featuredWallpapers: [Wallpaper] = []
    @Published var selectedCategory: WallpaperCategory?
    @Published var searchText = ""
    @Published var isLoading = false
    @Published var error: Error?
    
    @Published var showPaywall = false
    @Published var showGenerator = false
    
    private let storageService = StorageService.shared
    private let quotaService = QuotaService.shared
    
    init() {
        loadWallpapers()
    }
    
    // MARK: - Data Loading
    
    func loadWallpapers() async {
        isLoading = true
        error = nil
        
        defer { isLoading = false }
        
        // Загружаем из истории генераций и сохраненных обоев
        let generatedWallpapers = GenerationService.shared.jobHistory
            .filter { $0.isSuccessful }
            .map { job in
                Wallpaper(
                    userId: job.userId,
                    prompt: job.prompt,
                    style: job.style,
                    type: job.isAnimated ? .animated : .static,
                    thumbnailURL: job.thumbnailURL ?? "",
                    fullURL: job.resultURL,
                    aspectRatio: job.aspectRatio,
                    isAnimated: job.isAnimated
                )
            }
        
        let savedWallpapers = storageService.savedWallpapers
        
        // Объединяем и удаляем дубликаты
        var allWallpapers = generatedWallpapers + savedWallpapers
        allWallpapers = allWallpapers.removingDuplicates { $0.id }
        
        wallpapers = allWallpapers
        featuredWallpapers = Array(allWallpapers.prefix(10))
    }
    
    func refresh() async {
        await loadWallpapers()
    }
    
    // MARK: - Filtering
    
    var filteredWallpapers: [Wallpaper] {
        var result = wallpapers
        
        if let category = selectedCategory {
            result = result.filter { $0.style.category == category }
        }
        
        if !searchText.isEmpty {
            result = result.filter { wallpaper in
                wallpaper.prompt?.localizedCaseInsensitiveContains(searchText) ?? false ||
                wallpaper.title?.localizedCaseInsensitiveContains(searchText) ?? false ||
                wallpaper.style.name.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return result
    }
    
    var categories: [WallpaperCategory] {
        WallpaperCategory.allCases
    }
    
    // MARK: - Actions
    
    func selectWallpaper(_ wallpaper: Wallpaper) {
        // Переход к детальному экрану
    }
    
    func toggleFavorite(_ wallpaper: Wallpaper) {
        storageService.toggleFavorite(wallpaper)
    }
    
    func deleteWallpaper(_ wallpaper: Wallpaper) {
        storageService.removeFromSaved(wallpaper)
        wallpapers.removeAll { $0.id == wallpaper.id }
    }
    
    // MARK: - Quick Actions
    
    func startQuickGeneration() {
        let (canGenerate, _) = quotaService.checkCanGenerate()
        if canGenerate {
            showGenerator = true
        } else {
            showPaywall = true
        }
    }
}

// MARK: - Array Extension

extension Array {
    func removingDuplicates(by key: (Element) -> some Hashable) -> [Element] {
        var seen = Set<some Hashable>()
        return filter { element in
            let keyValue = key(element)
            if seen.contains(keyValue) {
                return false
            }
            seen.insert(keyValue)
            return true
        }
    }
}
