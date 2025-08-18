import SwiftUI

/**
 * ExploreDAO Wallet Options View
 * 
 * Interface for wallet selection and connection management.
 * This view provides users with options to connect various Web3 wallets
 * and manage their blockchain wallet connections within the ExploreDAO ecosystem.
 * 
 * Core Features:
 * - Multiple wallet type support (MetaMask, WalletConnect, Coinbase, etc.)
 * - Wallet connection and disconnection
 * - Connection status monitoring
 * - Error handling and user feedback
 * - Wallet information and descriptions
 * - Secure connection management
 * 
 * Architecture:
 * - SwiftUI for modern, declarative UI
 * - Binding properties for state management
 * - Enum-based wallet type management
 * - Alert-based error handling
 * - Navigation-based presentation
 * 
 * Founded: January 8th, 2022
 * Version: 1.0.0
 * 
 * @author ExploreDAO Team
 * @since January 2022
 */
struct WalletOptionsView: View {
    
    // MARK: - Binding Properties
    
    /// Whether a wallet is currently connected
    @Binding var isWalletConnected: Bool
    
    /// Connected wallet address
    @Binding var walletAddress: String
    
    /// Current wallet balance
    @Binding var balance: String
    
    // MARK: - Environment Properties
    
    /// Environment dismiss action
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - State Properties
    
    /// Currently selected wallet type
    @State private var selectedWallet: WalletType = .metamask
    
    /// Whether wallet connection is in progress
    @State private var isConnecting = false
    
    /// Whether to show error alert
    @State private var showingError = false
    
    /// Error message to display
    @State private var errorMessage = ""
    
    // MARK: - Wallet Type Enum
    
    /**
     * Supported wallet types for connection
     * Each type includes icon, description, and color information
     */
    enum WalletType: String, CaseIterable {
        case metamask = "MetaMask"
        case walletconnect = "WalletConnect"
        case coinbase = "Coinbase Wallet"
        case trust = "Trust Wallet"
        case rainbow = "Rainbow"
        
        /// Icon name for the wallet type
        var icon: String {
            switch self {
            case .metamask: return "metamask"
            case .walletconnect: return "walletconnect"
            case .coinbase: return "coinbase"
            case .trust: return "trust"
            case .rainbow: return "rainbow"
            }
        }
        
        /// Human-readable description of the wallet
        var description: String {
            switch self {
            case .metamask:
                return "The most popular Web3 wallet with browser extension and mobile app"
            case .walletconnect:
                return "Open protocol for connecting wallets to dApps"
            case .coinbase:
                return "Official wallet from Coinbase exchange"
            case .trust:
                return "Secure mobile wallet with built-in DEX"
            case .rainbow:
                return "Beautiful, simple, and secure Ethereum wallet"
            }
        }
        
        /// Brand color for the wallet type
        var color: Color {
            switch self {
            case .metamask: return .orange
            case .walletconnect: return .blue
            case .coinbase: return .blue
            case .trust: return .blue
            case .rainbow: return .purple
            }
        }
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Header with wallet icon and title
                headerView
                
                // Wallet type selection interface
                walletSelectionView
                
                // Connection information display
                connectionInfoView
                
                Spacer()
                
                // Action buttons for connection
                actionButtonsView
            }
            .padding()
            .navigationTitle("Connect Wallet")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("Cancel") {
                    dismiss()
                }
            )
            .background(Color(.systemBackground))
        }
        .alert("Connection Error", isPresented: $showingError) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
    }
    
    // MARK: - Header View
    
    /**
     * Header view with wallet icon and title
     * Provides visual context for wallet connection
     */
    private var headerView: some View {
        VStack(spacing: 12) {
            // Wallet icon
            Image(systemName: "wallet.pass")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            // Title text
            Text("Choose Your Wallet")
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            // Subtitle text
            Text("Select a wallet to connect and start exploring")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }
    
    // MARK: - Wallet Selection View
    
    /**
     * Wallet type selection interface
     * Shows available wallet options with descriptions
     */
    private var walletSelectionView: some View {
        VStack(spacing: 16) {
            Text("Available Wallets")
                .font(.headline)
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // Wallet options list
            LazyVStack(spacing: 12) {
                ForEach(WalletType.allCases, id: \.self) { walletType in
                    WalletOptionRow(
                        walletType: walletType,
                        isSelected: selectedWallet == walletType,
                        onTap: {
                            selectedWallet = walletType
                        }
                    )
                }
            }
        }
    }
    
    // MARK: - Connection Info View
    
    /**
     * Connection information display
     * Shows current connection status and wallet details
     */
    private var connectionInfoView: some View {
        VStack(spacing: 16) {
            Text("Connection Information")
                .font(.headline)
                .foregroundColor(.primary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // Connection status
            if isWalletConnected {
                connectedWalletInfo
            } else {
                disconnectedWalletInfo
            }
        }
    }
    
    /**
     * Information display for connected wallet
     */
    private var connectedWalletInfo: some View {
        VStack(spacing: 12) {
            InfoRow(
                icon: "checkmark.circle.fill",
                title: "Status",
                value: "Connected",
                color: .green
            )
            
            InfoRow(
                icon: "wallet.pass.fill",
                title: "Address",
                value: formatWalletAddress(walletAddress),
                color: .blue
            )
            
            InfoRow(
                icon: "dollarsign.circle.fill",
                title: "Balance",
                value: "\(balance) ETH",
                color: .orange
            )
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    /**
     * Information display for disconnected wallet
     */
    private var disconnectedWalletInfo: some View {
        VStack(spacing: 12) {
            InfoRow(
                icon: "xmark.circle.fill",
                title: "Status",
                value: "Not Connected",
                color: .red
            )
            
            Text("Connect a wallet to view your balance and manage transactions")
                .font(.caption)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding()
        }
        .padding()
        .background(Color(.tertiarySystemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Action Buttons View
    
    /**
     * Action buttons for wallet operations
     * Provides connect/disconnect functionality
     */
    private var actionButtonsView: some View {
        VStack(spacing: 12) {
            if isWalletConnected {
                // Disconnect button
                Button(action: disconnectWallet) {
                    HStack {
                        Image(systemName: "link.badge.minus")
                        Text("Disconnect Wallet")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .font(.headline)
                }
            } else {
                // Connect button
                Button(action: connectWallet) {
                    HStack {
                        if isConnecting {
                            ProgressView()
                                .scaleEffect(0.8)
                                .foregroundColor(.white)
                        } else {
                            Image(systemName: "link.badge.plus")
                        }
                        
                        Text(isConnecting ? "Connecting..." : "Connect \(selectedWallet.rawValue)")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(selectedWallet.color)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                    .font(.headline)
                }
                .disabled(isConnecting)
            }
        }
    }
    
    // MARK: - Helper Methods
    
    /**
     * Format wallet address for display
     * Shows first 6 and last 4 characters with ellipsis
     * 
     * - Parameter address: Full wallet address
     * - Returns: Formatted address string
     */
    private func formatWalletAddress(_ address: String) -> String {
        guard address.count >= 10 else { return address }
        let start = String(address.prefix(6))
        let end = String(address.suffix(4))
        return "\(start)...\(end)"
    }
    
    /**
     * Connect to selected wallet
     * Initiates wallet connection process
     */
    private func connectWallet() {
        isConnecting = true
        
        // Simulate wallet connection
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isConnecting = false
            
            // Simulate successful connection
            isWalletConnected = true
            walletAddress = "0x0000000000000000000000000000000000000000" // Placeholder address
            balance = "2.45"
            
            dismiss()
        }
    }
    
    /**
     * Disconnect current wallet
     * Clears wallet connection and data
     */
    private func disconnectWallet() {
        isWalletConnected = false
        walletAddress = ""
        balance = "0.0"
        dismiss()
    }
}

// MARK: - Wallet Option Row Component

/**
 * Wallet option row component for selection interface
 * Shows wallet information and selection state
 */
struct WalletOptionRow: View {
    
    /// Wallet type to display
    let walletType: WalletOptionsView.WalletType
    
    /// Whether this wallet is currently selected
    let isSelected: Bool
    
    /// Action to perform when tapped
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Wallet icon
                Image(systemName: walletType.icon)
                    .font(.title2)
                    .foregroundColor(walletType.color)
                    .frame(width: 40, height: 40)
                    .background(walletType.color.opacity(0.1))
                    .cornerRadius(20)
                
                // Wallet information
                VStack(alignment: .leading, spacing: 4) {
                    Text(walletType.rawValue)
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(walletType.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                        .multilineTextAlignment(.leading)
                }
                
                Spacer()
                
                // Selection indicator
                if isSelected {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(walletType.color)
                        .font(.title2)
                }
            }
            .padding()
            .background(isSelected ? Color(walletType.color).opacity(0.1) : Color(.tertiarySystemBackground))
            .cornerRadius(12)
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? walletType.color : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Info Row Component

/**
 * Information row component for displaying key-value pairs
 * Shows icon, title, and value with optional color customization
 */
struct InfoRow: View {
    
    /// Icon name for the row
    let icon: String
    
    /// Title for the information
    let title: String
    
    /// Value to display
    let value: String
    
    /// Color for the icon (defaults to blue)
    let color: Color
    
    init(icon: String, title: String, value: String, color: Color = .blue) {
        self.icon = icon
        self.title = title
        self.value = value
        self.color = color
    }
    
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
    }
}

// MARK: - Preview

#Preview {
    WalletOptionsView(
        isWalletConnected: .constant(false),
        walletAddress: .constant(""),
        balance: .constant("0.0")
    )
}
