import SwiftUI

/**
 * ExploreDAO Device View
 * 
 * Main interface for Bluetooth device discovery, connection, and management.
 * This view provides users with tools to scan for nearby devices, view
 * connection status, and manage device interactions within the ExploreDAO ecosystem.
 * 
 * Core Features:
 * - Bluetooth device scanning and discovery
 * - Device connection management
 * - Real-time connection status monitoring
 * - Device information display and details
 * - Connection statistics and metrics
 * - Error handling and user feedback
 * 
 * Architecture:
 * - SwiftUI for modern, declarative UI
 * - EnvironmentObject for BluetoothManager integration
 * - Reactive updates for device state changes
 * - Sheet presentations for device details
 * - List-based device management interface
 * 
 * Founded: January 8th, 2022
 * Version: 1.0.0
 * 
 * @author ExploreDAO Team
 * @since January 2022
 */
struct DeviceView: View {
    
    // MARK: - Environment Objects
    
    /// Bluetooth manager for device operations
    @EnvironmentObject var bluetoothManager: BluetoothManager
    
    // MARK: - State Properties
    
    /// Whether to show scan options sheet
    @State private var showingScanOptions = false
    
    /// Currently selected device for details
    @State private var selectedDevice: Device?
    
    /// Whether to show device details sheet
    @State private var showingDeviceDetails = false
    
    /// Whether to show connection error alert
    @State private var showingConnectionError = false
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            VStack(spacing: 0) {
                // Bluetooth status header with controls
                bluetoothStatusHeader
                
                // Device management interface
                if bluetoothManager.discoveredDevices.isEmpty && !bluetoothManager.isScanning {
                    emptyStateView
                } else {
                    deviceListView
                }
            }
            .navigationTitle("Devices")
            .navigationBarTitleDisplayMode(.large)
            .background(Color(.systemBackground))
        }
        .sheet(isPresented: $showingDeviceDetails) {
            if let device = selectedDevice {
                DeviceDetailView(device: device)
            }
        }
        .alert("Connection Error", isPresented: $showingConnectionError) {
            Button("OK") { }
        } message: {
            Text(bluetoothManager.lastError ?? "Unknown error occurred")
        }
        .onChange(of: bluetoothManager.lastError) { error in
            if error != nil {
                showingConnectionError = true
            }
        }
    }
    
    // MARK: - Bluetooth Status Header
    
    /**
     * Header view showing Bluetooth status and scan controls
     * Displays connection statistics and scan button
     */
    private var bluetoothStatusHeader: some View {
        VStack(spacing: 16) {
            // Bluetooth status indicator and scan button
            bluetoothStatusRow
            
            // Connection statistics cards
            connectionStatsRow
        }
        .padding(.vertical)
        .background(Color(.secondarySystemBackground))
    }
    
    /**
     * Row showing Bluetooth status and scan button
     */
    private var bluetoothStatusRow: some View {
        HStack {
            // Bluetooth status icon and text
            bluetoothStatusInfo
            
            Spacer()
            
            // Scan or permission request button
            scanButton
        }
        .padding(.horizontal)
    }
    
    /**
     * Bluetooth status information display
     */
    private var bluetoothStatusInfo: some View {
        HStack {
            Image(systemName: bluetoothManager.isBluetoothEnabled ? "bluetooth" : "bluetooth.slash")
                .font(.title2)
                .foregroundColor(bluetoothManager.isBluetoothEnabled ? .blue : .red)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(bluetoothManager.isBluetoothEnabled ? "Bluetooth Active" : "Bluetooth Inactive")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
                
                Text(bluetoothStateDescription)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    /**
     * Scan button with loading state
     */
    private var scanButton: some View {
        Button(action: {
            if bluetoothManager.isBluetoothEnabled {
                bluetoothManager.startScanning()
            } else {
                bluetoothManager.requestBluetoothPermission()
            }
        }) {
            HStack {
                if bluetoothManager.isScanning {
                    ProgressView()
                        .scaleEffect(0.8)
                        .foregroundColor(.white)
                } else {
                    Image(systemName: "magnifyingglass")
                }
                
                Text(bluetoothManager.isScanning ? "Scanning..." : "Scan")
                    .fontWeight(.medium)
            }
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(bluetoothManager.isBluetoothEnabled ? Color.blue : Color.gray)
            .foregroundColor(.white)
            .cornerRadius(8)
        }
        .disabled(bluetoothManager.isScanning)
    }
    
    /**
     * Row of connection statistics cards
     */
    private var connectionStatsRow: some View {
        HStack(spacing: 20) {
            StatCard(
                title: "Discovered",
                value: "\(bluetoothManager.discoveredDevices.count)",
                icon: "antenna.radiowaves.left.and.right",
                color: .blue
            )
            
            StatCard(
                title: "Connected",
                value: "\(bluetoothManager.connectedDevices.count)",
                icon: "link.circle.fill",
                color: .green
            )
            
            StatCard(
                title: "Available",
                value: "\(bluetoothManager.discoveredDevices.count - bluetoothManager.connectedDevices.count)",
                icon: "plus.circle",
                color: .orange
            )
        }
        .padding(.horizontal)
    }
    
    /**
     * Human-readable description of Bluetooth state
     * 
     * - Returns: String description of current Bluetooth state
     */
    private var bluetoothStateDescription: String {
        switch bluetoothManager.bluetoothState {
        case .poweredOn:
            return "Ready to scan and connect"
        case .poweredOff:
            return "Bluetooth is turned off"
        case .unauthorized:
            return "Permission denied"
        case .unsupported:
            return "Not supported on this device"
        case .resetting:
            return "Bluetooth is resetting"
        case .unknown:
            return "State unknown"
        @unknown default:
            return "Unknown state"
        }
    }
    
    // MARK: - Empty State View
    
    /**
     * View displayed when no devices are discovered
     * Encourages users to start scanning
     */
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            // Bluetooth icon
            Image(systemName: "antenna.radiowaves.left.and.right")
                .font(.system(size: 80))
                .foregroundColor(.secondary)
            
            // Empty state text
            VStack(spacing: 8) {
                Text("No Devices Found")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Start scanning to discover nearby Bluetooth devices")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding(.horizontal, 32)
            
            // Start scan button
            Button("Start Scan") {
                bluetoothManager.startScanning()
            }
            .padding(.horizontal, 24)
            .padding(.vertical, 12)
            .background(Color.blue)
            .foregroundColor(.white)
            .cornerRadius(8)
            
            Spacer()
        }
        .padding()
    }
    
    // MARK: - Device List View
    
    /**
     * List view showing discovered and connected devices
     * Organized into sections for better user experience
     */
    private var deviceListView: some View {
        List {
            // Connected devices section
            if !bluetoothManager.connectedDevices.isEmpty {
                Section("Connected Devices") {
                    ForEach(bluetoothManager.connectedDevices) { device in
                        DeviceRow(device: device, isConnected: true) {
                            selectedDevice = device
                            showingDeviceDetails = true
                        }
                    }
                }
            }
            
            // Available devices section
            Section("Available Devices") {
                ForEach(bluetoothManager.discoveredDevices.filter { !$0.isConnected }) { device in
                    DeviceRow(device: device, isConnected: false) {
                        selectedDevice = device
                        showingDeviceDetails = true
                    }
                }
            }
        }
        .listStyle(InsetGroupedListStyle())
        .refreshable {
            if bluetoothManager.isBluetoothEnabled {
                bluetoothManager.startScanning()
            }
        }
    }
}

// MARK: - Device Row Component

/**
 * Device row component for displaying device information
 * Shows device details, connection status, and action buttons
 */
struct DeviceRow: View {
    
    /// Device data to display
    let device: Device
    
    /// Whether the device is currently connected
    let isConnected: Bool
    
    /// Action to perform when row is tapped
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 16) {
                // Device type icon
                deviceIconView
                
                // Device information
                deviceInfoView
                
                Spacer()
                
                // Connection action button
                connectionActionButton
            }
            .padding(.vertical, 4)
        }
        .buttonStyle(PlainButtonStyle())
    }
    
    /**
     * Device icon with type-based coloring
     */
    private var deviceIconView: some View {
        ZStack {
            Circle()
                .fill(deviceTypeColor)
                .frame(width: 50, height: 50)
            
            Image(systemName: device.type.iconName)
                .font(.title2)
                .foregroundColor(.white)
        }
    }
    
    /**
     * Device information display
     */
    private var deviceInfoView: some View {
        VStack(alignment: .leading, spacing: 4) {
            // Device name and connection status
            HStack {
                Text(device.name)
                    .font(.headline)
                    .foregroundColor(.primary)
                
                Spacer()
                
                // Connection status indicator
                if isConnected {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Color.green)
                            .frame(width: 8, height: 8)
                        Text("Connected")
                            .font(.caption)
                            .foregroundColor(.green)
                    }
                }
            }
            
            // Device type
            Text(device.type.displayName)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            // Device metrics
            HStack {
                // Signal strength
                HStack(spacing: 4) {
                    Image(systemName: "antenna.radiowaves.left.and.right")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text("\(device.signalStrength) dBm")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Last seen timestamp
                HStack(spacing: 4) {
                    Image(systemName: "clock")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    Text(device.lastSeen, style: .relative)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
        }
    }
    
    /**
     * Connection action button (Connect/Disconnect)
     */
    private var connectionActionButton: some View {
        Group {
            if isConnected {
                Button("Disconnect") {
                    // Handle disconnect action
                    // This would typically call bluetoothManager.disconnectFromDevice(device)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.red)
                .foregroundColor(.white)
                .cornerRadius(6)
                .font(.caption)
            } else {
                Button("Connect") {
                    // Handle connect action
                    // This would typically call bluetoothManager.connectToDevice(device)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(6)
                .font(.caption)
            }
        }
    }
    
    /**
     * Color for device type icon background
     * 
     * - Returns: Color appropriate for the device type
     */
    private var deviceTypeColor: Color {
        switch device.type {
        case .smartphone: return .blue
        case .wearable: return .green
        case .beacon: return .orange
        case .sensor: return .purple
        case .unknown: return .gray
        }
    }
}

// MARK: - Statistics Card Component

/**
 * Statistics card component for displaying metrics
 * Shows icon, value, and title in a compact format
 */
struct StatCard: View {
    
    /// Title for the statistic
    let title: String
    
    /// Value to display
    let value: String
    
    /// Icon name for the statistic
    let icon: String
    
    /// Color theme for the card
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            // Icon
            Image(systemName: icon)
                .font(.title2)
                .foregroundColor(color)
            
            // Value
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(.primary)
            
            // Title
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.tertiarySystemBackground))
        .cornerRadius(12)
    }
}

// MARK: - Preview

#Preview {
    DeviceView()
        .environmentObject(BluetoothManager())
}
