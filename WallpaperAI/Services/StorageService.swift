import Foundation
import UIKit
import PhotosUI

/// Сервис хранения и экспорта обоев
@MainActor
class StorageService: ObservableObject {
    static let shared = StorageService()
    
    @Published private(set) var savedWallpapers: [Wallpaper] = []
    @Published private(set) var favorites: [Wallpaper] = []
    @Published private(set) var isSaving = false
    
    private let userDefaults = UserDefaults.standard
    private let savedKey = "saved_wallpapers"
    private let favoritesKey = "favorites"
    
    private init() {
        loadSavedWallpapers()
        loadFavorites()
    }
    
    // MARK: - Save to Photos
    
    func saveToPhotos(imageURL: String) async throws {
        guard let url = URL(string: imageURL) else {
            throw StorageError.invalidURL
        }
        
        isSaving = true
        defer { isSaving = false }
        
        do {
            // Загружаем данные изображения
            let (data, _) = try await URLSession.shared.data(from: url)
            guard let image = UIImage(data: data) else {
                throw StorageError.invalidImageData
            }
            
            // Сохраняем в Photos
            try await PHPhotoLibrary.shared().performChanges {
                PHAssetChangeRequest.creationRequestForAsset(from: image)
            }
        } catch {
            throw StorageError.saveFailed(error.localizedDescription)
        }
    }
    
    func saveLivePhoto(videoURL: String, imageURL: String) async throws {
        // Для Live Photo требуется специальная обработка
        // В реальности это будет более сложная логика с использованием PhotosUI
        guard let videoURL = URL(string: videoURL),
              let imageURL = URL(string: imageURL) else {
            throw StorageError.invalidURL
        }
        
        isSaving = true
        defer { isSaving = false }
        
        // TODO: Реализовать сохранение Live Photo
        // Использовать PhotosUI для сохранения Live Photo resources
        throw StorageError.livePhotoNotSupported
    }
    
    // MARK: - Local Storage
    
    func addToSaved(_ wallpaper: Wallpaper) {
        if !savedWallpapers.contains(where: { $0.id == wallpaper.id }) {
            savedWallpapers.append(wallpaper)
            saveSavedWallpapers()
        }
    }
    
    func removeFromSaved(_ wallpaper: Wallpaper) {
        savedWallpapers.removeAll { $0.id == wallpaper.id }
        saveSavedWallpapers()
    }
    
    func isSaved(_ wallpaper: Wallpaper) -> Bool {
        savedWallpapers.contains { $0.id == wallpaper.id }
    }
    
    // MARK: - Favorites
    
    func toggleFavorite(_ wallpaper: Wallpaper) {
        if favorites.contains(where: { $0.id == wallpaper.id }) {
            favorites.removeAll { $0.id == wallpaper.id }
        } else {
            favorites.append(wallpaper)
        }
        saveFavorites()
    }
    
    func isFavorite(_ wallpaper: Wallpaper) -> Bool {
        favorites.contains { $0.id == wallpaper.id }
    }
    
    // MARK: - Export Instructions
    
    func getInstallInstructions(for wallpaper: Wallpaper) -> String {
        let osVersion = ProcessInfo.processInfo.operatingSystemVersion
        
        if osVersion.majorVersion >= 17 {
            return """
            How to set up Live Photo wallpaper (iOS 17+):
            
            1. Open the Photos app
            2. Find your Live Photo
            3. Tap the Share button
            4. Select "Use as Wallpaper"
            5. Adjust the position if needed
            6. Tap "Set"
            7. Choose "Set Lock Screen" or "Set Both"
            """
        } else if osVersion.majorVersion >= 16 {
            return """
            Note: iOS 16 has limited Live Photo support on Lock Screen.
            
            To use as wallpaper:
            
            1. Open the Photos app
            2. Find your image
            3. Tap the Share button
            4. Select "Use as Wallpaper"
            5. Choose "Move and Scale" if needed
            6. Tap "Set"
            """
        } else {
            return """
            How to set up wallpaper (iOS 15):
            
            1. Open Settings
            2. Go to Wallpaper
            3. Tap "Choose a New Wallpaper"
            4. Select your image from Photos
            5. Tap "Set"
            6. Choose "Set Lock Screen", "Set Home Screen" or "Set Both"
            """
        }
    }
    
    // MARK: - Private Methods
    
    private func loadSavedWallpapers() {
        guard let data = userDefaults.data(forKey: savedKey),
              let wallpapers = try? JSONDecoder().decode([Wallpaper].self, from: data) else {
            return
        }
        savedWallpapers = wallpapers
    }
    
    private func saveSavedWallpapers() {
        if let data = try? JSONEncoder().encode(savedWallpapers) {
            userDefaults.set(data, forKey: savedKey)
        }
    }
    
    private func loadFavorites() {
        guard let data = userDefaults.data(forKey: favoritesKey),
              let wallpapers = try? JSONDecoder().decode([Wallpaper].self, from: data) else {
            return
        }
        favorites = wallpapers
    }
    
    private func saveFavorites() {
        if let data = try? JSONEncoder().encode(favorites) {
            userDefaults.set(data, forKey: favoritesKey)
        }
    }
}

// MARK: - Storage Error

enum StorageError: LocalizedError {
    case invalidURL
    case invalidImageData
    case saveFailed(String)
    case livePhotoNotSupported
    case permissionDenied
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid image URL"
        case .invalidImageData:
            return "Invalid image data"
        case .saveFailed(let message):
            return "Failed to save: \(message)"
        case .livePhotoNotSupported:
            return "Live Photo saving is not supported yet"
        case .permissionDenied:
            return "Photo library access denied"
        }
    }
}
