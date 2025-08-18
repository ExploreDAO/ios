import SwiftUI

/**
 * ExploreDAO Transaction Detail View
 * 
 * Comprehensive interface for displaying detailed blockchain transaction information.
 * This view provides users with complete transaction details, status tracking,
 * network information, and sharing capabilities for their blockchain activities.
 * 
 * Core Features:
 * - Complete transaction information display
 * - Transaction status monitoring and tracking
 * - Network details and blockchain information
 * - Transaction hash management and copying
 * - Social sharing and export functionality
 * - Visual transaction type indicators
 * 
 * Architecture:
 * - SwiftUI for modern, declarative UI
 * - Scrollable layout for comprehensive information
 * - Sheet presentations for sharing functionality
 * - Reactive updates for transaction status
 * - Color-coded transaction type indicators
 * 
 * Founded: January 8th, 2022
 * Version: 1.0.0
 * 
 * @author ExploreDAO Team
 * @since January 2022
 */
struct TransactionDetailView: View {
    
    // MARK: - Properties
    
    /// Transaction data to display
    let transaction: Transaction
    
    /// Environment dismiss action
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - State Properties
    
    /// Whether to show share sheet
    @State private var showingShareSheet = false
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Transaction header with icon and status
                    transactionHeaderView
                    
                    // Transaction details and information
                    transactionDetailsView
                    
                    // Transaction status and progress
                    statusInfoView
                    
                    // Blockchain network details
                    networkDetailsView
                    
                    // Action buttons for interactions
                    actionButtonsView
                }
                .padding()
            }
            .navigationTitle("Transaction Details")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("Done") {
                    dismiss()
                }
            )
            .background(Color(.systemBackground))
        }
        .sheet(isPresented: $showingShareSheet) {
            ShareSheet(activityItems: [transaction.hash, "\(transaction.type.displayName) - \(transaction.amount ?? "0.0")"])
        }
    }
    
    // MARK: - Transaction Header View
    
    /**
     * Transaction header with icon, type, and hash information
     * Provides visual identification and basic transaction details
     */
    private var transactionHeaderView: some View {
        VStack(spacing: 16) {
            // Transaction icon and basic information
            transactionBasicInfoRow
            
            // Transaction hash with copy functionality
            transactionHashRow
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    /**
     * Row showing transaction icon, type, amount, and status
     */
    private var transactionBasicInfoRow: some View {
        HStack {
            // Transaction type icon
            ZStack {
                Circle()
                    .fill(transactionTypeColor)
                    .frame(width: 80, height: 80)
                
                Image(systemName: transactionTypeIcon)
                    .font(.title)
                    .foregroundColor(.white)
            }
            
            // Transaction details
            VStack(alignment: .leading, spacing: 8) {
                Text(transaction.type.displayName)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                if let amount = transaction.amount {
                    Text("\(amount, specifier: "%.4f") ETH")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                }
                
                // Status indicator
                HStack {
                    Image(systemName: transaction.status == .confirmed ? "checkmark.circle.fill" : "clock.circle.fill")
                        .foregroundColor(transactionStatusColor)
                    
                    Text(transaction.status.displayName)
                        .font(.caption)
                        .foregroundColor(transactionStatusColor)
                }
            }
            
            Spacer()
        }
    }
    
    /**
     * Row showing transaction hash with copy functionality
     */
    private var transactionHashRow: some View {
        HStack {
            Text("Hash:")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(formatTransactionHash(transaction.hash))
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            Spacer()
            
            Button("Copy") {
                copyToClipboard(transaction.hash)
            }
            .font(.caption)
            .foregroundColor(.blue)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.tertiarySystemBackground))
        .cornerRadius(8)
    }
    
    // MARK: - Transaction Details View
    
    /**
     * Transaction details and information display
     * Shows comprehensive transaction data and metadata
     */
    private var transactionDetailsView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Transaction Details")
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(spacing: 12) {
                // Transaction type
                DetailRow(
                    icon: "tag",
                    title: "Type",
                    value: transaction.type.displayName,
                    color: .blue
                )
                
                // Amount
                if let amount = transaction.amount {
                    DetailRow(
                        icon: "dollarsign.circle",
                        title: "Amount",
                        value: "\(amount, specifier: "%.4f") ETH",
                        color: .green
                    )
                }
                
                // Timestamp
                DetailRow(
                    icon: "clock",
                    title: "Timestamp",
                    value: transaction.timestamp.formatted(date: .abbreviated, time: .shortened),
                    color: .orange
                )
                
                // From address
                DetailRow(
                    icon: "arrow.up.circle",
                    title: "From",
                    value: formatAddress(transaction.from),
                    color: .red
                )
                
                // To address
                DetailRow(
                    icon: "arrow.down.circle",
                    title: "To",
                    value: formatAddress(transaction.to),
                    color: .purple
                )
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    // MARK: - Status Info View
    
    /**
     * Transaction status and progress information
     * Shows current status and any relevant progress details
     */
    private var statusInfoView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Status Information")
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(spacing: 12) {
                // Status indicator
                HStack {
                    Image(systemName: statusIcon)
                        .foregroundColor(transactionStatusColor)
                        .font(.title2)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text(transaction.status.displayName)
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                        
                        Text(statusDescription)
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                
                // Confirmation count if confirmed
                if transaction.status == .confirmed {
                    HStack {
                        Image(systemName: "checkmark.shield")
                            .foregroundColor(.green)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Confirmations")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.primary)
                            
                            Text("Transaction confirmed on blockchain")
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        
                        Spacer()
                    }
                }
                
                // Pending status if pending
                if transaction.status == .pending {
                    HStack {
                        Image(systemName: "clock.arrow.circlepath")
                            .foregroundColor(.orange)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Processing")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.primary)
                            
                            Text("Transaction is being processed by the network")
                                .font(.caption)
                                .foregroundColor(.secondary)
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
    
    // MARK: - Network Details View
    
    /**
     * Blockchain network details and information
     * Shows network-specific transaction details
     */
    private var networkDetailsView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Network Details")
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(spacing: 12) {
                // Network name
                DetailRow(
                    icon: "network",
                    title: "Network",
                    value: "Ethereum Mainnet",
                    color: .blue
                )
                
                // Block number if available
                if let blockNumber = transaction.blockNumber {
                    DetailRow(
                        icon: "cube",
                        title: "Block Number",
                        value: "#\(blockNumber)",
                        color: .purple
                    )
                }
                
                // Gas used if available
                if let gasUsed = transaction.gasUsed {
                    DetailRow(
                        icon: "fuelpump",
                        title: "Gas Used",
                        value: "\(gasUsed) units",
                        color: .orange
                    )
                }
                
                // Gas price if available
                if let gasPrice = transaction.gasPrice {
                    DetailRow(
                        icon: "dollarsign.circle",
                        title: "Gas Price",
                        value: "\(gasPrice) Gwei",
                        color: .green
                    )
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    // MARK: - Action Buttons View
    
    /**
     * Action buttons for transaction interactions
     * Provides sharing, export, and blockchain viewing options
     */
    private var actionButtonsView: some View {
        VStack(spacing: 12) {
            // Share transaction button
            Button(action: {
                showingShareSheet = true
            }) {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text("Share Transaction")
                }
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
            }
            
            // View on blockchain button
            Button(action: viewOnBlockchain) {
                HStack {
                    Image(systemName: "globe")
                    Text("View on Blockchain")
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
     * Color for transaction type icon background
     * 
     * - Returns: Color appropriate for the transaction type
     */
    private var transactionTypeColor: Color {
        switch transaction.type {
        case .mint: return .green
        case .transfer: return .blue
        case .sale: return .orange
        case .bid: return .purple
        case .cancel: return .red
        }
    }
    
    /**
     * Icon for transaction type
     * 
     * - Returns: String name of the appropriate icon
     */
    private var transactionTypeIcon: String {
        switch transaction.type {
        case .mint: return "plus.circle"
        case .transfer: return "arrow.left.arrow.right"
        case .sale: return "dollarsign.circle"
        case .bid: return "gavel"
        case .cancel: return "xmark.circle"
        }
    }
    
    /**
     * Color for transaction status
     * 
     * - Returns: Color appropriate for the transaction status
     */
    private var transactionStatusColor: Color {
        switch transaction.status {
        case .pending: return .orange
        case .confirmed: return .green
        case .failed: return .red
        }
    }
    
    /**
     * Icon for transaction status
     * 
     * - Returns: String name of the appropriate icon
     */
    private var statusIcon: String {
        switch transaction.status {
        case .pending: return "clock.circle.fill"
        case .confirmed: return "checkmark.circle.fill"
        case .failed: return "xmark.circle.fill"
        }
    }
    
    /**
     * Description for transaction status
     * 
     * - Returns: String description of the current status
     */
    private var statusDescription: String {
        switch transaction.status {
        case .pending: return "Transaction is being processed by the network"
        case .confirmed: return "Transaction has been confirmed and is final"
        case .failed: return "Transaction failed to process"
        }
    }
    
    /**
     * Format transaction hash for display
     * Shows first 8 and last 8 characters with ellipsis
     * 
     * - Parameter hash: Full transaction hash
     * - Returns: Formatted hash string
     */
    private func formatTransactionHash(_ hash: String) -> String {
        guard hash.count >= 16 else { return hash }
        let start = String(hash.prefix(8))
        let end = String(hash.suffix(8))
        return "\(start)...\(end)"
    }
    
    /**
     * Format wallet address for display
     * Shows first 6 and last 4 characters with ellipsis
     * 
     * - Parameter address: Full wallet address
     * - Returns: Formatted address string
     */
    private func formatAddress(_ address: String) -> String {
        guard address.count >= 10 else { return address }
        let start = String(address.prefix(6))
        let end = String(address.suffix(4))
        return "\(start)...\(end)"
    }
    
    /**
     * Copy transaction hash to clipboard
     * 
     * - Parameter hash: Hash to copy
     */
    private func copyToClipboard(_ hash: String) {
        UIPasteboard.general.string = hash
        // Could show a toast notification here
    }
    
    /**
     * Open transaction on blockchain explorer
     * Navigates to external blockchain viewer
     */
    private func viewOnBlockchain() {
        let urlString = "https://etherscan.io/tx/\(transaction.hash)"
        if let url = URL(string: urlString) {
            UIApplication.shared.open(url)
        }
    }
}

// MARK: - Detail Row Component

/**
 * Detail row component for displaying transaction information
 * Shows icon, title, and value with color theming
 */
struct DetailRow: View {
    
    /// Icon name for the row
    let icon: String
    
    /// Title for the information
    let title: String
    
    /// Value to display
    let value: String
    
    /// Color theme for the row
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

// MARK: - Network Info Card Component

/**
 * Network information card component
 * Shows blockchain network details in a compact format
 */
struct NetworkInfoCard: View {
    
    /// Network name
    let networkName: String
    
    /// Network status
    let status: String
    
    /// Network icon
    let icon: String
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(.blue)
                .font(.title2)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(networkName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                Text(status)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
                .font(.title3)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Share Sheet

/**
 * Share sheet for sharing transaction information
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
    TransactionDetailView(transaction: Transaction.sampleData[0])
}
