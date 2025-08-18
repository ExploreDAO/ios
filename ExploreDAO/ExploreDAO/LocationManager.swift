import Foundation
import CoreLocation
import Combine

/**
 * ExploreDAO Location Manager
 * 
 * Manages GPS location services and location discovery functionality
 * for the ExploreDAO app. This manager handles location permissions,
 * continuous location updates, and location-based discovery features.
 * 
 * Core Features:
 * - GPS location tracking and monitoring
 * - Location permission management
 * - Location accuracy assessment
 * - Distance calculations and geofencing
 * - Location discovery session management
 * - Background location updates
 * 
 * Architecture:
 * - Uses CoreLocation framework for GPS functionality
 * - Combine for reactive programming and data flow
 * - ObservableObject for SwiftUI integration
 * - Location accuracy filtering and validation
 * 
 * Founded: January 8th, 2022
 * Version: 1.0.0
 * 
 * @author ExploreDAO Team
 * @since January 2022
 */
class LocationManager: NSObject, ObservableObject {
    
    // MARK: - Published Properties
    
    /// Current GPS location coordinates
    @Published var currentLocation: CLLocation?
    
    /// Whether location services are enabled
    @Published var isLocationEnabled = false
    
    /// Whether the app has location permission
    @Published var hasLocationPermission = false
    
    /// Current location accuracy in meters
    @Published var locationAccuracy: CLLocationAccuracy = 0
    
    /// Whether location discovery is currently active
    @Published var isDiscovering = false
    
    /// List of discovered locations
    @Published var discoveredLocations: [Location] = []
    
    /// Current discovery session
    @Published var currentDiscoverySession: DiscoverySession?
    
    /// Location authorization status
    @Published var authorizationStatus: CLAuthorizationStatus = .notDetermined
    
    // MARK: - Private Properties
    
    /// Core Location manager instance
    private let locationManager = CLLocationManager()
    
    /// Combine cancellables for cleanup
    private var cancellables = Set<AnyCancellable>()
    
    /// Location accuracy threshold for valid discoveries
    private let accuracyThreshold: CLLocationAccuracy = 10.0 // 10 meters
    
    /// Minimum distance between discoveries to avoid duplicates
    private let minimumDiscoveryDistance: CLLocationDistance = 50.0 // 50 meters
    
    /// Timer for discovery sessions
    private var discoveryTimer: Timer?
    
    // MARK: - Initialization
    
    /**
     * Initialize the location manager
     * Sets up CoreLocation and configures default settings
     */
    override init() {
        super.init()
        setupLocationManager()
        setupBindings()
    }
    
    deinit {
        stopLocationUpdates()
        discoveryTimer?.invalidate()
    }
    
    // MARK: - Setup Methods
    
    /**
     * Configure the CoreLocation manager
     * Sets up accuracy, activity type, and other settings
     */
    private func setupLocationManager() {
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.distanceFilter = 5.0 // Update every 5 meters
        locationManager.activityType = .fitness
        locationManager.allowsBackgroundLocationUpdates = true
        locationManager.pausesLocationUpdatesAutomatically = false
    }
    
    /**
     * Set up Combine bindings for reactive updates
     * Connects published properties to UI updates
     */
    private func setupBindings() {
        // Update location accuracy when location changes
        $currentLocation
            .compactMap { $0 }
            .map { $0.horizontalAccuracy }
            .assign(to: \.locationAccuracy, on: self)
            .store(in: &cancellables)
        
        // Update location enabled status
        $currentLocation
            .map { $0 != nil }
            .assign(to: \.isLocationEnabled, on: self)
            .store(in: &cancellables)
    }
    
    // MARK: - Public Methods
    
    /**
     * Request location permission from the user
     * Shows permission dialog and handles user response
     */
    func requestLocationPermission() {
        switch authorizationStatus {
        case .notDetermined:
            locationManager.requestWhenInUseAuthorization()
        case .restricted, .denied:
            // Handle denied permission
            hasLocationPermission = false
        case .authorizedWhenInUse, .authorizedAlways:
            hasLocationPermission = true
            startLocationUpdates()
        @unknown default:
            break
        }
    }
    
    /**
     * Start continuous location updates
     * Begins monitoring user location for discoveries
     */
    func startLocationUpdates() {
        guard hasLocationPermission else {
            requestLocationPermission()
            return
        }
        
        locationManager.startUpdatingLocation()
        locationManager.startMonitoringSignificantLocationChanges()
    }
    
    /**
     * Stop location updates
     * Ceases GPS monitoring to save battery
     */
    func stopLocationUpdates() {
        locationManager.stopUpdatingLocation()
        locationManager.stopMonitoringSignificantLocationChanges()
    }
    
    /**
     * Start a new location discovery session
     * Begins actively looking for new locations
     */
    func startDiscovery() {
        guard isLocationEnabled else {
            requestLocationPermission()
            return
        }
        
        isDiscovering = true
        currentDiscoverySession = DiscoverySession(
            startTime: Date(),
            locations: [],
            devices: [],
            totalDistance: 0.0,
            isActive: true
        )
        
        // Start discovery timer
        discoveryTimer = Timer.scheduledTimer(withTimeInterval: 30.0, repeats: true) { [weak self] _ in
            self?.processDiscoverySession()
        }
    }
    
    /**
     * Stop the current discovery session
     * Ends active location hunting
     */
    func stopDiscovery() {
        isDiscovering = false
        discoveryTimer?.invalidate()
        discoveryTimer = nil
        
        if let session = currentDiscoverySession {
            session.endTime = Date()
            session.isActive = false
            processDiscoverySession()
        }
    }
    
    /**
     * Get current location accuracy as a human-readable string
     * 
     * - Returns: String describing location accuracy
     */
    func getLocationAccuracy() -> String {
        if locationAccuracy <= 5 {
            return "Excellent"
        } else if locationAccuracy <= 10 {
            return "Good"
        } else if locationAccuracy <= 20 {
            return "Fair"
        } else {
            return "Poor"
        }
    }
    
    /**
     * Calculate distance between two coordinates
     * 
     * - Parameter from: Starting coordinate
     * - Parameter to: Ending coordinate
     * - Returns: Distance in meters
     */
    func calculateDistance(from: CLLocationCoordinate2D, to: CLLocationCoordinate2D) -> CLLocationDistance {
        let fromLocation = CLLocation(latitude: from.latitude, longitude: from.longitude)
        let toLocation = CLLocation(latitude: to.latitude, longitude: to.longitude)
        return fromLocation.distance(from: toLocation)
    }
    
    /**
     * Check if a location is within discovery range
     * 
     * - Parameter location: Location to check
     * - Parameter range: Discovery range in meters
     * - Returns: Whether location is in range
     */
    func isLocationInRange(_ location: Location, range: CLLocationDistance) -> Bool {
        guard let currentLocation = currentLocation else { return false }
        
        let distance = currentLocation.distance(from: CLLocation(
            latitude: location.latitude,
            longitude: location.longitude
        ))
        
        return distance <= range
    }
    
    // MARK: - Private Methods
    
    /**
     * Process the current discovery session
     * Analyzes discovered locations and generates insights
     */
    private func processDiscoverySession() {
        guard let session = currentDiscoverySession else { return }
        
        // Calculate total distance traveled
        var totalDistance: CLLocationDistance = 0
        var previousLocation: CLLocation?
        
        for location in session.locations {
            if let prev = previousLocation {
                let current = CLLocation(latitude: location.latitude, longitude: location.longitude)
                totalDistance += prev.distance(from: current)
            }
            previousLocation = CLLocation(latitude: location.latitude, longitude: location.longitude)
        }
        
        // Update session with calculated data
        currentDiscoverySession?.totalDistance = totalDistance
        
        // Generate discovery insights
        generateDiscoveryInsights()
    }
    
    /**
     * Generate insights from discovery session
     * Creates analytics and recommendations
     */
    private func generateDiscoveryInsights() {
        guard let session = currentDiscoverySession else { return }
        
        // Calculate discovery rate
        let duration = session.endTime?.timeIntervalSince(session.startTime) ?? 0
        let discoveriesPerHour = duration > 0 ? Double(session.locations.count) / (duration / 3600) : 0
        
        // Log insights
        print("Discovery Session Insights:")
        print("- Duration: \(Int(duration / 60)) minutes")
        print("- Locations: \(session.locations.count)")
        print("- Distance: \(String(format: "%.1f", session.totalDistance)) meters")
        print("- Rate: \(String(format: "%.1f", discoveriesPerHour)) discoveries/hour")
    }
    
    /**
     * Validate location accuracy for discovery
     * Ensures only high-quality locations are recorded
     * 
     * - Parameter location: Location to validate
     * - Returns: Whether location meets accuracy requirements
     */
    private func isValidLocationForDiscovery(_ location: CLLocation) -> Bool {
        return location.horizontalAccuracy <= accuracyThreshold
    }
    
    /**
     * Check if location is too close to existing discoveries
     * Prevents duplicate discoveries in the same area
     * 
     * - Parameter location: New location to check
     * - Returns: Whether location is sufficiently distant
     */
    private func isLocationSufficientlyDistant(_ location: CLLocation) -> Bool {
        for discoveredLocation in discoveredLocations {
            let distance = location.distance(from: CLLocation(
                latitude: discoveredLocation.latitude,
                longitude: discoveredLocation.longitude
            ))
            
            if distance < minimumDiscoveryDistance {
                return false
            }
        }
        return true
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationManager: CLLocationManagerDelegate {
    
    /**
     * Handle location permission changes
     * Updates app state based on permission status
     */
    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        authorizationStatus = manager.authorizationStatus
        
        switch authorizationStatus {
        case .authorizedWhenInUse, .authorizedAlways:
            hasLocationPermission = true
            startLocationUpdates()
        case .denied, .restricted:
            hasLocationPermission = false
            stopLocationUpdates()
        case .notDetermined:
            break
        @unknown default:
            break
        }
    }
    
    /**
     * Handle new location updates
     * Processes GPS data and updates app state
     */
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        // Update current location
        currentLocation = location
        
        // Check if location is valid for discovery
        if isValidLocationForDiscovery(location) && isLocationSufficientlyDistant(location) {
            // Create new location discovery
            let newLocation = Location(
                name: "Discovered Location",
                description: "Automatically discovered location",
                latitude: location.coordinate.latitude,
                longitude: location.coordinate.longitude,
                address: "GPS Coordinates",
                discoveredBy: "Current User"
            )
            
            discoveredLocations.append(newLocation)
            
            // Update discovery session
            currentDiscoverySession?.locations.append(newLocation)
        }
    }
    
    /**
     * Handle location manager errors
     * Logs errors and provides user feedback
     */
    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("Location Manager Error: \(error.localizedDescription)")
        
        // Handle specific error types
        if let clError = error as? CLError {
            switch clError.code {
            case .denied:
                hasLocationPermission = false
            case .locationUnknown:
                // Temporary error, continue trying
                break
            default:
                break
            }
        }
    }
}

// MARK: - Discovery Session Model

/**
 * Represents a location discovery session
 * Tracks the progress and results of location hunting
 */
struct DiscoverySession {
    
    /// When the session started
    var startTime: Date
    
    /// When the session ended (nil if active)
    var endTime: Date?
    
    /// Locations discovered during the session
    var locations: [Location]
    
    /// Devices encountered during the session
    var devices: [Device]
    
    /// Total distance traveled during the session
    var totalDistance: CLLocationDistance
    
    /// Whether the session is currently active
    var isActive: Bool
    
    /// Session duration in seconds
    var duration: TimeInterval {
        endTime?.timeIntervalSince(startTime) ?? Date().timeIntervalSince(startTime)
    }
    
    /// Number of discoveries per hour
    var discoveriesPerHour: Double {
        let hours = duration / 3600
        return hours > 0 ? Double(locations.count) / hours : 0
    }
}
