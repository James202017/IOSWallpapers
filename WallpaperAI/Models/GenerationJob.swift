import Foundation

/// Задача генерации обоев
struct GenerationJob: Identifiable, Codable, Equatable {
    let id: String
    let userId: String
    let prompt: String
    let style: WallpaperStyle
    var status: GenerationStatus
    let createdAt: Date
    var startedAt: Date?
    var completedAt: Date?
    var resultURL: String?
    var thumbnailURL: String?
    var previewURL: String?
    var errorMessage: String?
    var generationTimeSeconds: Double?
    var isAnimated: Bool
    var isLivePhoto: Bool
    
    init(
        id: String = UUID().uuidString,
        userId: String,
        prompt: String,
        style: WallpaperStyle,
        status: GenerationStatus = .pending,
        createdAt: Date = Date(),
        startedAt: Date? = nil,
        completedAt: Date? = nil,
        resultURL: String? = nil,
        thumbnailURL: String? = nil,
        previewURL: String? = nil,
        errorMessage: String? = nil,
        generationTimeSeconds: Double? = nil,
        isAnimated: Bool = false,
        isLivePhoto: Bool = false
    ) {
        self.id = id
        self.userId = userId
        self.prompt = prompt
        self.style = style
        self.status = status
        self.createdAt = createdAt
        self.startedAt = startedAt
        self.completedAt = completedAt
        self.resultURL = resultURL
        self.thumbnailURL = thumbnailURL
        self.previewURL = previewURL
        self.errorMessage = errorMessage
        self.generationTimeSeconds = generationTimeSeconds
        self.isAnimated = isAnimated
        self.isLivePhoto = isLivePhoto
    }
    
    var isComplete: Bool {
        status == .completed || status == .failed
    }
    
    var isSuccessful: Bool {
        status == .completed && resultURL != nil
    }
}

/// Статус генерации
enum GenerationStatus: String, Codable, CaseIterable {
    case pending
    case queued
    case processing
    case completed
    case failed
    case cancelled
    
    var displayName: String {
        switch self {
        case .pending: return "Pending"
        case .queued: return "In queue"
        case .processing: return "Processing"
        case .completed: return "Completed"
        case .failed: return "Failed"
        case .cancelled: return "Cancelled"
        }
    }
    
    var isActive: Bool {
        switch self {
        case .pending, .queued, .processing:
            return true
        default:
            return false
        }
    }
}

/// Параметры генерации
struct GenerationParams: Equatable {
    let prompt: String
    let style: WallpaperStyle
    let aspectRatio: AspectRatio
    let colorScheme: ColorScheme?
    let keywords: [String]?
    let negativePrompt: String?
    let quality: GenerationQuality
    
    init(
        prompt: String,
        style: WallpaperStyle,
        aspectRatio: AspectRatio = .portrait,
        colorScheme: ColorScheme? = nil,
        keywords: [String]? = nil,
        negativePrompt: String? = nil,
        quality: GenerationQuality = .standard
    ) {
        self.prompt = prompt
        self.style = style
        self.aspectRatio = aspectRatio
        self.colorScheme = colorScheme
        self.keywords = keywords
        self.negativePrompt = negativePrompt
        self.quality = quality
    }
}

/// Соотношение сторон
enum AspectRatio: String, Codable, CaseIterable {
    case portrait // 9:16 для iPhone
    case landscape // 16:9
    case square // 1:1
    
    var displayName: String {
        switch self {
        case .portrait: return "Portrait (9:16)"
        case .landscape: return "Landscape (16:9)"
        case .square: return "Square (1:1)"
        }
    }
    
    var dimensions: (width: Int, height: Int) {
        switch self {
        case .portrait: return (1080, 1920)
        case .landscape: return (1920, 1080)
        case .square: return (1080, 1080)
        }
    }
}

/// Качество генерации
enum GenerationQuality: String, Codable, CaseIterable {
    case standard
    case high
    case ultra
    
    var displayName: String {
        switch self {
        case .standard: return "Standard"
        case .high: return "High Quality"
        case .ultra: return "Ultra (4K)"
        }
    }
    
    var scale: Int {
        switch self {
        case .standard: return 1
        case .high: return 2
        case .ultra: return 4
        }
    }
}

/// Цветовая схема
enum ColorScheme: String, Codable, CaseIterable {
    case vibrant
    case pastel
    case dark
    case neon
    case monochrome
    case warm
    case cool
    
    var displayName: String {
        switch self {
        case .vibrant: return "Vibrant"
        case .pastel: return "Pastel"
        case .dark: return "Dark"
        case .neon: return "Neon"
        case .monochrome: return "Monochrome"
        case .warm: return "Warm"
        case .cool: return "Cool"
        }
    }
}
