import Foundation
import CoreBluetooth
import Combine

/**
 * ExploreDAO Bluetooth Manager
 * 
 * Manages Bluetooth Low Energy (BLE) communication for the ExploreDAO app.
 * This manager handles device discovery, connection management, and data
 * exchange between nearby users for social features and location sharing.
 * 
 * Core Features:
 * - BLE device scanning and discovery
 * - Device connection and pairing
 * - Data transmission and reception
 * - Connection state management
 * - Battery level monitoring
 * - Signal strength assessment
 * 
 * Architecture:
 * - Uses CoreBluetooth framework for BLE functionality
 * - Combine for reactive programming and data flow
 * - ObservableObject for SwiftUI integration
 * - Central and peripheral role support
 * - Secure data exchange protocols
 * 
 * Founded: January 8th, 2022
 * Version: 1.0.0
 * 
 * @author ExploreDAO Team
 * @since January 2022
 */
class BluetoothManager: NSObject, ObservableObject {
    
    // MARK: - Published Properties
    
    /// Whether Bluetooth is currently enabled
    @Published var isBluetoothEnabled = false
    
    /// Whether the app has Bluetooth permission
    @Published var hasBluetoothPermission = false
    
    /// Currently connected devices
    @Published var connectedDevices: [Device] = []
    
    /// Available devices for connection
    @Published var availableDevices: [Device] = []
    
    /// Whether device scanning is active
    @Published var isScanning = false
    
    /// Current Bluetooth state
    @Published var bluetoothState: CBManagerState = .unknown
    
    /// Connection status for UI updates
    @Published var connectionStatus: ConnectionStatus = .disconnected
    
    // MARK: - Private Properties
    
    /// Core Bluetooth central manager
    private var centralManager: CBCentralManager?
    
    /// Core Bluetooth peripheral manager
    private var peripheralManager: CBPeripheralManager?
    
    /// Combine cancellables for cleanup
    private var cancellables = Set<AnyCancellable>()
    
    /// Timer for periodic device updates
    private var deviceUpdateTimer: Timer?
    
    /// Maximum number of simultaneous connections
    private let maxConnections = 5
    
    /// Service UUID for ExploreDAO app
    private let serviceUUID = CBUUID(string: "12345678-1234-1234-1234-123456789ABC")
    
    /// Characteristic UUID for location data
    private let locationCharacteristicUUID = CBUUID(string: "87654321-4321-4321-4321-CBA987654321")
    
    /// Characteristic UUID for NFT data
    private let nftCharacteristicUUID = CBUUID(string: "11111111-2222-3333-4444-555555555555")
    
    // MARK: - Initialization
    
    /**
     * Initialize the Bluetooth manager
     * Sets up CoreBluetooth managers and configures default settings
     */
    override init() {
        super.init()
        setupBluetoothManagers()
        setupBindings()
    }
    
    deinit {
        stopScanning()
        disconnectAllDevices()
        deviceUpdateTimer?.invalidate()
    }
    
    // MARK: - Setup Methods
    
    /**
     * Set up CoreBluetooth managers
     * Initializes central and peripheral managers with proper configuration
     */
    private func setupBluetoothManagers() {
        // Initialize central manager for discovering and connecting to devices
        centralManager = CBCentralManager(delegate: self, queue: nil)
        
        // Initialize peripheral manager for advertising and accepting connections
        peripheralManager = CBPeripheralManager(delegate: self, queue: nil)
    }
    
    /**
     * Set up Combine bindings for reactive updates
     * Connects published properties to UI updates
     */
    private func setupBindings() {
        // Update connection status based on connected devices
        $connectedDevices
            .map { devices in
                if devices.isEmpty {
                    return .disconnected
                } else if devices.count >= self.maxConnections {
                    return .maxConnections
                } else {
                    return .connected
                }
            }
            .assign(to: \.connectionStatus, on: self)
            .store(in: &cancellables)
        
        // Update Bluetooth enabled status
        $bluetoothState
            .map { $0 == .poweredOn }
            .assign(to: \.isBluetoothEnabled, on: self)
            .store(in: &cancellables)
    }
    
    // MARK: - Public Methods
    
    /**
     * Request Bluetooth permission from the user
     * Shows permission dialog and handles user response
     */
    func requestBluetoothPermission() {
        guard let centralManager = centralManager else { return }
        
        switch centralManager.state {
        case .poweredOn:
            hasBluetoothPermission = true
            startScanning()
        case .poweredOff:
            hasBluetoothPermission = false
            // Prompt user to enable Bluetooth
            break
        case .unauthorized:
            hasBluetoothPermission = false
            // Handle unauthorized state
            break
        case .unsupported:
            hasBluetoothPermission = false
            // Handle unsupported state
            break
        case .unknown, .resetting:
            // Wait for state to resolve
            break
        @unknown default:
            break
        }
    }
    
    /**
     * Start scanning for nearby Bluetooth devices
     * Discovers devices that are advertising ExploreDAO services
     */
    func startScanning() {
        guard let centralManager = centralManager,
              centralManager.state == .poweredOn,
              !isScanning else { return }
        
        isScanning = true
        
        // Start scanning with specific service UUID
        centralManager.scanForPeripherals(
            withServices: [serviceUUID],
            options: [CBCentralManagerScanOptionAllowDuplicatesKey: false]
        )
        
        // Stop scanning after 30 seconds to save battery
        DispatchQueue.main.asyncAfter(deadline: .now() + 30) { [weak self] in
            self?.stopScanning()
        }
    }
    
    /**
     * Stop scanning for devices
     * Ceases device discovery to save battery
     */
    func stopScanning() {
        guard let centralManager = centralManager else { return }
        
        centralManager.stopScan()
        isScanning = false
    }
    
    /**
     * Connect to a specific Bluetooth device
     * Establishes connection and begins data exchange
     * 
     * - Parameter device: Device to connect to
     */
    func connectToDevice(_ device: Device) {
        guard let centralManager = centralManager,
              centralManager.state == .poweredOn,
              connectedDevices.count < maxConnections else { return }
        
        // Find the peripheral for this device
        guard let peripheral = findPeripheral(for: device) else {
            print("Peripheral not found for device: \(device.name)")
            return
        }
        
        // Connect to the peripheral
        centralManager.connect(peripheral, options: nil)
        
        // Update device connection status
        if let index = availableDevices.firstIndex(where: { $0.id == device.id }) {
            availableDevices[index].isConnected = true
        }
    }
    
    /**
     * Disconnect from a specific device
     * Ends connection and cleans up resources
     * 
     * - Parameter device: Device to disconnect from
     */
    func disconnectFromDevice(_ device: Device) {
        guard let centralManager = centralManager else { return }
        
        // Find the peripheral for this device
        guard let peripheral = findPeripheral(for: device) else { return }
        
        // Disconnect from the peripheral
        centralManager.cancelPeripheralConnection(peripheral)
        
        // Remove device from connected list
        connectedDevices.removeAll { $0.id == device.id }
        
        // Update device connection status
        if let index = availableDevices.firstIndex(where: { $0.id == device.id }) {
            availableDevices[index].isConnected = false
        }
    }
    
    /**
     * Disconnect from all connected devices
     * Cleans up all active connections
     */
    func disconnectAllDevices() {
        for device in connectedDevices {
            disconnectFromDevice(device)
        }
    }
    
    /**
     * Send location data to connected devices
     * Shares current location with nearby users
     * 
     * - Parameter location: Location data to share
     */
    func shareLocation(_ location: Location) {
        guard !connectedDevices.isEmpty else { return }
        
        // Convert location to data
        guard let locationData = encodeLocation(location) else { return }
        
        // Send to all connected devices
        for device in connectedDevices {
            sendData(locationData, to: device, characteristic: locationCharacteristicUUID)
        }
    }
    
    /**
     * Send NFT data to connected devices
     * Shares NFT information with nearby users
     * 
     * - Parameter nft: NFT data to share
     */
    func shareNFT(_ nft: NFT) {
        guard !connectedDevices.isEmpty else { return }
        
        // Convert NFT to data
        guard let nftData = encodeNFT(nft) else { return }
        
        // Send to all connected devices
        for device in connectedDevices {
            sendData(nftData, to: device, characteristic: nftCharacteristicUUID)
        }
    }
    
    /**
     * Get device signal strength
     * 
     * - Parameter device: Device to check
     * - Returns: Signal strength in dBm (negative values, closer to 0 is stronger)
     */
    func getDeviceSignalStrength(for device: Device) -> Int {
        // This would typically be obtained from CoreBluetooth RSSI values
        // For now, return a mock value
        return Int.random(in: -80...(-30))
    }
    
    /**
     * Get device battery level
     * 
     * - Parameter device: Device to check
     * - Returns: Battery level as percentage (0-100)
     */
    func getDeviceBatteryLevel(for device: Device) -> Int? {
        // This would typically be obtained from device characteristics
        // For now, return a mock value
        return Int.random(in: 20...100)
    }
    
    // MARK: - Private Methods
    
    /**
     * Find CoreBluetooth peripheral for a device
     * 
     * - Parameter device: Device to find peripheral for
     * - Returns: CBPeripheral if found, nil otherwise
     */
    private func findPeripheral(for device: Device) -> CBPeripheral? {
        // This would typically maintain a mapping between devices and peripherals
        // For now, return nil as this is a simplified implementation
        return nil
    }
    
    /**
     * Encode location data for transmission
     * 
     * - Parameter location: Location to encode
     * - Returns: Data representation of location
     */
    private func encodeLocation(_ location: Location) -> Data? {
        let encoder = JSONEncoder()
        return try? encoder.encode(location)
    }
    
    /**
     * Encode NFT data for transmission
     * 
     * - Parameter nft: NFT to encode
     * - Returns: Data representation of NFT
     */
    private func encodeNFT(_ nft: NFT) -> Data? {
        let encoder = JSONEncoder()
        return try? encoder.encode(nft)
    }
    
    /**
     * Send data to a specific device
     * 
     * - Parameter data: Data to send
     * - Parameter device: Target device
     * - Parameter characteristic: Characteristic UUID to write to
     */
    private func sendData(_ data: Data, to device: Device, characteristic: CBUUID) {
        // This would typically write to the device's characteristic
        // For now, just log the attempt
        print("Sending \(data.count) bytes to device: \(device.name)")
    }
    
    /**
     * Start periodic device updates
     * Refreshes device information at regular intervals
     */
    private func startDeviceUpdates() {
        deviceUpdateTimer = Timer.scheduledTimer(withTimeInterval: 10.0, repeats: true) { [weak self] _ in
            self?.updateDeviceInformation()
        }
    }
    
    /**
     * Update device information
     * Refreshes signal strength, battery level, and connection status
     */
    private func updateDeviceInformation() {
        // Update signal strength and battery level for all devices
        for i in 0..<availableDevices.count {
            let signalStrength = getDeviceSignalStrength(for: availableDevices[i])
            let batteryLevel = getDeviceBatteryLevel(for: availableDevices[i])
            
            // Update device last seen time
            availableDevices[i].lastSeen = Date()
        }
        
        // Update connected devices
        for i in 0..<connectedDevices.count {
            let signalStrength = getDeviceSignalStrength(for: connectedDevices[i])
            let batteryLevel = getDeviceBatteryLevel(for: connectedDevices[i])
            
            // Update device last seen time
            connectedDevices[i].lastSeen = Date()
        }
    }
}

// MARK: - CBCentralManagerDelegate

extension BluetoothManager: CBCentralManagerDelegate {
    
    /**
     * Handle Bluetooth state changes
     * Updates app state based on Bluetooth availability
     */
    func centralManagerDidUpdateState(_ central: CBCentralManager) {
        DispatchQueue.main.async {
            self.bluetoothState = central.state
            
            switch central.state {
            case .poweredOn:
                self.hasBluetoothPermission = true
                self.startDeviceUpdates()
            case .poweredOff:
                self.hasBluetoothPermission = false
                self.stopScanning()
                self.disconnectAllDevices()
            case .unauthorized:
                self.hasBluetoothPermission = false
            case .unsupported:
                self.hasBluetoothPermission = false
            case .unknown, .resetting:
                break
            @unknown default:
                break
            }
        }
    }
    
    /**
     * Handle discovered peripherals
     * Adds new devices to the available devices list
     */
    func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral, advertisementData: [String : Any], rssi RSSI: NSNumber) {
        // Create device from discovered peripheral
        let device = Device(
            name: peripheral.name ?? "Unknown Device",
            type: .smartphone, // Default type, could be determined from advertisement data
            capabilities: [.locationSharing, .nftTrading]
        )
        
        // Add to available devices if not already present
        if !availableDevices.contains(where: { $0.id == device.id }) {
            availableDevices.append(device)
        }
    }
    
    /**
     * Handle successful connections
     * Updates device connection status and begins data exchange
     */
    func centralManager(_ central: CBCentralManager, didConnect peripheral: CBPeripheral) {
        // Find the device for this peripheral
        guard let deviceIndex = availableDevices.firstIndex(where: { $0.name == peripheral.name }) else { return }
        
        let device = availableDevices[deviceIndex]
        device.isConnected = true
        
        // Move to connected devices
        connectedDevices.append(device)
        availableDevices.remove(at: deviceIndex)
        
        // Begin discovering services
        peripheral.discoverServices([serviceUUID])
    }
    
    /**
     * Handle disconnections
     * Updates device connection status and cleans up resources
     */
    func centralManager(_ central: CBCentralManager, didDisconnectPeripheral peripheral: CBPeripheral, error: Error?) {
        // Find the device for this peripheral
        guard let deviceIndex = connectedDevices.firstIndex(where: { $0.name == peripheral.name }) else { return }
        
        let device = connectedDevices[deviceIndex]
        device.isConnected = false
        
        // Move back to available devices
        availableDevices.append(device)
        connectedDevices.remove(at: deviceIndex)
        
        if let error = error {
            print("Disconnected from \(device.name) with error: \(error.localizedDescription)")
        }
    }
    
    /**
     * Handle connection failures
     * Logs errors and provides user feedback
     */
    func centralManager(_ central: CBCentralManager, didFailToConnect peripheral: CBPeripheral, error: Error?) {
        print("Failed to connect to \(peripheral.name ?? "Unknown Device"): \(error?.localizedDescription ?? "Unknown error")")
    }
}

// MARK: - CBPeripheralManagerDelegate

extension BluetoothManager: CBPeripheralManagerDelegate {
    
    /**
     * Handle peripheral manager state changes
     * Updates app state based on peripheral manager availability
     */
    func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
        switch peripheral.state {
        case .poweredOn:
            // Start advertising when peripheral manager is ready
            startAdvertising()
        case .poweredOff:
            // Stop advertising when Bluetooth is off
            stopAdvertising()
        case .unauthorized, .unsupported:
            break
        case .unknown, .resetting:
            break
        @unknown default:
            break
        }
    }
    
    /**
     * Start advertising ExploreDAO services
     * Makes the device discoverable to other users
     */
    private func startAdvertising() {
        guard let peripheralManager = peripheralManager,
              peripheralManager.state == .poweredOn else { return }
        
        // Create advertisement data
        let advertisementData: [String: Any] = [
            CBAdvertisementDataServiceUUIDsKey: [serviceUUID],
            CBAdvertisementDataLocalNameKey: "ExploreDAO User"
        ]
        
        // Start advertising
        peripheralManager.startAdvertising(advertisementData)
    }
    
    /**
     * Stop advertising services
     * Makes the device undiscoverable
     */
    private func stopAdvertising() {
        guard let peripheralManager = peripheralManager else { return }
        peripheralManager.stopAdvertising()
    }
}

// MARK: - Connection Status

/**
 * Represents the current Bluetooth connection status
 * Provides user-friendly status information
 */
enum ConnectionStatus: String, CaseIterable {
    case disconnected = "Disconnected"
    case connected = "Connected"
    case maxConnections = "Max Connections"
    
    /// Display name for UI
    var displayName: String { rawValue }
    
    /// Color for UI representation
    var color: String {
        switch self {
        case .disconnected: return "red"
        case .connected: return "green"
        case .maxConnections: return "orange"
        }
    }
}
