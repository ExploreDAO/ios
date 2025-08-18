import SwiftUI

/**
 * ExploreDAO Collection View
 * 
 * Main interface for viewing and managing the user's NFT collection.
 * This view displays all discovered NFTs with filtering, sorting, and
 * detailed information about each digital asset.
 * 
 * Core Features:
 * - NFT collection display and management
 * - Advanced filtering by rarity and category
 * - Search functionality across NFT metadata
 * - Sorting options for collection organization
 * - Collection statistics and value tracking
 * - Integration with NFT detail views
 * 
 * Architecture:
 * - SwiftUI for modern, declarative UI
 * - Environment objects for shared state management
 * - Reactive filtering and sorting with computed properties
 * - Grid layout for optimal NFT display
 * 
 * Founded: January 8th, 2022
 * Version: 1.0.0
 * 
 * @author ExploreDAO Team
 * @since January 2022
 */
struct CollectionView: View {
    
    // MARK: - Environment Objects
    
    /// NFT manager for collection data and operations
    @EnvironmentObject var nftManager: NFTManager
    
    // MARK: - State Properties
    
    /// Search text for filtering NFTs
    @State private var searchText = ""
    
    /// Selected rarity filter
    @State private var selectedRarity: RarityLevel?
    
    /// Selected category filter
    @State private var selectedCategory: LocationCategory?
    
    /// Whether to show NFT detail sheet
    @State private var showingNFTDetails = false
    
    /// Currently selected NFT for detail view
    @State private var selectedNFT: NFT?
    
    /// Whether to show sorting options
    @State private var showingSortOptions = false
    
    /// Current sorting option for collection
    @State private var sortOption: SortOption = .date
    
    // MARK: - Enums
    
    /**
     * Sorting options for NFT collection
     * Provides different ways to organize the collection
     */
    enum SortOption: String, CaseIterable {
        case date = "Date"
        case rarity = "Rarity"
        case category = "Category"
        case name = "Name"
        
        /// Display name for UI
        var displayName: String { rawValue }
        
        /// Icon name for UI representation
        var iconName: String {
            switch self {
            case .date: return "calendar"
            case .rarity: return "star"
            case .category: return "folder"
            case .name: return "textformat"
            }
        }
    }
    
    // MARK: - Computed Properties
    
    /// Filtered and sorted NFTs based on current filters and sort option
    var filteredNFTs: [NFT] {
        var nfts = nftManager.generatedNFTs
        
        // Apply rarity filter
        if let rarity = selectedRarity {
            nfts = nfts.filter { $0.rarity == rarity }
        }
        
        // Apply category filter
        if let category = selectedCategory {
            // Note: This would need to be updated based on the actual NFT model structure
            // For now, we'll filter based on the NFT's own category if available
            nfts = nfts.filter { nft in
                // This is a placeholder - adjust based on actual NFT model
                true // Remove this filter until NFT model is updated
            }
        }
        
        // Apply search filter
        if !searchText.isEmpty {
            nfts = nfts.filter { nft in
                nft.name.localizedCaseInsensitiveContains(searchText) ||
                nft.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        // Sort NFTs based on selected option
        switch sortOption {
        case .date:
            nfts.sort { $0.mintedAt > $1.mintedAt }
        case .rarity:
            nfts.sort { $0.rarity < $1.rarity }
        case .category:
            // Placeholder sorting - adjust based on actual model
            nfts.sort { $0.name < $1.name }
        case .name:
            nfts.sort { $0.name < $1.name }
        }
        
        return nfts
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header with collection statistics
                headerView
                
                // Search bar and filter options
                searchAndFiltersView
                
                // Main content area
                if nftManager.generatedNFTs.isEmpty {
                    emptyStateView
                } else {
                    nftGridView
                }
            }
            .navigationTitle("Collection")
            .navigationBarTitleDisplayMode(.large)
            .background(Color(.systemBackground))
        }
        .sheet(isPresented: $showingNFTDetails) {
            if let nft = selectedNFT {
                NFTDetailView(nft: nft)
            }
        }
    }
    
    // MARK: - Header View
    
    /**
     * Header view showing collection statistics
     * Displays total NFTs, estimated value, and rarest item
     */
    private var headerView: some View {
        VStack(spacing: 16) {
            // Collection statistics
            HStack(spacing: 20) {
                StatCard(
                    title: "Total NFTs",
                    value: "\(nftManager.generatedNFTs.count)",
                    icon: "square.grid.3x3.fill",
                    color: .blue
                )
                
                StatCard(
                    title: "Rarest",
                    value: rarestNFT?.rarity.displayName ?? "None",
                    icon: "star.fill",
                    color: .yellow
                )
                
                StatCard(
                    title: "Categories",
                    value: "\(uniqueCategories.count)",
                    icon: "folder.fill",
                    color: .green
                )
            }
            .padding(.horizontal)
        }
        .padding(.top)
    }
    
    // MARK: - Search and Filters
    
    /**
     * Search bar and filter options view
     * Allows users to search NFTs and filter by rarity and category
     */
    private var searchAndFiltersView: some View {
        VStack(spacing: 12) {
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                
                TextField("Search NFTs...", text: $searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            .padding(.horizontal)
            
            // Filter options
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    // Rarity filters
                    FilterChip(
                        title: "All Rarities",
                        isSelected: selectedRarity == nil,
                        action: { selectedRarity = nil }
                    )
                    
                    ForEach(RarityLevel.allCases, id: \.self) { rarity in
                        FilterChip(
                            title: rarity.displayName,
                            isSelected: selectedRarity == rarity,
                            action: { selectedRarity = rarity }
                        )
                    }
                }
                .padding(.horizontal)
            }
            
            // Sort options
            HStack {
                Text("Sort by:")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Picker("Sort Option", selection: $sortOption) {
                    ForEach(SortOption.allCases, id: \.self) { option in
                        Text(option.displayName).tag(option)
                    }
                }
                .pickerStyle(SegmentedPickerStyle())
                
                Spacer()
            }
            .padding(.horizontal)
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Content Views
    
    /**
     * Empty state view shown when no NFTs are in collection
     * Encourages users to start exploring to discover locations
     */
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "square.grid.3x3")
                .font(.system(size: 80))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text("No NFTs Yet")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Start exploring to discover locations and generate your first NFTs!")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
        }
        .padding()
    }
    
    /**
     * Grid view displaying NFTs in collection
     * Shows NFTs in a responsive grid layout
     */
    private var nftGridView: some View {
        ScrollView {
            LazyVGrid(columns: gridColumns, spacing: 16) {
                ForEach(filteredNFTs) { nft in
                    NFTGridItem(
                        nft: nft,
                        onTap: {
                            selectedNFT = nft
                            showingNFTDetails = true
                        }
                    )
                }
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
    }
    
    // MARK: - Helper Properties
    
    /// Grid columns for NFT display
    private var gridColumns: [GridItem] {
        [
            GridItem(.flexible(), spacing: 16),
            GridItem(.flexible(), spacing: 16)
        ]
    }
    
    /// Rarest NFT in collection
    private var rarestNFT: NFT? {
        nftManager.generatedNFTs.max { $0.rarity < $1.rarity }
    }
    
    /// Unique categories in collection
    private var uniqueCategories: Set<String> {
        // Placeholder - adjust based on actual NFT model
        Set(nftManager.generatedNFTs.map { "NFT" })
    }
}

// MARK: - Stat Card Component

/**
 * Statistics card component for displaying collection metrics
 * Shows title, value, icon, and color-coded styling
 */
struct StatCard: View {
    
    /// Title of the statistic
    let title: String
    
    /// Value to display
    let value: String
    
    /// Icon name for the statistic
    let icon: String
    
    /// Color theme for the card
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Filter Chip Component

/**
 * Filter chip component for selection options
 * Provides visual feedback for selected filter states
 */
struct FilterChip: View {
    
    /// Title text for the chip
    let title: String
    
    /// Whether this chip is currently selected
    let isSelected: Bool
    
    /// Action to perform when tapped
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(
                    isSelected ? Color.blue : Color(.tertiarySystemBackground)
                )
                .foregroundColor(
                    isSelected ? .white : .primary
                )
                .cornerRadius(16)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - NFT Grid Item Component

/**
 * NFT grid item component for collection display
 * Shows NFT image, name, and rarity in a compact grid format
 */
struct NFTGridItem: View {
    
    /// NFT data to display
    let nft: NFT
    
    /// Action to perform when tapped
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            VStack(spacing: 8) {
                // NFT image placeholder
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(.tertiarySystemBackground))
                    .frame(height: 120)
                    .overlay(
                        Image(systemName: "photo")
                            .font(.title)
                            .foregroundColor(.secondary)
                    )
                
                // NFT information
                VStack(alignment: .leading, spacing: 4) {
                    Text(nft.name)
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                    
                    HStack {
                        Text(nft.rarity.displayName)
                            .font(.caption2)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color(hex: nft.rarity.color))
                            .foregroundColor(.white)
                            .cornerRadius(4)
                        
                        Spacer()
                        
                        Text(nft.mintedAt, style: .date)
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .padding(8)
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Color Extension

extension Color {
    
    /**
     * Initialize color from hexadecimal string
     * Supports RGB (3, 6) and ARGB (8) formats
     * 
     * - Parameter hex: Hexadecimal color string (e.g., "#FF0000" or "FF0000")
     */
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Preview

#Preview {
    CollectionView()
        .environmentObject(NFTManager())
}
