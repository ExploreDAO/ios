import SwiftUI
import Firebase

/**
 * ExploreDAO iOS Application
 * 
 * Main application entry point for the ExploreDAO iOS app.
 * This app enables users to discover real-world locations and generate
 * location-based NFTs, bridging the gap between physical exploration
 * and digital asset creation.
 * 
 * Core Features:
 * - Location discovery using GPS
 * - Bluetooth device communication
 * - NFT generation and management
 * - Wallet integration and blockchain interaction
 * - Community features and social sharing
 * 
 * Architecture:
 * - SwiftUI for modern, declarative UI
 * - Firebase for backend services
 * - Core Location for GPS functionality
 * - Core Bluetooth for device communication
 * - Combine for reactive programming
 * 
 * Founded: January 8th, 2022
 * Version: 1.0.0
 * Platform: iOS 17.0+
 * 
 * @author ExploreDAO Team
 * @since January 2022
 */
@main
struct ExploreDAOApp: App {
    
    /**
     * Initialize Firebase when the app launches
     * This ensures all Firebase services are available
     * throughout the app lifecycle
     */
    init() {
        FirebaseApp.configure()
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(LocationManager())
                .environmentObject(BluetoothManager())
                .environmentObject(NFTManager())
                .environmentObject(NetworkManager())
        }
    }
}
