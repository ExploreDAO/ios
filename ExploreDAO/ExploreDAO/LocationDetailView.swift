import SwiftUI
import CoreLocation

/**
 * ExploreDAO Location Detail View
 * 
 * Comprehensive interface for displaying detailed location information and discovery data.
 * This view provides users with complete location details, discovery information,
 * NFT generation options, and sharing capabilities for discovered locations.
 * 
 * Core Features:
 * - Location image and visual representation
 * - Complete location information and metadata
 * - Discovery details and timestamp information
 * - NFT generation interface integration
 * - Social sharing and export functionality
 * - Category and rarity indicators
 * 
 * Architecture:
 * - SwiftUI for modern, declarative UI
 * - CoreLocation integration for coordinate handling
 * - EnvironmentObject for NFTManager integration
 * - Sheet presentations for NFT generation and sharing
 * - Scrollable layout for comprehensive information
 * 
 * Founded: January 8th, 2022
 * Version: 1.0.0
 * 
 * @author ExploreDAO Team
 * @since January 2022
 */
struct LocationDetailView: View {
    
    // MARK: - Properties
    
    /// Location data to display
    let location: Location
    
    /// NFT manager for generation operations
    @EnvironmentObject var nftManager: NFTManager
    
    /// Environment dismiss action
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - State Properties
    
    /// Whether to show NFT generation sheet
    @State private var showingNFTGeneration = false
    
    /// Whether to show share sheet
    @State private var showingShareSheet = false
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Header image with category and rarity
                    headerImageView
                    
                    // Location information and details
                    locationInfoView
                    
                    // Discovery details and metadata
                    discoveryDetailsView
                    
                    // NFT generation interface
                    nftGenerationView
                    
                    // Action buttons for interactions
                    actionButtonsView
                }
                .padding()
            }
            .navigationTitle("Location Details")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("Done") {
                    dismiss()
                }
            )
            .background(Color(.systemBackground))
        }
        .sheet(isPresented: $showingNFTGeneration) {
            NFTGenerationView(location: location)
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(activityItems: [location.name, location.description])
        }
    }
    
    // MARK: - Header Image View
    
    /**
     * Header image with category icon and rarity badge
     * Provides visual representation of the location
     */
    private var headerImageView: some View {
        ZStack {
            // Location image or gradient placeholder
            locationImageBackground
            
            // Category icon and rarity badge overlay
            categoryAndRarityOverlay
        }
    }
    
    /**
     * Background image or gradient for the location
     */
    private var locationImageBackground: some View {
        Group {
            if let imageURL = location.imageURL {
                // Actual location image
                AsyncImage(url: URL(string: imageURL)) { image in
                    image
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                } placeholder: {
                    // Placeholder while loading
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [Color(hex: location.category.color), Color(hex: location.category.color).opacity(0.7)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                }
            } else {
                // Gradient placeholder
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: location.category.color), Color(hex: location.category.color).opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
            }
        }
        .frame(height: 200)
        .clipped()
        .cornerRadius(16)
    }
    
    /**
     * Overlay showing category icon and rarity badge
     */
    private var categoryAndRarityOverlay: some View {
        VStack {
            Spacer()
            
            HStack {
                // Category icon
                ZStack {
                    Circle()
                        .fill(.white.opacity(0.9))
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: location.category.iconName)
                        .font(.title)
                        .foregroundColor(Color(hex: location.category.color))
                }
                
                Spacer()
                
                // Rarity badge
                rarityBadgeView
            }
            .padding()
        }
    }
    
    /**
     * Rarity badge display
     */
    private var rarityBadgeView: some View {
        VStack(spacing: 4) {
            Text(location.rarity.displayName)
                .font(.caption)
                .fontWeight(.semibold)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color(hex: location.rarity.color))
                .foregroundColor(.white)
                .cornerRadius(12)
            
            Text("Rarity")
                .font(.caption2)
                .foregroundColor(.white.opacity(0.8))
        }
    }
    
    // MARK: - Location Info View
    
    /**
     * Location information and details display
     * Shows basic location data and description
     */
    private var locationInfoView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Location Information")
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(spacing: 12) {
                // Location name
                HStack {
                    Image(systemName: "mappin.and.ellipse")
                        .foregroundColor(.red)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Name")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(location.name)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                }
                
                // Location description
                HStack {
                    Image(systemName: "text.quote")
                        .foregroundColor(.blue)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Description")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(location.description)
                            .font(.subheadline)
                            .foregroundColor(.primary)
                            .lineLimit(nil)
                    }
                    
                    Spacer()
                }
                
                // Location category
                HStack {
                    Image(systemName: "tag")
                        .foregroundColor(.green)
                        .frame(width: 24)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Category")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(location.category.displayName)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    // MARK: - Discovery Details View
    
    /**
     * Discovery details and metadata display
     * Shows when and how the location was discovered
     */
    private var discoveryDetailsView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Discovery Details")
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(spacing: 12) {
                // Discovery date
                DetailCard(
                    icon: "calendar",
                    title: "Discovered",
                    value: location.discoveredAt.formatted(date: .abbreviated, time: .shortened),
                    color: .blue
                )
                
                // Coordinates
                DetailCard(
                    icon: "location",
                    title: "Coordinates",
                    value: "\(location.coordinate.latitude, specifier: "%.6f"), \(location.coordinate.longitude, specifier: "%.6f")",
                    color: .green
                )
                
                // Distance from current location if available
                if let distance = location.distance {
                    DetailCard(
                        icon: "ruler",
                        title: "Distance",
                        value: formatDistance(distance),
                        color: .orange
                    )
                }
                
                // Discovered by user if available
                if let discoveredBy = location.discoveredBy {
                    DetailCard(
                        icon: "person.circle",
                        title: "Discovered By",
                        value: discoveredBy,
                        color: .purple
                    )
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    // MARK: - NFT Generation View
    
    /**
     * NFT generation interface and options
     * Shows generation status and options
     */
    private var nftGenerationView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("NFT Generation")
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(spacing: 12) {
                // Generation status
                HStack {
                    Image(systemName: "photo.artframe")
                        .foregroundColor(.blue)
                        .font(.title2)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Generate NFT")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                        
                        Text("Create a unique NFT from this location discovery")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                
                // Generation button
                Button(action: {
                    showingNFTGeneration = true
                }) {
                    HStack {
                        Image(systemName: "plus.circle")
                        Text("Generate NFT")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    // MARK: - Action Buttons View
    
    /**
     * Action buttons for location interactions
     * Provides sharing, map viewing, and other options
     */
    private var actionButtonsView: some View {
        VStack(spacing: 12) {
            // Share location button
            Button(action: {
                showingShareSheet = true
            }) {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text("Share Location")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.green)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            
            // View on map button
            Button(action: viewOnMap) {
                HStack {
                    Image(systemName: "map")
                    Text("View on Map")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.tertiarySystemBackground))
                .foregroundColor(.primary)
                .cornerRadius(12)
            }
        }
    }
    
    // MARK: - Helper Methods
    
    /**
     * Format distance for display
     * Converts meters to appropriate units
     * 
     * - Parameter distance: Distance in meters
     * - Returns: Formatted distance string
     */
    private func formatDistance(_ distance: Double) -> String {
        if distance < 1000 {
            return "\(Int(distance))m"
        } else {
            return String(format: "%.1fkm", distance / 1000)
        }
    }
    
    /**
     * Open location in Maps app
     * Navigates to external map application
     */
    private func viewOnMap() {
        let coordinate = location.coordinate
        let mapItem = MKMapItem(placemark: MKPlacemark(coordinate: coordinate))
        mapItem.name = location.name
        mapItem.openInMaps(launchOptions: nil)
    }
}

// MARK: - Detail Card Component

/**
 * Detail card component for displaying location information
 * Shows icon, title, and value with color theming
 */
struct DetailCard: View {
    
    /// Icon name for the card
    let icon: String
    
    /// Title for the information
    let title: String
    
    /// Value to display
    let value: String
    
    /// Color theme for the card
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(color)
                .frame(width: 24)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(value)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
            }
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.tertiarySystemBackground))
        .cornerRadius(8)
    }
}

// MARK: - Share Sheet

/**
 * Share sheet for sharing location information
 * Provides system sharing functionality
 */
struct ShareSheet: UIViewControllerRepresentable {
    
    /// Items to share
    let activityItems: [Any]
    
    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(
            activityItems: activityItems,
            applicationActivities: nil
        )
        return controller
    }
    
    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}

// MARK: - Preview

#Preview {
    LocationDetailView(location: Location.sampleData[0])
        .environmentObject(NFTManager())
}
