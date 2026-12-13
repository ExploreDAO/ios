import SwiftUI
import CoreLocation

/**
 * ExploreDAO NFT Detail View
 * 
 * Comprehensive interface for displaying detailed information about generated NFTs.
 * This view provides users with a complete overview of their NFT assets,
 * including visual representation, metadata, location details, and sharing options.
 * 
 * Core Features:
 * - High-resolution NFT image display with rarity indicators
 * - Complete NFT metadata and attributes
 * - Location discovery details and coordinates
 * - Rarity classification and visual indicators
 * - Social sharing and export functionality
 * - Interactive metadata exploration
 * 
 * Architecture:
 * - SwiftUI for modern, declarative UI
 * - AsyncImage for efficient image loading
 * - Sheet presentations for metadata and sharing
 * - Responsive layout with proper spacing
 * - Integration with CoreLocation for coordinate display
 * 
 * Founded: January 8th, 2022
 * Version: 1.0.0
 * 
 * @author ExploreDAO Team
 * @since January 2022
 */
struct NFTDetailView: View {
    
    // MARK: - Properties
    
    /// NFT data to display
    let nft: NFT
    
    /// Environment dismiss action
    @Environment(\.dismiss) private var dismiss
    
    /// Whether to show share sheet
    @State private var showingShareSheet = false
    
    /// Whether to show metadata view
    @State private var showingMetadata = false
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // NFT Image with rarity badge
                    nftImageView
                    
                    // NFT Information and details
                    nftInfoView
                    
                    // Location discovery details
                    locationDetailsView
                    
                    // NFT attributes and properties
                    attributesView
                    
                    // Action buttons for sharing and export
                    actionButtonsView
                }
                .padding()
            }
            .navigationTitle("NFT Details")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("Done") {
                    dismiss()
                }
            )
            .background(Color(.systemBackground))
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(activityItems: [nft.name, nft.description])
        }
        .sheet(isPresented: $showingMetadata) {
            MetadataView(nft: nft)
        }
    }
    
    // MARK: - NFT Image View
    
    /**
     * NFT image display with rarity badge overlay
     * Shows the generated NFT image with visual rarity indicators
     */
    private var nftImageView: some View {
        ZStack {
            // Main NFT image
            AsyncImage(url: URL(string: nft.imageURL)) { image in
                image
                    .resizable()
                    .aspectRatio(contentMode: .fill)
            } placeholder: {
                // Placeholder with rarity-based gradient
                Rectangle()
                    .fill(
                        LinearGradient(
                            colors: [Color(hex: nft.rarity.color), Color(hex: nft.rarity.color).opacity(0.7)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        )
                    )
                    .overlay(
                        Image(systemName: "photo")
                            .font(.largeTitle)
                            .foregroundColor(.white)
                    )
            }
            .frame(height: 300)
            .clipped()
            .cornerRadius(20)
            
            // Rarity badge overlay
            rarityBadgeOverlay
        }
    }
    
    /**
     * Rarity badge displayed over the NFT image
     * Shows the rarity level with visual styling
     */
    private var rarityBadgeOverlay: some View {
        VStack {
            HStack {
                Spacer()
                
                VStack(spacing: 4) {
                    Text(nft.rarity.displayName)
                        .font(.caption)
                        .fontWeight(.bold)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .background(Color(hex: nft.rarity.color))
                        .foregroundColor(.white)
                        .cornerRadius(12)
                    
                    Text("Rarity")
                        .font(.caption2)
                        .foregroundColor(.white.opacity(0.8))
                }
                .padding()
            }
            
            Spacer()
        }
    }
    
    // MARK: - NFT Information View
    
    /**
     * NFT basic information display
     * Shows name, description, and creation details
     */
    private var nftInfoView: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Title and description
            VStack(alignment: .leading, spacing: 8) {
                Text(nft.name)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text(nft.description)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .lineLimit(nil)
            }
            
            // Creation details
            HStack(spacing: 20) {
                InfoRow(
                    icon: "calendar",
                    title: "Created",
                    value: nft.createdAt.formatted(date: .abbreviated, time: .shortened)
                )
                
                InfoRow(
                    icon: "tag",
                    title: "Category",
                    value: nft.category.displayName
                )
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    // MARK: - Location Details View
    
    /**
     * Location discovery information display
     * Shows coordinates, discovery date, and location context
     */
    private var locationDetailsView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Discovery Location")
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(spacing: 12) {
                // Coordinates
                HStack {
                    Image(systemName: "location")
                        .foregroundColor(.blue)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Coordinates")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text("\(nft.location.coordinate.latitude, specifier: "%.6f"), \(nft.location.coordinate.longitude, specifier: "%.6f")")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                }
                
                // Discovery date
                HStack {
                    Image(systemName: "clock")
                        .foregroundColor(.green)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Discovered")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(nft.location.discoveredAt.formatted(date: .abbreviated, time: .shortened))
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                    }
                    
                    Spacer()
                }
                
                // Location name if available
                if let locationName = nft.location.name {
                    HStack {
                        Image(systemName: "mappin.and.ellipse")
                            .foregroundColor(.orange)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Location")
                                .font(.caption)
                                .foregroundColor(.secondary)
                            Text(locationName)
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.primary)
                        }
                        
                        Spacer()
                    }
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    // MARK: - Attributes View
    
    /**
     * NFT attributes and properties display
     * Shows generated attributes with visual styling
     */
    private var attributesView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Attributes")
                .font(.headline)
                .foregroundColor(.primary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(nft.attributes, id: \.name) { attribute in
                    AttributeCard(attribute: attribute)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    // MARK: - Action Buttons View
    
    /**
     * Action buttons for NFT interactions
     * Provides sharing, export, and metadata viewing options
     */
    private var actionButtonsView: some View {
        VStack(spacing: 12) {
            // Share button
            Button(action: {
                showingShareSheet = true
            }) {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text("Share NFT")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            
            // View metadata button
            Button(action: {
                showingMetadata = true
            }) {
                HStack {
                    Image(systemName: "info.circle")
                    Text("View Metadata")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color(.tertiarySystemBackground))
                .foregroundColor(.primary)
                .cornerRadius(12)
            }
        }
    }
}

// MARK: - Info Row Component

/**
 * Information row component for displaying key-value pairs
 * Shows icon, title, and value in a consistent format
 */
struct InfoRow: View {
    
    /// Icon name for the row
    let icon: String
    
    /// Title for the information
    let title: String
    
    /// Value to display
    let value: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .frame(width: 20)
            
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
    }
}

// MARK: - Attribute Card Component

/**
 * Attribute card component for displaying NFT properties
 * Shows attribute name and value with visual styling
 */
struct AttributeCard: View {
    
    /// Attribute data to display
    let attribute: NFTAttribute
    
    var body: some View {
        VStack(spacing: 8) {
            Text(attribute.name)
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
            
            Text(attribute.value)
                .font(.subheadline)
                .fontWeight(.medium)
                .foregroundColor(.primary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.tertiarySystemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Metadata View

/**
 * Metadata view for displaying complete NFT metadata
 * Shows all NFT properties in a detailed format
 */
struct MetadataView: View {
    
    /// NFT data to display metadata for
    let nft: NFT
    
    /// Environment dismiss action
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Basic metadata
                    metadataSection(title: "Basic Information", items: [
                        ("Name", nft.name),
                        ("Description", nft.description),
                        ("Category", nft.category.displayName),
                        ("Rarity", nft.rarity.displayName),
                        ("Created", nft.createdAt.formatted())
                    ])
                    
                    // Location metadata
                    metadataSection(title: "Location Data", items: [
                        ("Latitude", String(format: "%.6f", nft.location.coordinate.latitude)),
                        ("Longitude", String(format: "%.6f", nft.location.coordinate.longitude)),
                        ("Discovered", nft.location.discoveredAt.formatted()),
                        ("Location Name", nft.location.name ?? "Unknown")
                    ])
                    
                    // Attributes metadata
                    if !nft.attributes.isEmpty {
                        metadataSection(title: "Attributes", items: nft.attributes.map { ($0.name, $0.value) })
                    }
                }
                .padding()
            }
            .navigationTitle("NFT Metadata")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("Done") {
                    dismiss()
                }
            )
            .background(Color(.systemBackground))
        }
    }
    
    /**
     * Metadata section with title and items
     * 
     * - Parameters:
     *   - title: Section title
     *   - items: Array of (key, value) tuples
     * - Returns: View displaying the metadata section
     */
    private func metadataSection(title: String, items: [(String, String)]) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text(title)
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(spacing: 12) {
                ForEach(items, id: \.0) { item in
                    MetadataRow(key: item.0, value: item.1)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
}

// MARK: - Metadata Row Component

/**
 * Metadata row component for displaying key-value pairs
 * Shows metadata in a consistent format
 */
struct MetadataRow: View {
    
    /// Metadata key
    let key: String
    
    /// Metadata value
    let value: String
    
    var body: some View {
        HStack {
            Text(key)
                .font(.subheadline)
                .foregroundColor(.secondary)
                .frame(width: 100, alignment: .leading)
            
            Text(value)
                .font(.subheadline)
                .foregroundColor(.primary)
                .multilineTextAlignment(.trailing)
            
            Spacer()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Share Sheet

/**
 * Share sheet for sharing NFT information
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
    NFTDetailView(nft: NFT.sampleData[0])
}
