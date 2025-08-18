import Foundation
import CoreLocation
import FirebaseFirestore

/**
 * ExploreDAO Data Models
 * 
 * Core data structures that represent the business entities
 * in the ExploreDAO ecosystem. These models define the structure
 * for locations, NFTs, users, and other app data.
 * 
 * Key Models:
 * - Location: Physical places discovered by users
 * - NFT: Digital assets generated from locations
 * - User: App user profiles and preferences
 * - Device: Bluetooth devices for communication
 * - Transaction: Blockchain transaction records
 * 
 * Features:
 * - Codable conformance for JSON serialization
 * - Firestore integration for cloud storage
 * - Computed properties for derived data
 * - Validation and data integrity checks
 * 
 * Founded: January 8th, 2022
 * Version: 1.0.0
 * 
 * @author ExploreDAO Team
 * @since January 2022
 */

// MARK: - Location Model

/**
 * Represents a physical location discovered by users
 * Each location can generate unique NFTs based on its
 * characteristics and the user's discovery experience.
 */
struct Location: Identifiable, Codable, Hashable {
    
    /// Unique identifier for the location
    let id: String
    
    /// Human-readable name of the location
    let name: String
    
    /// Detailed description of the location
    let description: String
    
    /// Geographic coordinates (latitude)
    let latitude: Double
    
    /// Geographic coordinates (longitude)
    let longitude: Double
    
    /// Human-readable address
    let address: String
    
    /// Location category for organization
    let category: LocationCategory
    
    /// Rarity level affecting NFT value
    let rarity: RarityLevel
    
    /// When the location was discovered
    let discoveredAt: Date
    
    /// URL to location image
    let imageURL: String?
    
    /// User who discovered the location
    let discoveredBy: String
    
    /// Additional metadata and attributes
    let attributes: [String: String]
    
    /// Computed property for CoreLocation coordinate
    var coordinate: CLLocationCoordinate2D {
        CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
    }
    
    /// Computed property for distance from current location
    var distance: Double?
    
    /**
     * Initialize a new location
     * 
     * - Parameter id: Unique identifier
     * - Parameter name: Location name
     * - Parameter description: Location description
     * - Parameter latitude: Geographic latitude
     * - Parameter longitude: Geographic longitude
     * - Parameter address: Human-readable address
     * - Parameter category: Location category
     * - Parameter rarity: Rarity level
     * - Parameter discoveredAt: Discovery timestamp
     * - Parameter imageURL: Optional image URL
     * - Parameter discoveredBy: User who discovered it
     * - Parameter attributes: Additional metadata
     */
    init(
        id: String = UUID().uuidString,
        name: String,
        description: String,
        latitude: Double,
        longitude: Double,
        address: String,
        category: LocationCategory = .unknown,
        rarity: RarityLevel = .common,
        discoveredAt: Date = Date(),
        imageURL: String? = nil,
        discoveredBy: String,
        attributes: [String: String] = [:]
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.latitude = latitude
        self.longitude = longitude
        self.address = address
        self.category = category
        self.rarity = rarity
        self.discoveredAt = discoveredAt
        self.imageURL = imageURL
        self.discoveredBy = discoveredBy
        self.attributes = attributes
    }
    
    // MARK: - Codable Implementation
    
    enum CodingKeys: String, CodingKey {
        case id, name, description, latitude, longitude, address
        case category, rarity, discoveredAt, imageURL, discoveredBy, attributes
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        description = try container.decode(String.self, forKey: .description)
        latitude = try container.decode(Double.self, forKey: .latitude)
        longitude = try container.decode(Double.self, forKey: .longitude)
        address = try container.decode(String.self, forKey: .address)
        category = try container.decode(LocationCategory.self, forKey: .category)
        rarity = try container.decode(RarityLevel.self, forKey: .rarity)
        discoveredAt = try container.decode(Date.self, forKey: .discoveredAt)
        imageURL = try container.decodeIfPresent(String.self, forKey: .imageURL)
        discoveredBy = try container.decode(String.self, forKey: .discoveredBy)
        attributes = try container.decode([String: String].self, forKey: .attributes)
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(description, forKey: .description)
        try container.encode(latitude, forKey: .latitude)
        try container.encode(longitude, forKey: .longitude)
        try container.encode(address, forKey: .address)
        try container.encode(category, forKey: .category)
        try container.encode(rarity, forKey: .rarity)
        try container.encode(discoveredAt, forKey: .discoveredAt)
        try container.encodeIfPresent(imageURL, forKey: .imageURL)
        try container.encode(discoveredBy, forKey: .discoveredBy)
        try container.encode(attributes, forKey: .attributes)
    }
}

// MARK: - Location Enums

/**
 * Categories for organizing discovered locations
 * Helps users filter and search through their discoveries
 */
enum LocationCategory: String, CaseIterable, Codable {
    case landmark = "Landmark"
    case restaurant = "Restaurant"
    case park = "Park"
    case museum = "Museum"
    case historical = "Historical"
    case natural = "Natural"
    case urban = "Urban"
    case rural = "Rural"
    case unknown = "Unknown"
    
    /// Display name for UI
    var displayName: String { rawValue }
    
    /// Icon name for UI representation
    var iconName: String {
        switch self {
        case .landmark: return "building.2"
        case .restaurant: return "fork.knife"
        case .park: return "leaf"
        case .museum: return "building.columns"
        case .historical: return "clock.arrow.circlepath"
        case .natural: return "mountain.2"
        case .urban: return "building"
        case .rural: return "tree"
        case .unknown: return "questionmark.circle"
        }
    }
}

/**
 * Rarity levels that affect NFT value and desirability
 * Based on location characteristics and discovery conditions
 */
enum RarityLevel: String, CaseIterable, Codable, Comparable {
    case common = "Common"
    case uncommon = "Uncommon"
    case rare = "Rare"
    case epic = "Epic"
    case legendary = "Legendary"
    
    /// Display name for UI
    var displayName: String { rawValue }
    
    /// Color for UI representation
    var color: String {
        switch self {
        case .common: return "gray"
        case .uncommon: return "green"
        case .rare: return "blue"
        case .epic: return "purple"
        case .legendary: return "gold"
        }
    }
    
    /// Rarity multiplier for NFT value
    var multiplier: Double {
        switch self {
        case .common: return 1.0
        case .uncommon: return 2.0
        case .rare: return 5.0
        case .epic: return 10.0
        case .legendary: return 25.0
        }
    }
    
    /// Comparable implementation for sorting
    static func < (lhs: RarityLevel, rhs: RarityLevel) -> Bool {
        let order: [RarityLevel] = [.common, .uncommon, .rare, .epic, .legendary]
        guard let lhsIndex = order.firstIndex(of: lhs),
              let rhsIndex = order.firstIndex(of: rhs) else {
            return false
        }
        return lhsIndex < rhsIndex
    }
}

// MARK: - NFT Model

/**
 * Represents a digital asset (NFT) generated from a location discovery
 * Each NFT is unique and tied to a specific location and user experience
 */
struct NFT: Identifiable, Codable, Hashable {
    
    /// Unique identifier for the NFT
    let id: String
    
    /// Blockchain token ID
    let tokenId: String
    
    /// Human-readable name
    let name: String
    
    /// Detailed description
    let description: String
    
    /// URL to NFT image
    let imageURL: String
    
    /// URL to metadata JSON
    let metadataURL: String
    
    /// Associated location ID
    let locationId: String
    
    /// Rarity level affecting value
    let rarity: RarityLevel
    
    /// When the NFT was minted
    let mintedAt: Date
    
    /// Blockchain network
    let blockchain: String
    
    /// Smart contract address
    let contractAddress: String
    
    /// Current owner address
    let owner: String
    
    /// NFT attributes and traits
    let attributes: [NFTAttribute]
    
    /**
     * Initialize a new NFT
     * 
     * - Parameter id: Unique identifier
     * - Parameter tokenId: Blockchain token ID
     * - Parameter name: NFT name
     * - Parameter description: NFT description
     * - Parameter imageURL: Image URL
     * - Parameter metadataURL: Metadata URL
     * - Parameter locationId: Associated location
     * - Parameter rarity: Rarity level
     * - Parameter mintedAt: Minting timestamp
     * - Parameter blockchain: Blockchain network
     * - Parameter contractAddress: Contract address
     * - Parameter owner: Owner address
     * - Parameter attributes: NFT attributes
     */
    init(
        id: String = UUID().uuidString,
        tokenId: String,
        name: String,
        description: String,
        imageURL: String,
        metadataURL: String,
        locationId: String,
        rarity: RarityLevel,
        mintedAt: Date = Date(),
        blockchain: String = "Ethereum",
        contractAddress: String,
        owner: String,
        attributes: [NFTAttribute] = []
    ) {
        self.id = id
        self.tokenId = tokenId
        self.name = name
        self.description = description
        self.imageURL = imageURL
        self.metadataURL = metadataURL
        self.locationId = locationId
        self.rarity = rarity
        self.mintedAt = mintedAt
        self.blockchain = blockchain
        self.contractAddress = contractAddress
        self.owner = owner
        self.attributes = attributes
    }
}

// MARK: - NFT Attribute

/**
 * Individual trait or attribute of an NFT
 * Provides metadata that makes each NFT unique
 */
struct NFTAttribute: Codable, Hashable {
    
    /// Attribute name (e.g., "Background", "Weather")
    let traitType: String
    
    /// Attribute value (e.g., "Blue", "Sunny")
    let value: String
    
    /// Optional rarity percentage
    let rarity: Double?
    
    /**
     * Initialize a new NFT attribute
     * 
     * - Parameter traitType: Type of attribute
     * - Parameter value: Attribute value
     * - Parameter rarity: Optional rarity percentage
     */
    init(traitType: String, value: String, rarity: Double? = nil) {
        self.traitType = traitType
        self.value = value
        self.rarity = rarity
    }
}

// MARK: - User Model

/**
 * Represents an app user with profile information
 * Stores user preferences, statistics, and account details
 */
struct User: Identifiable, Codable, Hashable {
    
    /// Unique user identifier
    let id: String
    
    /// User's display name
    let username: String
    
    /// User's email address
    let email: String
    
    /// User's profile picture URL
    let profileImageURL: String?
    
    /// User's bio or description
    let bio: String?
    
    /// When the user joined
    let joinedAt: Date
    
    /// User's current level
    let level: Int
    
    /// Total experience points
    let experience: Int
    
    /// User's preferences and settings
    let preferences: UserPreferences
    
    /**
     * Initialize a new user
     * 
     * - Parameter id: Unique identifier
     * - Parameter username: Display name
     * - Parameter email: Email address
     * - Parameter profileImageURL: Profile picture
     * - Parameter bio: User bio
     * - Parameter joinedAt: Join date
     * - Parameter level: Current level
     * - Parameter experience: Experience points
     * - Parameter preferences: User preferences
     */
    init(
        id: String = UUID().uuidString,
        username: String,
        email: String,
        profileImageURL: String? = nil,
        bio: String? = nil,
        joinedAt: Date = Date(),
        level: Int = 1,
        experience: Int = 0,
        preferences: UserPreferences = UserPreferences()
    ) {
        self.id = id
        self.username = username
        self.email = email
        self.profileImageURL = profileImageURL
        self.bio = bio
        self.joinedAt = joinedAt
        self.level = level
        self.experience = experience
        self.preferences = preferences
    }
}

// MARK: - User Preferences

/**
 * User preferences and app settings
 * Controls various app behaviors and display options
 */
struct UserPreferences: Codable, Hashable {
    
    /// Whether to show notifications
    let notificationsEnabled: Bool
    
    /// Whether to use dark mode
    let darkModeEnabled: Bool
    
    /// Preferred distance unit
    let distanceUnit: DistanceUnit
    
    /// Whether to share location data
    let locationSharingEnabled: Bool
    
    /// Whether to auto-generate NFTs
    let autoGenerateNFTs: Bool
    
    /**
     * Initialize default user preferences
     */
    init(
        notificationsEnabled: Bool = true,
        darkModeEnabled: Bool = true,
        distanceUnit: DistanceUnit = .metric,
        locationSharingEnabled: Bool = false,
        autoGenerateNFTs: Bool = true
    ) {
        self.notificationsEnabled = notificationsEnabled
        self.darkModeEnabled = darkModeEnabled
        self.distanceUnit = distanceUnit
        self.locationSharingEnabled = locationSharingEnabled
        self.autoGenerateNFTs = autoGenerateNFTs
    }
}

// MARK: - Distance Unit

/**
 * Distance measurement units
 * Allows users to choose their preferred measurement system
 */
enum DistanceUnit: String, CaseIterable, Codable {
    case metric = "Metric"
    case imperial = "Imperial"
    
    /// Display name for UI
    var displayName: String { rawValue }
    
    /// Abbreviation for display
    var abbreviation: String {
        switch self {
        case .metric: return "km"
        case .imperial: return "mi"
        }
    }
}

// MARK: - Device Model

/**
 * Represents a Bluetooth device for communication
 * Enables location sharing and social features between users
 */
struct Device: Identifiable, Codable, Hashable {
    
    /// Unique device identifier
    let id: String
    
    /// Device name
    let name: String
    
    /// Device type
    let type: DeviceType
    
    /// Connection status
    let isConnected: Bool
    
    /// Last seen timestamp
    let lastSeen: Date
    
    /// Device capabilities
    let capabilities: [DeviceCapability]
    
    /**
     * Initialize a new device
     * 
     * - Parameter id: Unique identifier
     * - Parameter name: Device name
     * - Parameter type: Device type
     * - Parameter isConnected: Connection status
     * - Parameter lastSeen: Last seen time
     * - Parameter capabilities: Device capabilities
     */
    init(
        id: String = UUID().uuidString,
        name: String,
        type: DeviceType,
        isConnected: Bool = false,
        lastSeen: Date = Date(),
        capabilities: [DeviceCapability] = []
    ) {
        self.id = id
        self.name = name
        self.type = type
        self.isConnected = isConnected
        self.lastSeen = lastSeen
        self.capabilities = capabilities
    }
}

// MARK: - Device Enums

/**
 * Types of Bluetooth devices
 * Categorizes devices by their primary function
 */
enum DeviceType: String, CaseIterable, Codable {
    case smartphone = "Smartphone"
    case tablet = "Tablet"
    case laptop = "Laptop"
    case wearable = "Wearable"
    case beacon = "Beacon"
    case unknown = "Unknown"
    
    /// Display name for UI
    var displayName: String { rawValue }
    
    /// Icon name for UI representation
    var iconName: String {
        switch self {
        case .smartphone: return "iphone"
        case .tablet: return "ipad"
        case .laptop: return "laptopcomputer"
        case .wearable: return "applewatch"
        case .beacon: return "antenna.radiowaves.left.and.right"
        case .unknown: return "questionmark.circle"
        }
    }
}

/**
 * Capabilities that a device can provide
 * Defines what features are available for communication
 */
enum DeviceCapability: String, CaseIterable, Codable {
    case locationSharing = "Location Sharing"
    case nftTrading = "NFT Trading"
    case socialFeatures = "Social Features"
    case dataSync = "Data Sync"
    
    /// Display name for UI
    var displayName: String { rawValue }
}

// MARK: - Transaction Model

/**
 * Represents a blockchain transaction
 * Tracks all on-chain activities related to NFTs
 */
struct Transaction: Identifiable, Codable, Hashable {
    
    /// Unique transaction identifier
    let id: String
    
    /// Blockchain transaction hash
    let transactionHash: String
    
    /// Transaction type
    let type: TransactionType
    
    /// NFT involved in transaction
    let nftId: String
    
    /// Transaction amount
    let amount: Double?
    
    /// Transaction currency
    let currency: String
    
    /// When the transaction occurred
    let timestamp: Date
    
    /// Transaction status
    let status: TransactionStatus
    
    /// Gas fees paid
    let gasFee: Double?
    
    /**
     * Initialize a new transaction
     * 
     * - Parameter id: Unique identifier
     * - Parameter transactionHash: Blockchain hash
     * - Parameter type: Transaction type
     * - Parameter nftId: NFT identifier
     * - Parameter amount: Transaction amount
     * - Parameter currency: Transaction currency
     * - Parameter timestamp: Transaction time
     * - Parameter status: Transaction status
     * - Parameter gasFee: Gas fees
     */
    init(
        id: String = UUID().uuidString,
        transactionHash: String,
        type: TransactionType,
        nftId: String,
        amount: Double? = nil,
        currency: String = "ETH",
        timestamp: Date = Date(),
        status: TransactionStatus = .pending,
        gasFee: Double? = nil
    ) {
        self.id = id
        self.transactionHash = transactionHash
        self.type = type
        self.nftId = nftId
        self.amount = amount
        self.currency = currency
        self.timestamp = timestamp
        self.status = status
        self.gasFee = gasFee
    }
}

// MARK: - Transaction Enums

/**
 * Types of blockchain transactions
 * Categorizes different on-chain activities
 */
enum TransactionType: String, CaseIterable, Codable {
    case mint = "Mint"
    case transfer = "Transfer"
    case sale = "Sale"
    case bid = "Bid"
    case cancel = "Cancel"
    
    /// Display name for UI
    var displayName: String { rawValue }
}

/**
 * Status of blockchain transactions
 * Tracks the progress of on-chain operations
 */
enum TransactionStatus: String, CaseIterable, Codable {
    case pending = "Pending"
    case confirmed = "Confirmed"
    case failed = "Failed"
    case cancelled = "Cancelled"
    
    /// Display name for UI
    var displayName: String { rawValue }
    
    /// Color for UI representation
    var color: String {
        switch self {
        case .pending: return "orange"
        case .confirmed: return "green"
        case .failed: return "red"
        case .cancelled: return "gray"
        }
    }
}
