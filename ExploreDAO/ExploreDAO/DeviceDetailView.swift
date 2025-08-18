import SwiftUI

/**
 * ExploreDAO Device Detail View
 * 
 * Comprehensive interface for displaying detailed device information and management.
 * This view provides users with complete device details, connection status,
 * capabilities, and management options for Bluetooth devices in the ExploreDAO ecosystem.
 * 
 * Core Features:
 * - Detailed device information display
 * - Connection status monitoring and management
 * - Device capabilities and specifications
 * - Connection options and data transfer
 * - Device management actions
 * - Real-time status updates
 * 
 * Architecture:
 * - SwiftUI for modern, declarative UI
 * - EnvironmentObject for BluetoothManager integration
 * - Sheet presentations for modal interactions
 * - Reactive updates for device state changes
 * - Scrollable layout for comprehensive information
 * 
 * Founded: January 8th, 2022
 * Version: 1.0.0
 * 
 * @author ExploreDAO Team
 * @since January 2022
 */
struct DeviceDetailView: View {
    
    // MARK: - Properties
    
    /// Device data to display and manage
    let device: Device
    
    /// Bluetooth manager for device operations
    @EnvironmentObject var bluetoothManager: BluetoothManager
    
    /// Environment dismiss action
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - State Properties
    
    /// Whether to show connection options sheet
    @State private var showingConnectionOptions = false
    
    /// Whether to show data transfer sheet
    @State private var showingDataTransfer = false
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Device header with icon and status
                    deviceHeaderView
                    
                    // Device information and specifications
                    deviceInfoView
                    
                    // Connection status and details
                    connectionStatusView
                    
                    // Device capabilities and features
                    deviceCapabilitiesView
                    
                    // Action buttons for device management
                    actionButtonsView
                }
                .padding()
            }
            .navigationTitle("Device Details")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("Done") {
                    dismiss()
                }
            )
            .background(Color(.systemBackground))
        }
        .sheet(isPresented: $showingConnectionOptions) {
            ConnectionOptionsView(device: device)
        }
        .sheet(isPresented: $showingDataTransfer) {
            DataTransferView(device: device)
        }
    }
    
    // MARK: - Device Header View
    
    /**
     * Device header with icon, name, and connection status
     * Provides visual identification and basic status information
     */
    private var deviceHeaderView: some View {
        VStack(spacing: 16) {
            // Device icon and basic information
            deviceBasicInfoRow
            
            // Device address with copy functionality
            deviceAddressRow
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    /**
     * Row showing device icon, name, type, and connection status
     */
    private var deviceBasicInfoRow: some View {
        HStack {
            // Device type icon
            ZStack {
                Circle()
                    .fill(deviceTypeColor)
                    .frame(width: 80, height: 80)
                
                Image(systemName: device.type.iconName)
                    .font(.title)
                    .foregroundColor(.white)
            }
            
            // Device details
            VStack(alignment: .leading, spacing: 8) {
                Text(device.name)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text(device.type.displayName)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                // Connection status indicator
                HStack {
                    Image(systemName: device.isConnected ? "link.circle.fill" : "link.circle")
                        .foregroundColor(device.isConnected ? .green : .gray)
                    
                    Text(device.isConnected ? "Connected" : "Disconnected")
                        .font(.caption)
                        .foregroundColor(device.isConnected ? .green : .gray)
                }
            }
            
            Spacer()
        }
    }
    
    /**
     * Row showing device address with copy functionality
     */
    private var deviceAddressRow: some View {
        HStack {
            Text("Address:")
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(device.address)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.primary)
            
            Spacer()
            
            Button("Copy") {
                copyToClipboard(device.address)
            }
            .font(.caption)
            .foregroundColor(.blue)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(Color(.tertiarySystemBackground))
        .cornerRadius(8)
    }
    
    // MARK: - Device Info View
    
    /**
     * Device information and specifications display
     * Shows technical details and device properties
     */
    private var deviceInfoView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Device Information")
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(spacing: 12) {
                // Device type and manufacturer
                InfoCard(
                    icon: "tag",
                    title: "Device Type",
                    value: device.type.displayName,
                    color: .blue
                )
                
                // Signal strength
                InfoCard(
                    icon: "antenna.radiowaves.left.and.right",
                    title: "Signal Strength",
                    value: "\(device.signalStrength) dBm",
                    color: .green
                )
                
                // Last seen timestamp
                InfoCard(
                    icon: "clock",
                    title: "Last Seen",
                    value: device.lastSeen.formatted(date: .abbreviated, time: .shortened),
                    color: .orange
                )
                
                // Battery level if available
                if let batteryLevel = device.batteryLevel {
                    InfoCard(
                        icon: "battery.100",
                        title: "Battery Level",
                        value: "\(Int(batteryLevel * 100))%",
                        color: batteryLevel > 0.2 ? .green : .red
                    )
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    // MARK: - Connection Status View
    
    /**
     * Connection status and details display
     * Shows current connection state and performance metrics
     */
    private var connectionStatusView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Connection Status")
                .font(.headline)
                .foregroundColor(.primary)
            
            VStack(spacing: 12) {
                // Connection state
                HStack {
                    Image(systemName: device.isConnected ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(device.isConnected ? .green : .red)
                    
                    VStack(alignment: .leading, spacing: 2) {
                        Text(device.isConnected ? "Connected" : "Disconnected")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .foregroundColor(.primary)
                        
                        Text(device.isConnected ? "Device is ready for communication" : "Device is not available")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                }
                
                // Connection quality if connected
                if device.isConnected {
                    HStack {
                        Image(systemName: "speedometer")
                            .foregroundColor(.blue)
                        
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Connection Quality")
                                .font(.subheadline)
                                .fontWeight(.medium)
                                .foregroundColor(.primary)
                            
                            Text(connectionQualityDescription)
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
    
    // MARK: - Device Capabilities View
    
    /**
     * Device capabilities and features display
     * Shows what the device can do and its supported features
     */
    private var deviceCapabilitiesView: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Device Capabilities")
                .font(.headline)
                .foregroundColor(.primary)
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(device.capabilities, id: \.self) { capability in
                    CapabilityRow(capability: capability)
                }
            }
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(16)
    }
    
    // MARK: - Action Buttons View
    
    /**
     * Action buttons for device management
     * Provides connection, data transfer, and management options
     */
    private var actionButtonsView: some View {
        VStack(spacing: 12) {
            if device.isConnected {
                // Connected device actions
                Button(action: {
                    showingDataTransfer = true
                }) {
                    HStack {
                        Image(systemName: "arrow.up.arrow.down")
                        Text("Data Transfer")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                
                Button(action: disconnectDevice) {
                    HStack {
                        Image(systemName: "link.badge.minus")
                        Text("Disconnect")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
            } else {
                // Disconnected device actions
                Button(action: {
                    showingConnectionOptions = true
                }) {
                    HStack {
                        Image(systemName: "link.badge.plus")
                        Text("Connect")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.green)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
            }
            
            // Device information button
            Button(action: {
                // Show additional device information
            }) {
                HStack {
                    Image(systemName: "info.circle")
                    Text("More Information")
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
    
    /**
     * Human-readable description of connection quality
     * Based on signal strength and connection stability
     * 
     * - Returns: String description of connection quality
     */
    private var connectionQualityDescription: String {
        if device.signalStrength > -50 {
            return "Excellent - Strong signal"
        } else if device.signalStrength > -70 {
            return "Good - Stable connection"
        } else if device.signalStrength > -85 {
            return "Fair - Moderate signal"
        } else {
            return "Poor - Weak signal"
        }
    }
    
    /**
     * Copy device address to clipboard
     * 
     * - Parameter address: Address to copy
     */
    private func copyToClipboard(_ address: String) {
        UIPasteboard.general.string = address
        // Could show a toast notification here
    }
    
    /**
     * Disconnect from the device
     * Initiates device disconnection process
     */
    private func disconnectDevice() {
        bluetoothManager.disconnectFromDevice(device)
        dismiss()
    }
}

// MARK: - Info Card Component

/**
 * Information card component for displaying device properties
 * Shows icon, title, and value with color theming
 */
struct InfoCard: View {
    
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

// MARK: - Capability Row Component

/**
 * Capability row component for displaying device features
 * Shows capability information with visual styling
 */
struct CapabilityRow: View {
    
    /// Device capability to display
    let capability: DeviceCapability
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: capability.iconName)
                .foregroundColor(Color(hex: capability.color))
                .frame(width: 20)
            
            Text(capability.displayName)
                .font(.caption)
                .foregroundColor(.primary)
            
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(Color(.tertiarySystemBackground))
        .cornerRadius(8)
    }
}

// MARK: - Connection Options View

/**
 * Connection options view for device management
 * Provides connection configuration and options
 */
struct ConnectionOptionsView: View {
    
    /// Device to configure connection for
    let device: Device
    
    /// Environment dismiss action
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Connection Options")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Configure connection settings for \(device.name)")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                // Connection options would go here
                Text("Connection configuration options will be implemented here")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Button("Done") {
                    dismiss()
                }
                .padding(.horizontal, 32)
                .padding(.vertical, 12)
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
            .padding()
            .navigationTitle("Connection Options")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("Cancel") {
                    dismiss()
                }
            )
        }
    }
}

// MARK: - Data Transfer View

/**
 * Data transfer view for connected devices
 * Provides data sharing and transfer functionality
 */
struct DataTransferView: View {
    
    /// Device for data transfer
    let device: Device
    
    /// Environment dismiss action
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Data Transfer")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Share data with \(device.name)")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
                
                // Data transfer options would go here
                Text("Data transfer functionality will be implemented here")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Button("Done") {
                    dismiss()
                }
                .padding(.horizontal, 32)
                .padding(.vertical, 12)
                .background(Color.blue)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
            .padding()
            .navigationTitle("Data Transfer")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("Cancel") {
                    dismiss()
                }
            )
        }
    }
}

// MARK: - Preview

#Preview {
    DeviceDetailView(device: Device.sampleData[0])
        .environmentObject(BluetoothManager())
}
