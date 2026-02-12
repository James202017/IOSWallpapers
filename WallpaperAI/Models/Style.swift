import Foundation

/// Стиль обоев для генерации
struct WallpaperStyle: Identifiable, Codable, Equatable, Hashable {
    let id: String
    let name: String
    let description: String
    let icon: String
    let category: WallpaperCategory
    let previewPrompts: [String]
    let isPremium: Bool
    let keywords: [String]
    let negativeKeywords: [String]
    let strength: Double // Strength for image-to-image (0-1)
    
    init(
        id: String,
        name: String,
        description: String,
        icon: String,
        category: WallpaperCategory = .abstract,
        previewPrompts: [String] = [],
        isPremium: Bool = false,
        keywords: [String] = [],
        negativeKeywords: [String] = [],
        strength: Double = 0.5
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.icon = icon
        self.category = category
        self.previewPrompts = previewPrompts
        self.isPremium = isPremium
        self.keywords = keywords
        self.negativeKeywords = negativeKeywords
        self.strength = strength
    }
    
    // MARK: - Predefined Styles
    
    static let allStyles: [WallpaperStyle] = [
        .realistic,
        .anime,
        .oilPainting,
        .watercolor,
        .cyberpunk,
        .minimalist,
        .fantasy,
        .abstract,
        .photographic,
        .3DRender,
        .digitalArt,
        .vaporwave,
        .steampunk,
        .gothic,
        .surreal
    ]
    
    static let realistic = WallpaperStyle(
        id: "realistic",
        name: "Realistic",
        description: "Photorealistic wallpapers",
        icon: "camera.fill",
        category: .nature,
        previewPrompts: ["realistic landscape", "photorealistic city", "nature photography"],
        keywords: ["photorealistic", "realistic", "high detail", "8k", "professional photography"],
        negativeKeywords: ["cartoon", "anime", "illustration", "drawing", "painting"],
        strength: 0.3
    )
    
    static let anime = WallpaperStyle(
        id: "anime",
        name: "Anime",
        description: "Japanese anime style",
        icon: "figure.anime",
        category: .artistic,
        previewPrompts: ["anime landscape", "anime character", "anime city"],
        keywords: ["anime", "manga style", "anime art", "japanese animation"],
        negativeKeywords: ["realistic", "photorealistic", "3d render", "oil painting"],
        strength: 0.4
    )
    
    static let oilPainting = WallpaperStyle(
        id: "oil_painting",
        name: "Oil Painting",
        description: "Classic oil painting style",
        icon: "paintbrush.fill",
        category: .artistic,
        previewPrompts: ["oil painting landscape", "classical painting", "impressionist style"],
        keywords: ["oil painting", "impasto", "classical art", "brushstrokes", "canvas texture"],
        negativeKeywords: ["digital", "3d", "photorealistic", "clean lines"],
        strength: 0.6
    )
    
    static let watercolor = WallpaperStyle(
        id: "watercolor",
        name: "Watercolor",
        description: "Soft watercolor paintings",
        icon: "paintpalette.fill",
        category: .artistic,
        previewPrompts: ["watercolor landscape", "watercolor flowers", "soft watercolor art"],
        keywords: ["watercolor", "watercolour", "soft edges", "bleeding colors", "paper texture"],
        negativeKeywords: ["sharp", "digital", "3d render", "vector"],
        strength: 0.5
    )
    
    static let cyberpunk = WallpaperStyle(
        id: "cyberpunk",
        name: "Cyberpunk",
        description: "Futuristic neon aesthetic",
        icon: "bolt.fill",
        category: .neon,
        previewPrompts: ["cyberpunk city", "neon lights", "future tech"],
        keywords: ["cyberpunk", "neon", "futuristic", "sci-fi", "holographic", "digital"],
        negativeKeywords: ["natural", "calm", "peaceful", "vintage", "antique"],
        strength: 0.4
    )
    
    static let minimalist = WallpaperStyle(
        id: "minimalist",
        name: "Minimalist",
        description: "Clean and simple designs",
        icon: "square.fill",
        category: .minimal,
        previewPrompts: ["minimalist design", "simple geometry", "clean lines"],
        keywords: ["minimalist", "minimal", "simple", "clean", "modern", "geometric"],
        negativeKeywords: ["complex", "detailed", " cluttered", "ornate", "busy"],
        strength: 0.5
    )
    
    static let fantasy = WallpaperStyle(
        id: "fantasy",
        name: "Fantasy",
        description: "Magical and mystical themes",
        icon: "star.fill",
        category: .fantasy,
        previewPrompts: ["fantasy landscape", "magical forest", "dragon"],
        keywords: ["fantasy", "magical", "mystical", "enchanted", "dreamlike", "mythical"],
        negativeKeywords: ["realistic", "modern", "urban", "technology"],
        strength: 0.5
    )
    
    static let abstract = WallpaperStyle(
        id: "abstract",
        name: "Abstract",
        description: "Non-representational art",
        icon: "waveform.path.ecg",
        category: .abstract,
        previewPrompts: ["abstract art", "geometric shapes", "abstract patterns"],
        keywords: ["abstract", "artistic", "creative", "expressive", "non-representational"],
        negativeKeywords: ["realistic", "photographic", "literal"],
        strength: 0.6
    )
    
    static let photographic = WallpaperStyle(
        id: "photographic",
        name: "Photographic",
        description: "High-quality photos",
        icon: "photo.fill",
        category: .nature,
        previewPrompts: ["professional photo", "high resolution", "beautiful scenery"],
        keywords: ["photographic", "professional photo", "high resolution", "camera quality"],
        negativeKeywords: ["illustration", "drawing", "cartoon", "3d render"],
        strength: 0.2
    )
    
    static let `3DRender` = WallpaperStyle(
        id: "3d_render",
        name: "3D Render",
        description: "3D rendered graphics",
        icon: "cube.fill",
        category: .abstract,
        previewPrompts: ["3d render", "cgi", "3d artwork"],
        keywords: ["3d render", "cgi", "3d artwork", "blender", "octane render"],
        negativeKeywords: ["photograph", "hand-drawn", "anime", "sketch"],
        strength: 0.4
    )
    
    static let digitalArt = WallpaperStyle(
        id: "digital_art",
        name: "Digital Art",
        description: "Modern digital artwork",
        icon: "ipad.fill",
        category: .artistic,
        previewPrompts: ["digital artwork", "digital painting", "concept art"],
        keywords: ["digital art", "digital painting", "concept art", "digital illustration"],
        negativeKeywords: ["photograph", "traditional media", "oil painting", "watercolor"],
        strength: 0.4
    )
    
    static let vaporwave = WallpaperStyle(
        id: "vaporwave",
        name: "Vaporwave",
        description: "Retro-futuristic aesthetic",
        icon: "sun.max.fill",
        category: .neon,
        previewPrompts: ["vaporwave art", "retrowave", "synthwave"],
        keywords: ["vaporwave", "synthwave", "retrowave", "retro-futuristic", "aesthetic"],
        negativeKeywords: ["modern", "minimalist", "black and white"],
        strength: 0.5
    )
    
    static let steampunk = WallpaperStyle(
        id: "steampunk",
        name: "Steampunk",
        description: "Victorian industrial aesthetic",
        icon: "gearshape.fill",
        category: .artistic,
        previewPrompts: ["steampunk city", "gears", "victorian"],
        keywords: ["steampunk", "victorian", "gears", "industrial", "brass", "clockwork"],
        negativeKeywords: ["modern", "futuristic", "digital", "clean"],
        strength: 0.5
    )
    
    static let gothic = WallpaperStyle(
        id: "gothic",
        name: "Gothic",
        description: "Dark gothic atmosphere",
        icon: "moon.fill",
        category: .artistic,
        previewPrompts: ["gothic architecture", "dark fantasy", "gothic art"],
        keywords: ["gothic", "dark", "gothic architecture", "medieval", "mysterious"],
        negativeKeywords: ["bright", "cheerful", "modern", "pastel"],
        strength: 0.5
    )
    
    static let surreal = WallpaperStyle(
        id: "surreal",
        name: "Surreal",
        description: "Dreamlike surreal scenes",
        icon: "cloud.moon.fill",
        category: .fantasy,
        previewPrompts: ["surreal art", "dreamlike", "impossible scene"],
        keywords: ["surreal", "dreamlike", "surrealist", "impossible", "dali", "magical realism"],
        negativeKeywords: ["realistic", "normal", "everyday", "ordinary"],
        strength: 0.6
    )
}
