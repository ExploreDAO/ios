//
//  Item.swift
//  ExploreDAO
//
//  Created by Omar Waked on 8/17/25.
//

import Foundation

/**
 * ExploreDAO Item Model
 * 
 * Represents a generic item in the ExploreDAO ecosystem.
 * This model serves as a base class for various types of items
 * that can be discovered, collected, or traded in the app.
 * 
 * Core Features:
 * - Unique identification
 * - Item categorization
 * - Metadata storage
 * - Collection management
 * - Trading capabilities
 * 
 * Architecture:
 * - Codable for JSON serialization
 * - Identifiable for SwiftUI integration
 * - Hashable for collection operations
 * - Extensible for specialized item types
 * 
 * Founded: January 8th, 2022
 * Version: 1.0.0
 * 
 * @author ExploreDAO Team
 * @since January 2022
 */
struct Item: Identifiable, Codable, Hashable {
    
    /// Unique identifier for the item
    let id: String
    
    /// Human-readable name of the item
    let name: String
    
    /// Detailed description of the item
    let description: String
    
    /// Item category for organization
    let category: ItemCategory
    
    /// Rarity level affecting value
    let rarity: ItemRarity
    
    /// When the item was created
    let createdAt: Date
    
    /// URL to item image
    let imageURL: String?
    
    /// Additional metadata and attributes
    let attributes: [String: String]
    
    /// Whether the item is currently available
    let isAvailable: Bool
    
    /**
     * Initialize a new item
     * 
     * - Parameter id: Unique identifier
     * - Parameter name: Item name
     * - Parameter description: Item description
     * - Parameter category: Item category
     * - Parameter rarity: Rarity level
     * - Parameter createdAt: Creation timestamp
     * - Parameter imageURL: Optional image URL
     * - Parameter attributes: Additional metadata
     * - Parameter isAvailable: Availability status
     */
    init(
        id: String = UUID().uuidString,
        name: String,
        description: String,
        category: ItemCategory = .unknown,
        rarity: ItemRarity = .common,
        createdAt: Date = Date(),
        imageURL: String? = nil,
        attributes: [String: String] = [:],
        isAvailable: Bool = true
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.category = category
        self.rarity = rarity
        self.createdAt = createdAt
        self.imageURL = imageURL
        self.attributes = attributes
        self.isAvailable = isAvailable
    }
}

// MARK: - Item Enums

/**
 * Categories for organizing items
 * Helps users filter and search through their collection
 */
enum ItemCategory: String, CaseIterable, Codable {
    case artifact = "Artifact"
    case tool = "Tool"
    case document = "Document"
    case collectible = "Collectible"
    case resource = "Resource"
    case unknown = "Unknown"
    
    /// Display name for UI
    var displayName: String { rawValue }
    
    /// Icon name for UI representation
    var iconName: String {
        switch self {
        case .artifact: return "shippingbox"
        case .tool: return "wrench.and.screwdriver"
        case .document: return "doc.text"
        case .collectible: return "star"
        case .resource: return "leaf"
        case .unknown: return "questionmark.circle"
        }
    }
}

/**
 * Rarity levels that affect item value and desirability
 * Based on item characteristics and discovery conditions
 */
enum ItemRarity: String, CaseIterable, Codable, Comparable {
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
    
    /// Rarity multiplier for item value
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
    static func < (lhs: ItemRarity, rhs: ItemRarity) -> Bool {
        let order: [ItemRarity] = [.common, .uncommon, .rare, .epic, .legendary]
        guard let lhsIndex = order.firstIndex(of: lhs),
              let rhsIndex = order.firstIndex(of: rhs) else {
            return false
        }
        return lhsIndex < rhsIndex
    }
}
