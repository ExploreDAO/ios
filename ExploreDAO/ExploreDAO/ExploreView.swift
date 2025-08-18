import SwiftUI
import CoreLocation

/**
 * ExploreDAO Explore View
 * 
 * Main interface for location discovery and exploration in the ExploreDAO app.
 * This view provides users with tools to discover new locations, view GPS status,
 * and manage their exploration sessions.
 * 
 * Core Features:
 * - GPS status monitoring and accuracy display
 * - Location discovery initiation and management
 * - Search and filtering of discovered locations
 * - Location list with category and rarity information
 * - Integration with NFT generation system
 * 
 * Architecture:
 * - SwiftUI for modern, declarative UI
 * - Environment objects for shared state management
 * - Core Location integration for GPS functionality
 * - Reactive updates with @State and @EnvironmentObject
 * 
 * Founded: January 8th, 2022
 * Version: 1.0.0
 * 
 * @author ExploreDAO Team
 * @since January 2022
 */
struct ExploreView: View {
    
    // MARK: - Environment Objects
    
    /// Location manager for GPS services and discovery
    @EnvironmentObject var locationManager: LocationManager
    
    /// NFT manager for generating NFTs from discoveries
    @EnvironmentObject var nftManager: NFTManager
    
    // MARK: - State Properties
    
    /// Whether to show location detail sheet
    @State private var showingLocationDetails = false
    
    /// Currently selected location for detail view
    @State private var selectedLocation: Location?
    
    /// Search text for filtering locations
    @State private var searchText = ""
    
    /// Selected category filter
    @State private var selectedCategory: LocationCategory?
    
    /// Whether to show filter options
    @State private var showingFilters = false
    
    // MARK: - Computed Properties
    
    /// Filtered locations based on search and category
    var filteredLocations: [Location] {
        var locations = locationManager.discoveredLocations
        
        // Apply category filter
        if let category = selectedCategory {
            locations = locations.filter { $0.category == category }
        }
        
        // Apply search filter
        if !searchText.isEmpty {
            locations = locations.filter { location in
                location.name.localizedCaseInsensitiveContains(searchText) ||
                location.description.localizedCaseInsensitiveContains(searchText)
            }
        }
        
        return locations
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header with GPS status and discovery button
                headerView
                
                // Search bar and filter options
                searchAndFiltersView
                
                // Main content area
                if locationManager.discoveredLocations.isEmpty && !locationManager.isDiscovering {
                    emptyStateView
                } else {
                    locationsListView
                }
            }
            .navigationTitle("Explore")
            .navigationBarTitleDisplayMode(.large)
            .background(Color(.systemBackground))
        }
        .sheet(isPresented: $showingLocationDetails) {
            if let location = selectedLocation {
                LocationDetailView(location: location)
            }
        }
    }
    
    // MARK: - Header View
    
    /**
     * Header view containing GPS status and discovery controls
     * Shows current GPS status, accuracy, coordinates, and discovery button
     */
    private var headerView: some View {
        VStack(spacing: 16) {
            // GPS Status display
            gpsStatusView
            
            // Discovery button
            discoveryButtonView
        }
        .padding(.horizontal)
        .padding(.top)
    }
    
    /**
     * GPS status display showing location availability and accuracy
     */
    private var gpsStatusView: some View {
        HStack {
            // GPS status icon
            Image(systemName: locationManager.isLocationEnabled ? "location.fill" : "location.slash")
                .foregroundColor(locationManager.isLocationEnabled ? .green : .red)
            
            // GPS status text
            VStack(alignment: .leading, spacing: 2) {
                Text(locationManager.isLocationEnabled ? "GPS Active" : "GPS Inactive")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                if locationManager.isLocationEnabled {
                    Text("Accuracy: \(locationManager.getLocationAccuracy())")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // Current coordinates display
            if let location = locationManager.currentLocation {
                VStack(alignment: .trailing, spacing: 2) {
                    Text("Lat: \(location.coordinate.latitude, specifier: "%.4f")")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                    Text("Lon: \(location.coordinate.longitude, specifier: "%.4f")")
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    /**
     * Discovery button for starting location discovery sessions
     */
    private var discoveryButtonView: some View {
        Button(action: {
            if locationManager.isLocationEnabled {
                locationManager.startDiscovery()
            } else {
                locationManager.requestLocationPermission()
            }
        }) {
            HStack {
                if locationManager.isDiscovering {
                    ProgressView()
                        .scaleEffect(0.8)
                        .foregroundColor(.white)
                } else {
                    Image(systemName: "location.circle.fill")
                        .font(.title2)
                }
                
                Text(locationManager.isDiscovering ? "Discovering..." : "Start Discovery")
                    .font(.headline)
                    .fontWeight(.semibold)
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .padding()
            .background(
                locationManager.isLocationEnabled ? 
                Color.blue : Color.gray
            )
            .cornerRadius(12)
        }
        .disabled(locationManager.isDiscovering)
    }
    
    // MARK: - Search and Filters
    
    /**
     * Search bar and filter options view
     * Allows users to search locations and filter by category
     */
    private var searchAndFiltersView: some View {
        VStack(spacing: 12) {
            // Search bar
            HStack {
                Image(systemName: "magnifyingglass")
                    .foregroundColor(.secondary)
                
                TextField("Search locations...", text: $searchText)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            .padding(.horizontal)
            
            // Category filter chips
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 8) {
                    // All categories option
                    FilterChip(
                        title: "All",
                        isSelected: selectedCategory == nil,
                        action: { selectedCategory = nil }
                    )
                    
                    // Individual category options
                    ForEach(LocationCategory.allCases, id: \.self) { category in
                        FilterChip(
                            title: category.displayName,
                            isSelected: selectedCategory == category,
                            action: { selectedCategory = category }
                        )
                    }
                }
                .padding(.horizontal)
            }
        }
        .padding(.vertical, 8)
    }
    
    // MARK: - Content Views
    
    /**
     * Empty state view shown when no locations are discovered
     * Encourages users to start exploring
     */
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            LogoView(size: 80, showText: false)
                .padding(.bottom, 10)
            
            Image(systemName: "location.circle")
                .font(.system(size: 80))
                .foregroundColor(.secondary)
            
            VStack(spacing: 8) {
                Text("No Locations Discovered")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Start exploring to discover amazing places and generate unique NFTs!")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Spacer()
        }
        .padding()
    }
    
    /**
     * List view showing discovered locations
     * Displays locations in a scrollable list with location cards
     */
    private var locationsListView: some View {
        ScrollView {
            LazyVStack(spacing: 12) {
                ForEach(filteredLocations) { location in
                    LocationCard(
                        location: location,
                        onTap: {
                            selectedLocation = location
                            showingLocationDetails = true
                        }
                    )
                }
            }
            .padding(.horizontal)
            .padding(.bottom)
        }
    }
}

// MARK: - Filter Chip Component

/**
 * Filter chip component for category selection
 * Provides visual feedback for selected filter options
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

// MARK: - Location Card Component

/**
 * Location card component for displaying location information
 * Shows category, name, description, rarity, and discovery time
 */
struct LocationCard: View {
    
    /// Location data to display
    let location: Location
    
    /// Action to perform when tapped
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Category icon with background
                ZStack {
                    Circle()
                        .fill(Color(hex: location.category.color))
                        .frame(width: 50, height: 50)
                    
                    Image(systemName: location.category.iconName)
                        .font(.title2)
                        .foregroundColor(.white)
                }
                
                // Location information
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(location.name)
                            .font(.headline)
                            .foregroundColor(.primary)
                        
                        Spacer()
                        
                        // Rarity badge
                        Text(location.rarity.displayName)
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color(hex: location.rarity.color))
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                    
                    Text(location.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                    
                    HStack {
                        Image(systemName: "clock")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Text(location.discoveredAt, style: .relative)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Spacer()
                        
                        Image(systemName: "arrow.right.circle")
                            .font(.title3)
                            .foregroundColor(.blue)
                    }
                }
            }
            .padding()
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
    ExploreView()
        .environmentObject(LocationManager())
        .environmentObject(NFTManager())
}
