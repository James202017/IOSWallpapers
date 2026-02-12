import Foundation

/// Модель обоев
struct Wallpaper: Identifiable, Codable, Equatable {
    let id: String
    let userId: String?
    let title: String?
    let prompt: String?
    let style: WallpaperStyle
    let type: WallpaperType
    let thumbnailURL: String
    let fullURL: String?
    let livePhotoURL: String?
    let videoURL: String?
    let aspectRatio: AspectRatio
    let resolution: Resolution?
    let tags: [String]
    let isPremium: Bool
    let likesCount: Int
    let downloadsCount: Int
    let createdAt: Date
    let isFavorite: Bool
    
    init(
        id: String = UUID().uuidString,
        userId: String? = nil,
        title: String? = nil,
        prompt: String? = nil,
        style: WallpaperStyle,
        type: WallpaperType = .static,
        thumbnailURL: String,
        fullURL: String? = nil,
        livePhotoURL: String? = nil,
        videoURL: String? = nil,
        aspectRatio: AspectRatio = .portrait,
        resolution: Resolution? = nil,
        tags: [String] = [],
        isPremium: Bool = false,
        likesCount: Int = 0,
        downloadsCount: Int = 0,
        createdAt: Date = Date(),
        isFavorite: Bool = false
    ) {
        self.id = id
        self.userId = userId
        self.title = title
        self.prompt = prompt
        self.style = style
        self.type = type
        self.thumbnailURL = thumbnailURL
        self.fullURL = fullURL
        self.livePhotoURL = livePhotoURL
        self.videoURL = videoURL
        self.aspectRatio = aspectRatio
        self.resolution = resolution
        self.tags = tags
        self.isPremium = isPremium
        self.likesCount = likesCount
        self.downloadsCount = downloadsCount
        self.createdAt = createdAt
        self.isFavorite = isFavorite
    }
    
    var isAnimated: Bool {
        type == .animated || type == .livePhoto
    }
    
    var supportsLivePhoto: Bool {
        livePhotoURL != nil && type == .livePhoto
    }
}

/// Тип обоев
enum WallpaperType: String, Codable, CaseIterable {
    case static
    case animated
    case livePhoto
    
    var displayName: String {
        switch self {
        case .static: return "Static"
        case .animated: return "Animated"
        case .livePhoto: return "Live Photo"
        }
    }
    
    var description: String {
        switch self {
        case .static: return "Static wallpaper"
        case .animated: return "Animated preview (set as video wallpaper)"
        case .livePhoto: return "Live Photo - works on iOS 17+"
        }
    }
}

/// Разрешение обоев
struct Resolution: Codable, Equatable {
    let width: Int
    let height: Int
    
    var description: String {
        "\(width)×\(height)"
    }
    
    var is4K: Bool {
        width >= 3840 || height >= 2160
    }
}

/// Категория обоев
enum WallpaperCategory: String, Codable, CaseIterable {
    case abstract
    case nature
    case architecture
    case animals
    case space
    case minimal
    case neon
    case gradient
    case seasonal
    case artistic
    case fantasy
    case textures
    
    var displayName: String {
        switch self {
        case .abstract: return "Abstract"
        case .nature: return "Nature"
        case .architecture: return "Architecture"
        case .animals: return "Animals"
        case .space: return "Space"
        case .minimal: return "Minimal"
        case .neon: return "Neon"
        case .gradient: return "Gradient"
        case .seasonal: return "Seasonal"
        case .artistic: return "Artistic"
        case .fantasy: return "Fantasy"
        case .textures: return "Textures"
        }
    }
    
    var icon: String {
        switch self {
        case .abstract: return "paintpalette.fill"
        case .nature: return "leaf.fill"
        case .architecture: return "building.2.fill"
        case .animals: return "pawprint.fill"
        case .space: return "sparkles"
        case .minimal: return "square.fill"
        case .neon: return "lightbulb.fill"
        case .gradient: return "paintgradient"
        case .seasonal: return "snowflake"
        case .artistic: return "paintbrush.fill"
        case .fantasy: return "star.fill"
        case .textures: return "square.grid.2x2.fill"
        }
    }
    
    var keywords: [String] {
        switch self {
        case .abstract: return ["abstract", "geometric", "shapes", "patterns"]
        case .nature: return ["nature", "landscape", "mountains", "ocean"]
        case .architecture: return ["architecture", "buildings", "city", "urban"]
        case .animals: return ["animals", "wildlife", "pets"]
        case .space: return ["space", "galaxy", "stars", "cosmos"]
        case .minimal: return ["minimal", "simple", "clean", "minimalist"]
        case .neon: return ["neon", "cyberpunk", "glow", "lights"]
        case .gradient: return ["gradient", "colorful", "blend"]
        case .seasonal: return ["season", "spring", "summer", "autumn", "winter"]
        case .artistic: return ["art", "painting", "artistic", "creative"]
        case .fantasy: return ["fantasy", "magic", "dream", "mythical"]
        case .textures: return ["texture", "material", "surface"]
        }
    }
}
