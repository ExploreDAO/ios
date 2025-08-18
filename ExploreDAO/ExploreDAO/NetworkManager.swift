import Foundation
import Combine
import Network

/**
 * ExploreDAO Network Manager
 * 
 * Manages network communication and API interactions for the ExploreDAO app.
 * This manager handles HTTP requests, WebSocket connections, and network
 * state monitoring for seamless data synchronization.
 * 
 * Core Features:
 * - REST API communication with backend services
 * - WebSocket connections for real-time updates
 * - Network reachability monitoring
 * - Request/response caching and optimization
 * - Authentication token management
 * - Offline mode support and data queuing
 * 
 * Architecture:
 * - Uses URLSession for HTTP requests
 * - Combine for reactive programming and data flow
 * - ObservableObject for SwiftUI integration
 * - Network framework for connectivity monitoring
 * - JSON encoding/decoding for data serialization
 * 
 * Founded: January 8th, 2022
 * Version: 1.0.0
 * 
 * @author ExploreDAO Team
 * @since January 2022
 */
class NetworkManager: NSObject, ObservableObject {
    
    // MARK: - Published Properties
    
    /// Whether the device has network connectivity
    @Published var isNetworkAvailable = false
    
    /// Current network connection type
    @Published var connectionType: ConnectionType = .unknown
    
    /// Whether the app is currently online
    @Published var isOnline = false
    
    /// Current authentication token
    @Published var authToken: String?
    
    /// Network request queue for offline mode
    @Published var pendingRequests: [PendingRequest] = []
    
    /// API base URL for backend services
    @Published var baseURL: String = "https://api.exploredao.xyz"
    
    // MARK: - Private Properties
    
    /// URLSession for HTTP requests
    private let session: URLSession
    
    /// Network path monitor for connectivity
    private let networkMonitor = NWPathMonitor()
    
    /// Combine cancellables for cleanup
    private var cancellables = Set<AnyCancellable>()
    
    /// Request queue for offline operations
    private var requestQueue: [PendingRequest] = []
    
    /// Cache for API responses
    private var responseCache: [String: CachedResponse] = [:]
    
    /// Cache expiration time (5 minutes)
    private let cacheExpirationTime: TimeInterval = 300
    
    // MARK: - Initialization
    
    /**
     * Initialize the network manager
     * Sets up URLSession and network monitoring
     */
    override init() {
        // Configure URLSession with custom settings
        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 30.0
        config.timeoutIntervalForResource = 60.0
        config.waitsForConnectivity = true
        config.requestCachePolicy = .returnCacheDataElseLoad
        
        self.session = URLSession(configuration: config)
        
        super.init()
        
        setupNetworkMonitoring()
        setupBindings()
        loadCachedData()
    }
    
    deinit {
        networkMonitor.cancel()
        saveCachedData()
    }
    
    // MARK: - Setup Methods
    
    /**
     * Set up network connectivity monitoring
     * Monitors network state changes and updates app accordingly
     */
    private func setupNetworkMonitoring() {
        networkMonitor.pathUpdateHandler = { [weak self] path in
            DispatchQueue.main.async {
                self?.handleNetworkPathUpdate(path)
            }
        }
        
        networkMonitor.start(queue: DispatchQueue.global())
    }
    
    /**
     * Set up Combine bindings for reactive updates
     * Connects published properties to UI updates
     */
    private func setupBindings() {
        // Update online status based on network availability
        $isNetworkAvailable
            .assign(to: \.isOnline, on: self)
            .store(in: &cancellables)
        
        // Process pending requests when coming back online
        $isOnline
            .filter { $0 }
            .sink { [weak self] _ in
                self?.processPendingRequests()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - Network State Management
    
    /**
     * Handle network path updates
     * Updates app state based on connectivity changes
     * 
     * - Parameter path: Network path information
     */
    private func handleNetworkPathUpdate(_ path: NWPath) {
        isNetworkAvailable = path.status == .satisfied
        
        // Determine connection type
        if path.usesInterfaceType(.wifi) {
            connectionType = .wifi
        } else if path.usesInterfaceType(.cellular) {
            connectionType = .cellular
        } else if path.usesInterfaceType(.ethernet) {
            connectionType = .ethernet
        } else {
            connectionType = .unknown
        }
        
        // Log network status
        print("Network Status: \(isNetworkAvailable ? "Available" : "Unavailable") - \(connectionType.rawValue)")
    }
    
    // MARK: - API Communication
    
    /**
     * Perform a GET request to the API
     * 
     * - Parameter endpoint: API endpoint path
     * - Parameter parameters: Query parameters
     * - Parameter useCache: Whether to use cached response
     * - Returns: Publisher with response data
     */
    func get<T: Codable>(_ endpoint: String, parameters: [String: Any] = [:], useCache: Bool = true) -> AnyPublisher<T, NetworkError> {
        let url = buildURL(endpoint: endpoint, parameters: parameters)
        
        // Check cache first if enabled
        if useCache, let cachedResponse = getCachedResponse(for: url.absoluteString) {
            return Just(cachedResponse.data)
                .setFailureType(to: NetworkError.self)
                .eraseToAnyPublisher()
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        addAuthHeaders(to: &request)
        
        return session.dataTaskPublisher(for: request)
            .tryMap { [weak self] data, response in
                try self?.validateResponse(data: data, response: response)
                return data
            }
            .decode(type: T.self, decoder: JSONDecoder())
            .mapError { error in
                if let networkError = error as? NetworkError {
                    return networkError
                } else {
                    return NetworkError.decodingFailed(error)
                }
            }
            .handleEvents(receiveOutput: { [weak self] data in
                // Cache successful response
                if useCache {
                    self?.cacheResponse(data, for: url.absoluteString)
                }
            })
            .eraseToAnyPublisher()
    }
    
    /**
     * Perform a POST request to the API
     * 
     * - Parameter endpoint: API endpoint path
     * - Parameter body: Request body data
     * - Returns: Publisher with response data
     */
    func post<T: Codable, U: Codable>(_ endpoint: String, body: T) -> AnyPublisher<U, NetworkError> {
        let url = buildURL(endpoint: endpoint)
        
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        addAuthHeaders(to: &request)
        
        do {
            request.httpBody = try JSONEncoder().encode(body)
        } catch {
            return Fail(error: NetworkError.encodingFailed(error))
                .eraseToAnyPublisher()
        }
        
        return session.dataTaskPublisher(for: request)
            .tryMap { [weak self] data, response in
                try self?.validateResponse(data: data, response: response)
                return data
            }
            .decode(type: U.self, decoder: JSONDecoder())
            .mapError { error in
                if let networkError = error as? NetworkError {
                    return networkError
                } else {
                    return NetworkError.decodingFailed(error)
                }
            }
            .eraseToAnyPublisher()
    }
    
    /**
     * Perform a PUT request to the API
     * 
     * - Parameter endpoint: API endpoint path
     * - Parameter body: Request body data
     * - Returns: Publisher with response data
     */
    func put<T: Codable, U: Codable>(_ endpoint: String, body: T) -> AnyPublisher<U, NetworkError> {
        let url = buildURL(endpoint: endpoint)
        
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        addAuthHeaders(to: &request)
        
        do {
            request.httpBody = try JSONEncoder().encode(body)
        } catch {
            return Fail(error: NetworkError.encodingFailed(error))
                .eraseToAnyPublisher()
        }
        
        return session.dataTaskPublisher(for: request)
            .tryMap { [weak self] data, response in
                try self?.validateResponse(data: data, response: response)
                return data
            }
            .decode(type: U.self, decoder: JSONDecoder())
            .mapError { error in
                if let networkError = error as? NetworkError {
                    return networkError
                } else {
                    return NetworkError.decodingFailed(error)
                }
            }
            .eraseToAnyPublisher()
    }
    
    /**
     * Perform a DELETE request to the API
     * 
     * - Parameter endpoint: API endpoint path
     * - Returns: Publisher with response data
     */
    func delete<T: Codable>(_ endpoint: String) -> AnyPublisher<T, NetworkError> {
        let url = buildURL(endpoint: endpoint)
        
        var request = URLRequest(url: url)
        request.httpMethod = "DELETE"
        addAuthHeaders(to: &request)
        
        return session.dataTaskPublisher(for: request)
            .tryMap { [weak self] data, response in
                try self?.validateResponse(data: data, response: response)
                return data
            }
            .decode(type: T.self, decoder: JSONDecoder())
            .mapError { error in
                if let networkError = error as? NetworkError {
                    return networkError
                } else {
                    return NetworkError.decodingFailed(error)
                }
            }
            .eraseToAnyPublisher()
    }
    
    // MARK: - Authentication
    
    /**
     * Set authentication token for API requests
     * 
     * - Parameter token: JWT or other authentication token
     */
    func setAuthToken(_ token: String) {
        authToken = token
        UserDefaults.standard.set(token, forKey: "auth_token")
    }
    
    /**
     * Clear authentication token
     * Removes stored token and clears UserDefaults
     */
    func clearAuthToken() {
        authToken = nil
        UserDefaults.standard.removeObject(forKey: "auth_token")
    }
    
    /**
     * Check if user is authenticated
     * 
     * - Returns: Whether user has valid auth token
     */
    func isAuthenticated() -> Bool {
        return authToken != nil
    }
    
    // MARK: - Offline Support
    
    /**
     * Queue a request for later execution
     * Stores request to be processed when network is available
     * 
     * - Parameter request: Request to queue
     */
    func queueRequest(_ request: PendingRequest) {
        requestQueue.append(request)
        pendingRequests = requestQueue
        savePendingRequests()
    }
    
    /**
     * Process all pending requests
     * Executes queued requests when network becomes available
     */
    private func processPendingRequests() {
        guard !requestQueue.isEmpty else { return }
        
        let requests = requestQueue
        requestQueue.removeAll()
        pendingRequests = []
        
        for request in requests {
            executeQueuedRequest(request)
        }
        
        savePendingRequests()
    }
    
    /**
     * Execute a queued request
     * 
     * - Parameter request: Request to execute
     */
    private func executeQueuedRequest(_ request: PendingRequest) {
        // Implementation would depend on request type
        // For now, just log the attempt
        print("Executing queued request: \(request.endpoint)")
    }
    
    // MARK: - Caching
    
    /**
     * Cache API response data
     * 
     * - Parameter data: Response data to cache
     * - Parameter key: Cache key (usually URL)
     */
    private func cacheResponse<T: Codable>(_ data: T, for key: String) {
        let cachedResponse = CachedResponse(
            data: data,
            timestamp: Date(),
            expirationTime: cacheExpirationTime
        )
        
        responseCache[key] = cachedResponse
        
        // Clean up expired cache entries
        cleanupExpiredCache()
    }
    
    /**
     * Get cached response if available and not expired
     * 
     * - Parameter key: Cache key to look up
     * - Returns: Cached response if valid, nil otherwise
     */
    private func getCachedResponse<T: Codable>(for key: String) -> CachedResponse<T>? {
        guard let cachedResponse = responseCache[key] as? CachedResponse<T> else {
            return nil
        }
        
        // Check if cache is expired
        if cachedResponse.isExpired {
            responseCache.removeValue(forKey: key)
            return nil
        }
        
        return cachedResponse
    }
    
    /**
     * Clean up expired cache entries
     * Removes old cached responses to free memory
     */
    private func cleanupExpiredCache() {
        let expiredKeys = responseCache.compactMap { key, value in
            if value.isExpired {
                return key
            }
            return nil
        }
        
        for key in expiredKeys {
            responseCache.removeValue(forKey: key)
        }
    }
    
    // MARK: - Private Helper Methods
    
    /**
     * Build URL for API endpoint
     * 
     * - Parameter endpoint: API endpoint path
     * - Parameter parameters: Query parameters
     * - Returns: Complete URL for the request
     */
    private func buildURL(endpoint: String, parameters: [String: Any] = [:]) -> URL {
        var components = URLComponents(string: baseURL + endpoint)!
        
        if !parameters.isEmpty {
            components.queryItems = parameters.map { key, value in
                URLQueryItem(name: key, value: "\(value)")
            }
        }
        
        return components.url!
    }
    
    /**
     * Add authentication headers to request
     * 
     * - Parameter request: Request to add headers to
     */
    private func addAuthHeaders(to request: inout URLRequest) {
        if let token = authToken {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
    }
    
    /**
     * Validate HTTP response
     * Checks status code and throws appropriate errors
     * 
     * - Parameter data: Response data
     * - Parameter response: HTTP response
     * - Throws: NetworkError for invalid responses
     */
    private func validateResponse(data: Data, response: URLResponse) throws {
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        switch httpResponse.statusCode {
        case 200...299:
            return // Success
        case 401:
            throw NetworkError.unauthorized
        case 403:
            throw NetworkError.forbidden
        case 404:
            throw NetworkError.notFound
        case 500...599:
            throw NetworkError.serverError(httpResponse.statusCode)
        default:
            throw NetworkError.httpError(httpResponse.statusCode)
        }
    }
    
    /**
     * Load cached data from persistent storage
     * Restores cache and pending requests from UserDefaults
     */
    private func loadCachedData() {
        // Load auth token
        if let token = UserDefaults.standard.string(forKey: "auth_token") {
            authToken = token
        }
        
        // Load pending requests
        if let data = UserDefaults.standard.data(forKey: "pending_requests"),
           let requests = try? JSONDecoder().decode([PendingRequest].self, from: data) {
            requestQueue = requests
            pendingRequests = requests
        }
    }
    
    /**
     * Save cached data to persistent storage
     * Persists pending requests to UserDefaults
     */
    private func saveCachedData() {
        savePendingRequests()
    }
    
    /**
     * Save pending requests to UserDefaults
     * Persists request queue for offline mode
     */
    private func savePendingRequests() {
        if let data = try? JSONEncoder().encode(requestQueue) {
            UserDefaults.standard.set(data, forKey: "pending_requests")
        }
    }
}

// MARK: - Supporting Types

/**
 * Represents a pending network request
 * Stores request information for offline execution
 */
struct PendingRequest: Codable, Identifiable {
    
    /// Unique identifier for the request
    let id = UUID()
    
    /// HTTP method (GET, POST, PUT, DELETE)
    let method: String
    
    /// API endpoint path
    let endpoint: String
    
    /// Request body data (if any)
    let body: Data?
    
    /// When the request was queued
    let queuedAt: Date
    
    /// Number of retry attempts
    var retryCount: Int
    
    /**
     * Initialize a new pending request
     * 
     * - Parameter method: HTTP method
     * - Parameter endpoint: API endpoint
     * - Parameter body: Request body
     */
    init(method: String, endpoint: String, body: Data? = nil) {
        self.method = method
        self.endpoint = endpoint
        self.body = body
        self.queuedAt = Date()
        self.retryCount = 0
    }
}

/**
 * Cached API response data
 * Stores response data with expiration information
 */
struct CachedResponse<T: Codable> {
    
    /// Cached response data
    let data: T
    
    /// When the response was cached
    let timestamp: Date
    
    /// How long the cache is valid (in seconds)
    let expirationTime: TimeInterval
    
    /// Whether the cache has expired
    var isExpired: Bool {
        Date().timeIntervalSince(timestamp) > expirationTime
    }
}

/**
 * Network connection types
 * Represents different network interfaces
 */
enum ConnectionType: String, CaseIterable {
    case wifi = "WiFi"
    case cellular = "Cellular"
    case ethernet = "Ethernet"
    case unknown = "Unknown"
    
    /// Display name for UI
    var displayName: String { rawValue }
    
    /// Icon name for UI representation
    var iconName: String {
        switch self {
        case .wifi: return "wifi"
        case .cellular: return "antenna.radiowaves.left.and.right"
        case .ethernet: return "cable.connector"
        case .unknown: return "questionmark.circle"
        }
    }
}

/**
 * Network-related errors
 * Provides detailed error information for debugging
 */
enum NetworkError: Error, LocalizedError {
    case invalidURL
    case encodingFailed(Error)
    case decodingFailed(Error)
    case invalidResponse
    case unauthorized
    case forbidden
    case notFound
    case serverError(Int)
    case httpError(Int)
    case noNetwork
    case timeout
    
    /// User-friendly error description
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .encodingFailed(let error):
            return "Failed to encode request: \(error.localizedDescription)"
        case .decodingFailed(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .invalidResponse:
            return "Invalid response from server"
        case .unauthorized:
            return "Authentication required"
        case .forbidden:
            return "Access denied"
        case .notFound:
            return "Resource not found"
        case .serverError(let code):
            return "Server error (\(code))"
        case .httpError(let code):
            return "HTTP error (\(code))"
        case .noNetwork:
            return "No network connection"
        case .timeout:
            return "Request timed out"
        }
    }
}
