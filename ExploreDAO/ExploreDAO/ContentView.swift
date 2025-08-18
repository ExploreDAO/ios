import SwiftUI

/**
 * ExploreDAO Main Content View
 * 
 * Root view controller that manages the main tab-based navigation
 * structure of the ExploreDAO app. This view coordinates between
 * different functional areas of the app and provides a consistent
 * user experience.
 * 
 * Tab Structure:
 * - Explore: Location discovery and GPS functionality
 * - Collection: NFT gallery and management
 * - Wallet: Blockchain wallet integration
 * - Devices: Bluetooth device management
 * 
 * Features:
 * - Custom logo header with ExploreDAO branding
 * - Tab-based navigation for core app functions
 * - Environment objects for shared state management
 * - Consistent styling and theming
 * 
 * Founded: January 8th, 2022
 * Version: 1.0.0
 * 
 * @author ExploreDAO Team
 * @since January 2022
 */
struct ContentView: View {
    
    /// Currently selected tab index
    @State private var selectedTab = 0
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Header with logo
                headerView
                
                // Main tab content
                TabView(selection: $selectedTab) {
                    ExploreView()
                        .tabItem {
                            Image(systemName: "location.circle.fill")
                            Text("Explore")
                        }
                        .tag(0)
                    
                    CollectionView()
                        .tabItem {
                            Image(systemName: "square.grid.3x3.fill")
                            Text("Collection")
                        }
                        .tag(1)
                    
                    WalletView()
                        .tabItem {
                            Image(systemName: "wallet.pass.fill")
                            Text("Wallet")
                        }
                        .tag(2)
                    
                    DeviceView()
                        .tabItem {
                            Image(systemName: "bluetooth")
                            Text("Devices")
                        }
                        .tag(3)
                }
                .accentColor(.blue)
                .preferredColorScheme(.dark)
            }
        }
    }
    
    /**
     * Header view containing the ExploreDAO logo
     * Provides consistent branding across all tabs
     */
    private var headerView: some View {
        HStack {
            LogoView(size: 40, showText: true)
            Spacer()
        }
        .padding(.horizontal)
        .padding(.top, 8)
        .padding(.bottom, 4)
        .background(Color(.systemBackground))
    }
}

#Preview {
    ContentView()
        .environmentObject(LocationManager())
        .environmentObject(BluetoothManager())
        .environmentObject(NFTManager())
        .environmentObject(NetworkManager())
}
