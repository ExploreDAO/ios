import Foundation
import Combine
import CoreImage
import UIKit

/**
 * ExploreDAO NFT Manager
 * 
 * Manages NFT generation, metadata creation, and blockchain integration
 * for the ExploreDAO app. This manager handles the creation of unique
 * digital assets from discovered locations.
 * 
 * Core Features:
 * - Automatic NFT generation from location discoveries
 * - Metadata creation and IPFS storage
 * - Blockchain minting and transaction management
 * - NFT rarity calculation and attributes
 * - Image generation and processing
 * - Collection management and organization
 * 
 * Architecture:
 * - Uses Core Image for image processing
 * - Combine for reactive programming and data flow
 * - ObservableObject for SwiftUI integration
 * - Web3 integration for blockchain operations
 * - IPFS for decentralized metadata storage
 * 
 * Founded: January 8th, 2022
 * Version: 1.0.0
 * 
 * @author ExploreDAO Team
 * @since January 2022
 */
class NFTManager: NSObject, ObservableObject {
    
    // MARK: - Published Properties
    
    /// Currently generated NFTs
    @Published var generatedNFTs: [NFT] = []
    
    /// Whether NFT generation is in progress
    @Published var isGenerating = false
    
    /// Current generation progress (0.0 to 1.0)
    @Published var generationProgress: Double = 0.0
    
    /// Last generation error
    @Published var lastGenerationError: String?
    
    /// NFT generation queue
    @Published var generationQueue: [NFTGenerationRequest] = []
    
    /// Blockchain network status
    @Published var blockchainStatus: BlockchainStatus = .disconnected
    
    // MARK: - Private Properties
    
    /// Combine cancellables for cleanup
    private var cancellables = Set<AnyCancellable>()
    
    /// Image processing context
    private let imageContext = CIContext()
    
    /// NFT generation queue processor
    private var queueProcessor: Timer?
    
    /// Web3 provider for blockchain operations
    private var web3Provider: Web3Provider?
    
    /// IPFS client for metadata storage
    private var ipfsClient: IPFSClient?
    
    /// NFT contract interface
    private var nftContract: NFTContract?
    
    // MARK: - Initialization
    
    /**
     * Initialize the NFT manager
     * Sets up image processing and blockchain integration
     */
    override init() {
        super.init()
        setupNFTManager()
        setupBindings()
        startQueueProcessor()
    }
    
    deinit {
        stopQueueProcessor()
        queueProcessor?.invalidate()
    }
    
    // MARK: - Setup Methods
    
    /**
     * Set up NFT manager components
     * Initializes image processing, Web3, and IPFS clients
     */
    private func setupNFTManager() {
        // Initialize Web3 provider
        setupWeb3Provider()
        
        // Initialize IPFS client
        setupIPFSClient()
        
        // Initialize NFT contract
        setupNFTContract()
        
        // Load existing NFTs
        loadExistingNFTs()
    }
    
    /**
     * Set up Web3 provider for blockchain operations
     * Configures connection to Ethereum network
     */
    private func setupWeb3Provider() {
        // Initialize Web3 provider with network configuration
        // This would typically connect to Ethereum mainnet or testnet
        web3Provider = Web3Provider(network: .ethereum)
        
        // Set up connection monitoring
        web3Provider?.connectionStatus
            .sink { [weak self] status in
                DispatchQueue.main.async {
                    self?.blockchainStatus = status
                }
            }
            .store(in: &cancellables)
    }
    
    /**
     * Set up IPFS client for metadata storage
     * Configures decentralized storage for NFT metadata
     */
    private func setupIPFSClient() {
        // Initialize IPFS client with gateway configuration
        ipfsClient = IPFSClient(gateway: "https://ipfs.io")
    }
    
    /**
     * Set up NFT smart contract interface
     * Configures contract ABI and address for minting
     */
    private func setupNFTContract() {
        // Initialize NFT contract with deployed address
        // TODO: Replace with actual deployed contract address
        nftContract = NFTContract(
            address: "0x0000000000000000000000000000000000000000", // Placeholder address
            abi: NFTContractABI.standard
        )
    }
    
    /**
     * Set up Combine bindings for reactive updates
     * Connects published properties to UI updates
     */
    private func setupBindings() {
        // Monitor generation queue changes
        $generationQueue
            .filter { !$0.isEmpty }
            .sink { [weak self] _ in
                self?.processGenerationQueue()
            }
            .store(in: &cancellables)
    }
    
    // MARK: - NFT Generation
    
    /**
     * Generate NFT from discovered location
     * Creates unique digital asset with metadata and image
     * 
     * - Parameter location: Location to generate NFT from
     * - Returns: Publisher with generated NFT
     */
    func generateNFT(from location: Location) -> AnyPublisher<NFT, NFTError> {
        // Create generation request
        let request = NFTGenerationRequest(
            location: location,
            timestamp: Date(),
            priority: .normal
        )
        
        // Add to generation queue
        generationQueue.append(request)
        
        // Return publisher that will emit when generation completes
        return Future { [weak self] promise in
            // Store promise for later fulfillment
            request.completionPromise = promise
            
            // Process queue if not already running
            if !(self?.isGenerating ?? false) {
                self?.processGenerationQueue()
            }
        }
        .eraseToAnyPublisher()
    }
    
    /**
     * Process the NFT generation queue
     * Handles queued generation requests sequentially
     */
    private func processGenerationQueue() {
        guard !isGenerating, !generationQueue.isEmpty else { return }
        
        isGenerating = true
        generationProgress = 0.0
        
        // Get next request from queue
        guard let request = generationQueue.first else {
            isGenerating = false
            return
        }
        
        // Remove request from queue
        generationQueue.removeFirst()
        
        // Generate NFT
        generateNFTFromRequest(request)
    }
    
    /**
     * Generate NFT from specific request
     * 
     * - Parameter request: Generation request to process
     */
    private func generateNFTFromRequest(_ request: NFTGenerationRequest) {
        let location = request.location
        
        // Update progress
        generationProgress = 0.1
        
        // Generate unique token ID
        let tokenId = generateTokenId(for: location)
        
        // Update progress
        generationProgress = 0.2
        
        // Generate NFT image
        generateNFTImage(from: location)
            .flatMap { imageData in
                // Update progress
                self.generationProgress = 0.5
                
                // Upload image to IPFS
                return self.uploadImageToIPFS(imageData)
            }
            .flatMap { imageURL in
                // Update progress
                self.generationProgress = 0.7
                
                // Create metadata
                let metadata = self.createMetadata(
                    for: location,
                    tokenId: tokenId,
                    imageURL: imageURL
                )
                
                // Upload metadata to IPFS
                return self.uploadMetadataToIPFS(metadata)
            }
            .flatMap { metadataURL in
                // Update progress
                self.generationProgress = 0.9
                
                // Create NFT object
                let nft = self.createNFT(
                    tokenId: tokenId,
                    location: location,
                    imageURL: metadataURL,
                    metadataURL: metadataURL
                )
                
                // Mint on blockchain
                return self.mintNFTOnBlockchain(nft)
            }
            .sink(
                receiveCompletion: { [weak self] completion in
                    DispatchQueue.main.async {
                        self?.isGenerating = false
                        self?.generationProgress = 0.0
                        
                        if case .failure(let error) = completion {
                            self?.lastGenerationError = error.localizedDescription
                            request.completionPromise?(.failure(error))
                        }
                    }
                },
                receiveValue: { [weak self] nft in
                    DispatchQueue.main.async {
                        // Add to generated NFTs
                        self?.generatedNFTs.append(nft)
                        
                        // Save to local storage
                        self?.saveNFTLocally(nft)
                        
                        // Fulfill promise
                        request.completionPromise?(.success(nft))
                        
                        // Process next request
                        self?.processGenerationQueue()
                    }
                }
            )
            .store(in: &cancellables)
    }
    
    // MARK: - Image Generation
    
    /**
     * Generate NFT image from location
     * Creates unique visual representation based on location data
     * 
     * - Parameter location: Location to generate image for
     * - Returns: Publisher with generated image data
     */
    private func generateNFTImage(from location: Location) -> AnyPublisher<Data, NFTError> {
        return Future { [weak self] promise in
            guard let self = self else {
                promise(.failure(.unknown))
                return
            }
            
            // Create base image
            let baseImage = self.createBaseImage(for: location)
            
            // Apply location-specific effects
            let processedImage = self.applyLocationEffects(to: baseImage, location: location)
            
            // Add rarity effects
            let finalImage = self.applyRarityEffects(to: processedImage, rarity: location.rarity)
            
            // Convert to data
            guard let imageData = finalImage.jpegData(compressionQuality: 0.9) else {
                promise(.failure(.imageGenerationFailed))
                return
            }
            
            promise(.success(imageData))
        }
        .eraseToAnyPublisher()
    }
    
    /**
     * Create base image for location
     * 
     * - Parameter location: Location to create image for
     * - Returns: Generated UIImage
     */
    private func createBaseImage(for location: Location) -> UIImage {
        let size = CGSize(width: 1000, height: 1000)
        
        // Create graphics context
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        defer { UIGraphicsEndImageContext() }
        
        guard let context = UIGraphicsGetCurrentContext() else {
            return UIImage()
        }
        
        // Draw background
        let backgroundGradient = createBackgroundGradient(for: location)
        context.saveGState()
        backgroundGradient.draw(in: CGRect(origin: .zero, size: size))
        context.restoreGState()
        
        // Draw location icon
        drawLocationIcon(for: location, in: context, size: size)
        
        // Draw location name
        drawLocationName(location.name, in: context, size: size)
        
        // Draw coordinates
        drawCoordinates(location.coordinate, in: context, size: size)
        
        // Draw discovery date
        drawDiscoveryDate(location.discoveredAt, in: context, size: size)
        
        return UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
    }
    
    /**
     * Create background gradient for location
     * 
     * - Parameter location: Location to create gradient for
     * - Returns: Gradient image
     */
    private func createBackgroundGradient(for location: Location) -> UIImage {
        let size = CGSize(width: 1000, height: 1000)
        
        UIGraphicsBeginImageContextWithOptions(size, false, 0.0)
        defer { UIGraphicsEndImageContext() }
        
        guard let context = UIGraphicsGetCurrentContext() else {
            return UIImage()
        }
        
        // Create gradient based on location category
        let colors = getColorsForCategory(location.category)
        let gradient = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: colors as CFArray,
            locations: [0.0, 1.0]
        )
        
        context.drawLinearGradient(
            gradient!,
            start: CGPoint(x: 0, y: 0),
            end: CGPoint(x: size.width, y: size.height),
            options: []
        )
        
        return UIGraphicsGetImageFromCurrentImageContext() ?? UIImage()
    }
    
    /**
     * Get colors for location category
     * 
     * - Parameter category: Location category
     * - Returns: Array of CGColors
     */
    private func getColorsForCategory(_ category: LocationCategory) -> [CGColor] {
        switch category {
        case .landmark:
            return [UIColor.systemBlue.cgColor, UIColor.systemPurple.cgColor]
        case .restaurant:
            return [UIColor.systemOrange.cgColor, UIColor.systemRed.cgColor]
        case .park:
            return [UIColor.systemGreen.cgColor, UIColor.systemTeal.cgColor]
        case .museum:
            return [UIColor.systemIndigo.cgColor, UIColor.systemPurple.cgColor]
        case .historical:
            return [UIColor.systemYellow.cgColor, UIColor.systemOrange.cgColor]
        case .natural:
            return [UIColor.systemGreen.cgColor, UIColor.systemMint.cgColor]
        case .urban:
            return [UIColor.systemGray.cgColor, UIColor.systemBlue.cgColor]
        case .rural:
            return [UIColor.systemBrown.cgColor, UIColor.systemGreen.cgColor]
        case .unknown:
            return [UIColor.systemGray.cgColor, UIColor.systemGray2.cgColor]
        }
    }
    
    /**
     * Draw location icon in context
     * 
     * - Parameter location: Location to draw icon for
     * - Parameter context: Graphics context
     * - Parameter size: Image size
     */
    private func drawLocationIcon(for location: Location, in context: CGContext, size: CGSize) {
        let iconSize: CGFloat = 200
        let iconRect = CGRect(
            x: (size.width - iconSize) / 2,
            y: (size.height - iconSize) / 2 - 100,
            width: iconSize,
            height: iconSize
        )
        
        // Draw icon based on category
        let iconName = location.category.iconName
        if let icon = UIImage(systemName: iconName) {
            icon.draw(in: iconRect)
        }
    }
    
    /**
     * Draw location name in context
     * 
     * - Parameter name: Location name
     * - Parameter context: Graphics context
     * - Parameter size: Image size
     */
    private func drawLocationName(_ name: String, in context: CGContext, size: CGSize) {
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 48, weight: .bold),
            .foregroundColor: UIColor.white
        ]
        
        let textSize = name.size(withAttributes: attributes)
        let textRect = CGRect(
            x: (size.width - textSize.width) / 2,
            y: (size.height - textSize.height) / 2 + 100,
            width: textSize.width,
            height: textSize.height
        )
        
        name.draw(in: textRect, withAttributes: attributes)
    }
    
    /**
     * Draw coordinates in context
     * 
     * - Parameter coordinate: Location coordinates
     * - Parameter context: Graphics context
     * - Parameter size: Image size
     */
    private func drawCoordinates(_ coordinate: CLLocationCoordinate2D, in context: CGContext, size: CGSize) {
        let coordinateText = String(
            format: "%.4f, %.4f",
            coordinate.latitude,
            coordinate.longitude
        )
        
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 24, weight: .medium),
            .foregroundColor: UIColor.white.withAlphaComponent(0.8)
        ]
        
        let textSize = coordinateText.size(withAttributes: attributes)
        let textRect = CGRect(
            x: (size.width - textSize.width) / 2,
            y: (size.height - textSize.height) / 2 + 200,
            width: textSize.width,
            height: textSize.height
        )
        
        coordinateText.draw(in: textRect, withAttributes: attributes)
    }
    
    /**
     * Draw discovery date in context
     * 
     * - Parameter date: Discovery date
     * - Parameter context: Graphics context
     * - Parameter size: Image size
     */
    private func drawDiscoveryDate(_ date: Date, in context: CGContext, size: CGSize) {
        let dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        let dateText = dateFormatter.string(from: date)
        
        let attributes: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 20, weight: .regular),
            .foregroundColor: UIColor.white.withAlphaComponent(0.6)
        ]
        
        let textSize = dateText.size(withAttributes: attributes)
        let textRect = CGRect(
            x: (size.width - textSize.width) / 2,
            y: (size.height - textSize.height) / 2 + 250,
            width: textSize.width,
            height: textSize.height
        )
        
        dateText.draw(in: textRect, withAttributes: attributes)
    }
    
    // MARK: - Image Processing
    
    /**
     * Apply location-specific effects to image
     * 
     * - Parameter image: Base image
     * - Parameter location: Location for effects
     * - Returns: Processed image
     */
    private func applyLocationEffects(to image: UIImage, location: Location) -> UIImage {
        var processedImage = image
        
        // Apply weather effects based on location
        if let weather = getWeatherForLocation(location) {
            processedImage = applyWeatherEffect(to: processedImage, weather: weather)
        }
        
        // Apply time-of-day effects
        let hour = Calendar.current.component(.hour, from: location.discoveredAt)
        processedImage = applyTimeOfDayEffect(to: processedImage, hour: hour)
        
        return processedImage
    }
    
    /**
     * Apply rarity effects to image
     * 
     * - Parameter image: Base image
     * - Parameter rarity: Rarity level
     * - Returns: Processed image with rarity effects
     */
    private func applyRarityEffects(to image: UIImage, rarity: RarityLevel) -> UIImage {
        var processedImage = image
        
        switch rarity {
        case .common:
            // No special effects
            break
        case .uncommon:
            processedImage = addGlowEffect(to: processedImage, color: .green)
        case .rare:
            processedImage = addGlowEffect(to: processedImage, color: .blue)
        case .epic:
            processedImage = addGlowEffect(to: processedImage, color: .purple)
            processedImage = addParticleEffect(to: processedImage)
        case .legendary:
            processedImage = addGlowEffect(to: processedImage, color: .gold)
            processedImage = addParticleEffect(to: processedImage)
            processedImage = addRainbowEffect(to: processedImage)
        }
        
        return processedImage
    }
    
    // MARK: - IPFS Integration
    
    /**
     * Upload image to IPFS
     * 
     * - Parameter imageData: Image data to upload
     * - Returns: Publisher with IPFS hash
     */
    private func uploadImageToIPFS(_ imageData: Data) -> AnyPublisher<String, NFTError> {
        guard let ipfsClient = ipfsClient else {
            return Fail(error: .ipfsNotAvailable)
                .eraseToAnyPublisher()
        }
        
        return ipfsClient.upload(data: imageData)
            .mapError { error in
                NFTError.ipfsUploadFailed(error)
            }
            .eraseToAnyPublisher()
    }
    
    /**
     * Upload metadata to IPFS
     * 
     * - Parameter metadata: Metadata to upload
     * - Returns: Publisher with IPFS hash
     */
    private func uploadMetadataToIPFS(_ metadata: NFTMetadata) -> AnyPublisher<String, NFTError> {
        guard let ipfsClient = ipfsClient else {
            return Fail(error: .ipfsNotAvailable)
                .eraseToAnyPublisher()
        }
        
        do {
            let metadataData = try JSONEncoder().encode(metadata)
            return ipfsClient.upload(data: metadataData)
                .mapError { error in
                    NFTError.ipfsUploadFailed(error)
                }
                .eraseToAnyPublisher()
        } catch {
            return Fail(error: .metadataEncodingFailed)
                .eraseToAnyPublisher()
        }
    }
    
    // MARK: - Blockchain Integration
    
    /**
     * Mint NFT on blockchain
     * 
     * - Parameter nft: NFT to mint
     * - Returns: Publisher with minted NFT
     */
    private func mintNFTOnBlockchain(_ nft: NFT) -> AnyPublisher<NFT, NFTError> {
        guard let nftContract = nftContract else {
            return Fail(error: .blockchainNotAvailable)
                .eraseToAnyPublisher()
        }
        
        return nftContract.mint(
            to: nft.owner,
            tokenId: nft.tokenId,
            tokenURI: nft.metadataURL
        )
        .map { _ in nft }
        .mapError { error in
            NFTError.blockchainMintingFailed(error)
        }
        .eraseToAnyPublisher()
    }
    
    // MARK: - Helper Methods
    
    /**
     * Generate unique token ID for location
     * 
     * - Parameter location: Location to generate ID for
     * - Returns: Unique token ID string
     */
    private func generateTokenId(for location: Location) -> String {
        let timestamp = Int(location.discoveredAt.timeIntervalSince1970)
        let coordinates = "\(location.latitude)_\(location.longitude)"
        let hash = "\(timestamp)_\(coordinates)".data(using: .utf8)?.sha256() ?? ""
        return String(hash.prefix(16))
    }
    
    /**
     * Create metadata for NFT
     * 
     * - Parameter location: Location data
     * - Parameter tokenId: Token ID
     * - Parameter imageURL: IPFS image URL
     * - Returns: NFT metadata
     */
    private func createMetadata(
        for location: Location,
        tokenId: String,
        imageURL: String
    ) -> NFTMetadata {
        return NFTMetadata(
            name: "\(location.name) Discovery",
            description: "Unique NFT discovered at \(location.name)",
            image: imageURL,
            attributes: [
                NFTAttribute(traitType: "Category", value: location.category.displayName),
                NFTAttribute(traitType: "Rarity", value: location.rarity.displayName),
                NFTAttribute(traitType: "Latitude", value: String(location.latitude)),
                NFTAttribute(traitType: "Longitude", value: String(location.longitude)),
                NFTAttribute(traitType: "Discovery Date", value: ISO8601DateFormatter().string(from: location.discoveredAt))
            ]
        )
    }
    
    /**
     * Create NFT object
     * 
     * - Parameter tokenId: Token ID
     * - Parameter location: Location data
     * - Parameter imageURL: Image URL
     * - Parameter metadataURL: Metadata URL
     * - Returns: NFT object
     */
    private func createNFT(
        tokenId: String,
        location: Location,
        imageURL: String,
        metadataURL: String
    ) -> NFT {
        return NFT(
            tokenId: tokenId,
            name: "\(location.name) Discovery",
            description: "Unique NFT discovered at \(location.name)",
            imageURL: imageURL,
            metadataURL: metadataURL,
            locationId: location.id,
            rarity: location.rarity,
            contractAddress: nftContract?.address ?? "",
            owner: "current_user_address" // This would come from wallet
        )
    }
    
    /**
     * Save NFT to local storage
     * 
     * - Parameter nft: NFT to save
     */
    private func saveNFTLocally(_ nft: NFT) {
        // Save to UserDefaults or Core Data
        // This is a simplified implementation
        print("Saving NFT locally: \(nft.name)")
    }
    
    /**
     * Load existing NFTs from local storage
     */
    private func loadExistingNFTs() {
        // Load from UserDefaults or Core Data
        // This is a simplified implementation
        print("Loading existing NFTs")
    }
    
    /**
     * Start queue processor timer
     */
    private func startQueueProcessor() {
        queueProcessor = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            self?.processGenerationQueue()
        }
    }
    
    /**
     * Stop queue processor timer
     */
    private func stopQueueProcessor() {
        queueProcessor?.invalidate()
        queueProcessor = nil
    }
    
    // MARK: - Mock Methods (for development)
    
    /**
     * Get weather for location (mock implementation)
     * 
     * - Parameter location: Location to get weather for
     * - Returns: Weather condition
     */
    private func getWeatherForLocation(_ location: Location) -> String? {
        // Mock weather data - in real app, this would call weather API
        let conditions = ["sunny", "cloudy", "rainy", "snowy"]
        return conditions.randomElement()
    }
    
    /**
     * Apply weather effect to image (mock implementation)
     * 
     * - Parameter image: Image to apply effect to
     * - Parameter weather: Weather condition
     * - Returns: Processed image
     */
    private func applyWeatherEffect(to image: UIImage, weather: String) -> UIImage {
        // Mock implementation - in real app, this would apply actual weather effects
        return image
    }
    
    /**
     * Apply time of day effect to image (mock implementation)
     * 
     * - Parameter image: Image to apply effect to
     * - Parameter hour: Hour of day (0-23)
     * - Returns: Processed image
     */
    private func applyTimeOfDayEffect(to image: UIImage, hour: Int) -> UIImage {
        // Mock implementation - in real app, this would apply actual time effects
        return image
    }
    
    /**
     * Add glow effect to image (mock implementation)
     * 
     * - Parameter image: Image to add effect to
     * - Parameter color: Glow color
     * - Returns: Processed image
     */
    private func addGlowEffect(to image: UIImage, color: UIColor) -> UIImage {
        // Mock implementation - in real app, this would add actual glow effects
        return image
    }
    
    /**
     * Add particle effect to image (mock implementation)
     * 
     * - Parameter image: Image to add effect to
     * - Returns: Processed image
     */
    private func addParticleEffect(to image: UIImage) -> UIImage {
        // Mock implementation - in real app, this would add actual particle effects
        return image
    }
    
    /**
     * Add rainbow effect to image (mock implementation)
     * 
     * - Parameter image: Image to add effect to
     * - Returns: Processed image
     */
    private func addRainbowEffect(to image: UIImage) -> UIImage {
        // Mock implementation - in real app, this would add actual rainbow effects
        return image
    }
}

// MARK: - Supporting Types

/**
 * NFT generation request
 * Represents a request to generate an NFT from a location
 */
struct NFTGenerationRequest: Identifiable, Codable {
    
    /// Unique identifier for the request
    let id = UUID()
    
    /// Location to generate NFT from
    let location: Location
    
    /// When the request was created
    let timestamp: Date
    
    /// Generation priority
    let priority: GenerationPriority
    
    /// Completion promise for async operations
    var completionPromise: ((Result<NFT, NFTError>) -> Void)?
    
    /**
     * Initialize a new generation request
     * 
     * - Parameter location: Location to generate NFT from
     * - Parameter timestamp: Request timestamp
     * - Parameter priority: Generation priority
     */
    init(location: Location, timestamp: Date, priority: GenerationPriority) {
        self.location = location
        self.timestamp = timestamp
        self.priority = priority
    }
}

/**
 * Generation priority levels
 * Determines order of NFT generation
 */
enum GenerationPriority: String, CaseIterable, Codable {
    case low = "Low"
    case normal = "Normal"
    case high = "High"
    case urgent = "Urgent"
    
    /// Display name for UI
    var displayName: String { rawValue }
    
    /// Priority value for sorting
    var value: Int {
        switch self {
        case .low: return 1
        case .normal: return 2
        case .high: return 3
        case .urgent: return 4
        }
    }
}

/**
 * NFT metadata structure
 * Follows OpenSea metadata standard
 */
struct NFTMetadata: Codable {
    
    /// NFT name
    let name: String
    
    /// NFT description
    let description: String
    
    /// NFT image URL
    let image: String
    
    /// NFT attributes/traits
    let attributes: [NFTAttribute]
    
    /// External URL (optional)
    let externalURL: String?
    
    /// Animation URL (optional)
    let animationURL: String?
    
    /// Background color (optional)
    let backgroundColor: String?
    
    enum CodingKeys: String, CodingKey {
        case name, description, image, attributes
        case externalURL = "external_url"
        case animationURL = "animation_url"
        case backgroundColor = "background_color"
    }
}

/**
 * Blockchain status
 * Represents connection status to blockchain network
 */
enum BlockchainStatus: String, CaseIterable {
    case disconnected = "Disconnected"
    case connecting = "Connecting"
    case connected = "Connected"
    case error = "Error"
    
    /// Display name for UI
    var displayName: String { rawValue }
    
    /// Color for UI representation
    var color: String {
        switch self {
        case .disconnected: return "red"
        case .connecting: return "orange"
        case .connected: return "green"
        case .error: return "red"
        }
    }
}

/**
 * NFT-related errors
 * Provides detailed error information for debugging
 */
enum NFTError: Error, LocalizedError {
    case imageGenerationFailed
    case metadataEncodingFailed
    case ipfsNotAvailable
    case ipfsUploadFailed(Error)
    case blockchainNotAvailable
    case blockchainMintingFailed(Error)
    case unknown
    
    /// User-friendly error description
    var errorDescription: String? {
        switch self {
        case .imageGenerationFailed:
            return "Failed to generate NFT image"
        case .metadataEncodingFailed:
            return "Failed to encode NFT metadata"
        case .ipfsNotAvailable:
            return "IPFS service not available"
        case .ipfsUploadFailed(let error):
            return "IPFS upload failed: \(error.localizedDescription)"
        case .blockchainNotAvailable:
            return "Blockchain service not available"
        case .blockchainMintingFailed(let error):
            return "Blockchain minting failed: \(error.localizedDescription)"
        case .unknown:
            return "Unknown NFT error"
        }
    }
}

// MARK: - Mock Classes (for development)

/**
 * Mock Web3 provider
 * Simulates blockchain connectivity for development
 */
class Web3Provider {
    
    let connectionStatus: AnyPublisher<BlockchainStatus, Never>
    
    init(network: String) {
        // Mock connection status
        self.connectionStatus = Just(.connected)
            .eraseToAnyPublisher()
    }
}

/**
 * Mock IPFS client
 * Simulates IPFS operations for development
 */
class IPFSClient {
    
    let gateway: String
    
    init(gateway: String) {
        self.gateway = gateway
    }
    
    func upload(data: Data) -> AnyPublisher<String, Error> {
        // Mock upload - return fake hash
        let fakeHash = "Qm" + String(data.sha256().prefix(44))
        return Just(fakeHash)
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
}

/**
 * Mock NFT contract
 * Simulates smart contract operations for development
 */
class NFTContract {
    
    let address: String
    let abi: String
    
    init(address: String, abi: String) {
        self.address = address
        self.abi = abi
    }
    
    func mint(to: String, tokenId: String, tokenURI: String) -> AnyPublisher<Void, Error> {
        // Mock minting - just return success
        return Just(())
            .setFailureType(to: Error.self)
            .eraseToAnyPublisher()
    }
}

/**
 * Mock NFT contract ABI
 * Placeholder for smart contract interface
 */
struct NFTContractABI {
    static let standard = "standard_erc721_abi"
}

// MARK: - Extensions

extension Data {
    
    /**
     * Calculate SHA256 hash of data
     * 
     * - Returns: SHA256 hash as Data
     */
    func sha256() -> Data {
        var hash = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
        withUnsafeBytes { buffer in
            _ = CC_SHA256(buffer.baseAddress, CC_LONG(count), &hash)
        }
        return Data(hash)
    }
}
