import Foundation
import SwiftUI

/// ViewModel для экрана генератора
@MainActor
class GeneratorViewModel: ObservableObject {
    @Published var prompt = ""
    @Published var selectedStyle: WallpaperStyle = .realistic
    @Published var selectedAspectRatio: AspectRatio = .portrait
    @Published var selectedQuality: GenerationQuality = .standard
    @Published var isAnimated = false
    
    @Published var isGenerating = false
    @Published var progress: Double = 0.0
    @Published var currentJob: GenerationJob?
    @Published var error: Error?
    
    @Published var showPaywall = false
    @Published var showResult = false
    
    private let generationService = GenerationService.shared
    private let quotaService = QuotaService.shared
    private let storageService = StorageService.shared
    
    // MARK: - Computed Properties
    
    var canGenerate: Bool {
        !prompt.isEmpty && prompt.count >= 3
    }
    
    var quotaInfo: (canGenerate: Bool, message: String) {
        quotaService.checkCanGenerate()
    }
    
    var promptPlaceholder: String {
        if selectedStyle.previewPrompts.isEmpty {
            return "Describe your wallpaper..."
        }
        return selectedStyle.previewPrompts.randomElement() ?? "Describe your wallpaper..."
    }
    
    // MARK: - Styles
    
    var styles: [WallpaperStyle] {
        WallpaperStyle.allStyles
    }
    
    var stylesByCategory: [WallpaperCategory: [WallpaperStyle]] {
        Dictionary(grouping: styles) { $0.category }
    }
    
    // MARK: - Generation
    
    func generate() async {
        guard canGenerate else { return }
        
        let (canGenerate, _) = quotaService.checkCanGenerate()
        if !canGenerate {
            showPaywall = true
            return
        }
        
        isGenerating = true
        progress = 0.0
        error = nil
        
        do {
            let job = try await generationService.generateWallpaper(
                prompt: prompt,
                style: selectedStyle,
                aspectRatio: selectedAspectRatio,
                quality: selectedQuality,
                isAnimated: isAnimated
            )
            
            currentJob = job
            showResult = true
            
        } catch let generationError as GenerationError {
            error = generationError
            if case .quotaExceeded = generationError {
                showPaywall = true
            }
        } catch {
            self.error = error
        }
        
        isGenerating = false
    }
    
    func cancel() {
        generationService.cancelGeneration()
        isGenerating = false
        progress = 0.0
    }
    
    // MARK: - Result Actions
    
    func saveToPhotos() async {
        guard let job = currentJob,
              let url = job.resultURL else { return }
        
        do {
            try await storageService.saveToPhotos(imageURL: url)
        } catch {
            self.error = error
        }
    }
    
    func addToFavorites() {
        guard let job = currentJob else { return }
        
        let wallpaper = Wallpaper(
            userId: job.userId,
            prompt: job.prompt,
            style: job.style,
            type: job.isAnimated ? .animated : .static,
            thumbnailURL: job.thumbnailURL ?? "",
            fullURL: job.resultURL,
            aspectRatio: job.aspectRatio,
            isAnimated: job.isAnimated,
            isFavorite: true
        )
        
        storageService.addToSaved(wallpaper)
    }
    
    func getInstructions() -> String {
        guard let job = currentJob else { return "" }
        
        let wallpaper = Wallpaper(
            prompt: job.prompt,
            style: job.style,
            type: job.isAnimated ? .animated : .static,
            thumbnailURL: job.thumbnailURL ?? ""
        )
        
        return storageService.getInstallInstructions(for: wallpaper)
    }
    
    // MARK: - Reset
    
    func reset() {
        prompt = ""
        selectedStyle = .realistic
        selectedAspectRatio = .portrait
        selectedQuality = .standard
        isAnimated = false
        currentJob = nil
        showResult = false
        error = nil
    }
}
