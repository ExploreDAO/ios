import SwiftUI

/**
 * ExploreDAO Wallet View
 * 
 * Main interface for blockchain wallet management and cryptocurrency operations.
 * This view provides users with tools to connect wallets, view balances,
 * manage transactions, and interact with blockchain networks.
 * 
 * Core Features:
 * - Wallet connection and disconnection
 * - Balance display and network selection
 * - Transaction history and details
 * - Address management and copying
 * - Network switching between blockchains
 * - Integration with transaction detail views
 * 
 * Architecture:
 * - SwiftUI for modern, declarative UI
 * - State management for wallet connection status
 * - Sheet presentations for modal interactions
 * - Reactive updates for wallet data
 * 
 * Founded: January 8th, 2022
 * Version: 1.0.0
 * 
 * @author ExploreDAO Team
 * @since January 2022
 */
struct WalletView: View {
    
    // MARK: - State Properties
    
    /// Connected wallet address
    @State private var walletAddress = ""
    
    /// Whether a wallet is currently connected
    @State private var isWalletConnected = false
    
    /// Whether to show wallet options sheet
    @State private var showingWalletOptions = false
    
    /// Current wallet balance
    @State private var balance = "0.0"
    
    /// Selected blockchain network
    @State private var network = "Ethereum Mainnet"
    
    /// Whether to show network selection
    @State private var showingNetworkSelection = false
    
    /// List of wallet transactions
    @State private var transactionHistory: [Transaction] = []
    
    /// Whether to show transaction detail sheet
    @State private var showingTransactionDetails = false
    
    /// Currently selected transaction for detail view
    @State private var selectedTransaction: Transaction?
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Show appropriate view based on connection status
                if isWalletConnected {
                    connectedWalletView
                } else {
                    disconnectedWalletView
                }
            }
            .navigationTitle("Wallet")
            .navigationBarTitleDisplayMode(.large)
            .background(Color(.systemBackground))
        }
        .sheet(isPresented: $showingWalletOptions) {
            WalletOptionsView(
                isWalletConnected: $isWalletConnected,
                walletAddress: $walletAddress,
                balance: $balance
            )
        }
        .sheet(isPresented: $showingTransactionDetails) {
            if let transaction = selectedTransaction {
                TransactionDetailView(transaction: transaction)
            }
        }
    }
    
    // MARK: - Connected Wallet View
    
    /**
     * View displayed when wallet is connected
     * Shows wallet information, balance, and transaction history
     */
    private var connectedWalletView: some View {
        VStack(spacing: 20) {
            // Wallet header with connection status
            walletHeaderView
            
            // Balance and network information
            balanceAndNetworkView
            
            // Transaction history
            transactionHistoryView
        }
    }
    
    /**
     * Wallet header showing connection status and disconnect option
     */
    private var walletHeaderView: some View {
        VStack(spacing: 16) {
            // Wallet icon and status
            HStack {
                Image(systemName: "wallet.pass.fill")
                    .font(.title)
                    .foregroundColor(.green)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("Wallet Connected")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text(network)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button("Disconnect") {
                    disconnectWallet()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.red)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
            
            // Wallet address display
            walletAddressView
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
        .padding(.horizontal)
    }
    
    /**
     * Wallet address display with copy functionality
     */
    private var walletAddressView: some View {
        HStack {
            Text("Address:")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(formatWalletAddress(walletAddress))
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            Spacer()
            
            Button("Copy") {
                copyToClipboard(walletAddress)
            }
            .font(.caption)
            .foregroundColor(.blue)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.tertiarySystemBackground))
        .cornerRadius(8)
    }
    
    /**
     * Balance and network selection view
     */
    private var balanceAndNetworkView: some View {
        VStack(spacing: 16) {
            // Balance display
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Balance")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Text("\(balance) ETH")
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.primary)
                }
                
                Spacer()
                
                Button("Refresh") {
                    refreshBalance()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
            
            // Network selection
            HStack {
                Text("Network:")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Button(network) {
                    showingNetworkSelection = true
                }
                .font(.caption)
                .foregroundColor(.blue)
                
                Spacer()
                
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 12)
            .background(Color(.tertiarySystemBackground))
            .cornerRadius(8)
        }
        .padding(.horizontal)
    }
    
    /**
     * Transaction history view
     */
    private var transactionHistoryView: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Recent Transactions")
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button("View All") {
                    // Navigate to full transaction history
                }
                .font(.caption)
                .foregroundColor(.blue)
            }
            .padding(.horizontal)
            
            if transactionHistory.isEmpty {
                emptyTransactionView
            } else {
                transactionListView
            }
        }
    }
    
    /**
     * Empty transaction state view
     */
    private var emptyTransactionView: some View {
        VStack(spacing: 16) {
            Image(systemName: "doc.text")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("No Transactions Yet")
                .font(.headline)
                .foregroundColor(.primary)
            
            Text("Your transaction history will appear here once you start using your wallet.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity)
    }
    
    /**
     * List of recent transactions
     */
    private var transactionListView: some View {
        ScrollView {
            LazyVStack(spacing: 8) {
                ForEach(transactionHistory.prefix(5)) { transaction in
                    TransactionRow(
                        transaction: transaction,
                        onTap: {
                            selectedTransaction = transaction
                            showingTransactionDetails = true
                        }
                    )
                }
            }
            .padding(.horizontal)
        }
    }
    
    // MARK: - Disconnected Wallet View
    
    /**
     * View displayed when no wallet is connected
     * Encourages users to connect a wallet
     */
    private var disconnectedWalletView: some View {
        VStack(spacing: 30) {
            Spacer()
            
            // Wallet icon
            Image(systemName: "wallet.pass")
                .font(.system(size: 100))
                .foregroundColor(.secondary)
            
            // Connection prompt
            VStack(spacing: 16) {
                Text("Connect Your Wallet")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text("Connect your blockchain wallet to view your balance, manage transactions, and interact with the ExploreDAO ecosystem.")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, 32)
            }
            
            // Connect button
            Button("Connect Wallet") {
                showingWalletOptions = true
            }
            .padding(.horizontal, 32)
            .padding(.vertical, 16)
            .background(Color.blue)
            .foregroundColor(.white)
            .font(.headline)
            .cornerRadius(12)
            
            Spacer()
        }
        .padding()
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
     * Copy wallet address to clipboard
     * 
     * - Parameter address: Address to copy
     */
    private func copyToClipboard(_ address: String) {
        UIPasteboard.general.string = address
        // Could show a toast notification here
    }
    
    /**
     * Disconnect current wallet
     * Clears wallet data and resets connection state
     */
    private func disconnectWallet() {
        walletAddress = ""
        balance = "0.0"
        transactionHistory = []
        isWalletConnected = false
    }
    
    /**
     * Refresh wallet balance
     * Fetches current balance from blockchain
     */
    private func refreshBalance() {
        // Implement balance refresh logic
        // This would typically call a blockchain API
        print("Refreshing balance...")
    }
}

// MARK: - Transaction Row Component

/**
 * Transaction row component for displaying transaction information
 * Shows transaction type, amount, and status in a compact format
 */
struct TransactionRow: View {
    
    /// Transaction data to display
    let transaction: Transaction
    
    /// Action to perform when tapped
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Transaction type icon
                Image(systemName: transactionIcon)
                    .font(.title3)
                    .foregroundColor(transactionColor)
                    .frame(width: 40, height: 40)
                    .background(transactionColor.opacity(0.1))
                    .cornerRadius(20)
                
                // Transaction details
                VStack(alignment: .leading, spacing: 4) {
                    Text(transaction.type.displayName)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    Text(transaction.timestamp, style: .relative)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Transaction amount and status
                VStack(alignment: .trailing, spacing: 4) {
                    if let amount = transaction.amount {
                        Text("\(amount, specifier: "%.4f") ETH")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                    }
                    
                    Text(transaction.status.displayName)
                        .font(.caption)
                        .padding(.horizontal, 8)
                        .padding(.vertical, 2)
                        .background(Color(hex: transaction.status.color))
                        .foregroundColor(.white)
                        .cornerRadius(4)
                }
            }
            .padding()
            .background(Color(.secondarySystemBackground))
            .cornerRadius(12)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    /// Icon for transaction type
    private var transactionIcon: String {
        switch transaction.type {
        case .mint: return "plus.circle"
        case .transfer: return "arrow.left.arrow.right"
        case .sale: return "dollarsign.circle"
        case .bid: return "gavel"
        case .cancel: return "xmark.circle"
        }
    }
    
    /// Color for transaction type
    private var transactionColor: Color {
        switch transaction.type {
        case .mint: return .green
        case .transfer: return .blue
        case .sale: return .orange
        case .bid: return .purple
        case .cancel: return .red
        }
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
    WalletView()
}
