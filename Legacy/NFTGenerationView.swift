import SwiftUI
import CoreLocation

/**
 * ExploreDAO NFT Generation View
 * 
 * Interface for generating unique NFTs from discovered locations.
 * This view provides users with a step-by-step NFT generation process,
 * including location processing, rarity calculation, and blockchain minting.
 * 
 * Core Features:
 * - Step-by-step NFT generation workflow
 * - Real-time generation progress tracking
 * - Location-based rarity calculation
 * - Blockchain minting integration
 * - Generation status monitoring
 * - Error handling and user feedback
 * 
 * Architecture:
 * - SwiftUI for modern, declarative UI
 * - CoreLocation integration for location data
 * - EnvironmentObject for NFTManager integration
 * - State machine for generation steps
 * - Progress tracking and visual feedback
 * 
 * Founded: January 8th, 2022
 * Version: 1.0.0
 * 
 * @author ExploreDAO Team
 * @since January 2022
 */
struct NFTGenerationView: View {
    
    // MARK: - Properties
    
    /// Location data to generate NFT from
    let location: Location
    
    /// NFT manager for generation operations
    @EnvironmentObject var nftManager: NFTManager
    
    /// Environment dismiss action
    @Environment(\.dismiss) private var dismiss
    
    // MARK: - State Properties
    
    /// Current step in the generation process
    @State private var generationStep: GenerationStep = .preparing
    
    /// Generation progress percentage (0.0 to 1.0)
    @State private var generationProgress: Double = 0.0
    
    /// Generated NFT result
    @State private var generatedNFT: NFT?
    
    /// Whether to show error alert
    @State private var showingError = false
    
    /// Error message to display
    @State private var errorMessage = ""
    
    // MARK: - Generation Step Enum
    
    /**
     * Steps in the NFT generation process
     * Each step includes description, icon, and color information
     */
    enum GenerationStep: String, CaseIterable {
        case preparing = "Preparing"
        case processing = "Processing"
        case minting = "Minting"
        case finalizing = "Finalizing"
        case complete = "Complete"
        
        /// Human-readable description of the step
        var description: String {
            switch self {
            case .preparing:
                return "Preparing location data and metadata"
            case .processing:
                return "Processing location information and calculating rarity"
            case .minting:
                return "Minting NFT on the blockchain"
            case .finalizing:
                return "Finalizing NFT creation and updating collection"
            case .complete:
                return "NFT generated successfully!"
            }
        }
        
        /// Icon name for the step
        var icon: String {
            switch self {
            case .preparing: return "gear"
            case .processing: return "cpu"
            case .minting: return "link.circle"
            case .finalizing: return "checkmark.circle"
            case .complete: return "star.fill"
            }
        }
        
        /// Color theme for the step
        var color: Color {
            switch self {
            case .preparing: return .blue
            case .processing: return .orange
            case .minting: return .purple
            case .finalizing: return .green
            case .complete: return .yellow
            }
        }
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            VStack(spacing: 30) {
                // Header with location information
                headerView
                
                // Generation progress or success view
                if generationStep != .complete {
                    progressView
                } else {
                    successView
                }
                
                Spacer()
                
                // Action buttons for navigation
                actionButtonsView
            }
            .padding()
            .navigationTitle("Generate NFT")
            .navigationBarTitleDisplayMode(.inline)
            .navigationBarItems(
                trailing: Button("Close") {
                    dismiss()
                }
            )
            .background(Color(.systemBackground))
            .onAppear {
                startGeneration()
            }
        }
        .alert("Generation Error", isPresented: $showingError) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
    }
    
    // MARK: - Header View
    
    /**
     * Header view with location preview and generation info
     * Shows the location being processed and generation context
     */
    private var headerView: some View {
        VStack(spacing: 16) {
            // Location preview with icon
            locationPreviewRow
            
            // Generation context information
            generationContextInfo
        }
    }
    
    /**
     * Row showing location preview with icon and name
     */
    private var locationPreviewRow: some View {
        HStack {
            // Location category icon
            ZStack {
                Circle()
                    .fill(Color(hex: location.category.color))
                    .frame(width: 60, height: 60)
                
                Image(systemName: location.category.iconName)
                    .font(.title2)
                    .foregroundColor(.white)
            }
            
            // Location details
            VStack(alignment: .leading, spacing: 4) {
                Text(location.name)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text(location.category.displayName)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text("Rarity: \(location.rarity.displayName)")
                    .font(.caption)
                    .foregroundColor(Color(hex: location.rarity.color))
                    .fontWeight(.medium)
            }
            
            Spacer()
        }
    }
    
    /**
     * Generation context and information display
     */
    private var generationContextInfo: some View {
        VStack(spacing: 8) {
            Text("Generating Unique NFT")
                .font(.headline)
                .foregroundColor(.primary)
            
            Text("Creating a one-of-a-kind NFT based on your location discovery")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
        .padding()
        .background(Color(.secondarySystemBackground))
        .cornerRadius(12)
    }
    
    // MARK: - Progress View
    
    /**
     * Progress view showing current generation step and progress
     * Displays step-by-step progress with visual indicators
     */
    private var progressView: some View {
        VStack(spacing: 24) {
            // Current step indicator
            currentStepIndicator
            
            // Progress bar
            progressBarView
            
            // Step list
            stepListView
        }
    }
    
    /**
     * Current step indicator with icon and description
     */
    private var currentStepIndicator: some View {
        VStack(spacing: 16) {
            // Step icon
            ZStack {
                Circle()
                    .fill(generationStep.color)
                    .frame(width: 80, height: 80)
                
                Image(systemName: generationStep.icon)
                    .font(.title)
                    .foregroundColor(.white)
            }
            
            // Step information
            VStack(spacing: 8) {
                Text(generationStep.rawValue)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text(generationStep.description)
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
    }
    
    /**
     * Progress bar showing overall generation progress
     */
    private var progressBarView: some View {
        VStack(spacing: 8) {
            HStack {
                Text("Overall Progress")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Text("\(Int(generationProgress * 100))%")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.primary)
            }
            
            // Progress bar
            GeometryReader { geometry in
                ZStack(alignment: .leading) {
                    Rectangle()
                        .fill(Color(.tertiarySystemBackground))
                        .frame(height: 8)
                        .cornerRadius(4)
                    
                    Rectangle()
                        .fill(
                            LinearGradient(
                                colors: [generationStep.color, generationStep.color.opacity(0.7)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )
                        .frame(width: geometry.size.width * generationProgress, height: 8)
                        .cornerRadius(4)
                }
            }
            .frame(height: 8)
        }
    }
    
    /**
     * List of all generation steps with completion status
     */
    private var stepListView: some View {
        VStack(spacing: 12) {
            ForEach(GenerationStep.allCases, id: \.self) { step in
                StepRow(
                    step: step,
                    isCurrent: step == generationStep,
                    isCompleted: isStepCompleted(step)
                )
            }
        }
    }
    
    // MARK: - Success View
    
    /**
     * Success view displayed when generation is complete
     * Shows generated NFT information and next steps
     */
    private var successView: some View {
        VStack(spacing: 24) {
            // Success icon
            ZStack {
                Circle()
                    .fill(Color.green)
                    .frame(width: 100, height: 100)
                
                Image(systemName: "checkmark")
                    .font(.system(size: 50, weight: .bold))
                    .foregroundColor(.white)
            }
            
            // Success message
            VStack(spacing: 12) {
                Text("NFT Generated Successfully!")
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Text("Your unique NFT has been created and minted on the blockchain")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            // Generated NFT preview if available
            if let nft = generatedNFT {
                nftPreviewCard(nft: nft)
            }
        }
    }
    
    /**
     * NFT preview card showing generated NFT information
     * 
     * - Parameter nft: Generated NFT to display
     * - Returns: View showing NFT preview
     */
    private func nftPreviewCard(nft: NFT) -> some View {
        VStack(spacing: 12) {
            Text("Generated NFT")
                .font(.headline)
                .foregroundColor(.primary)
            
            HStack(spacing: 16) {
                // NFT image placeholder
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color(hex: nft.rarity.color).opacity(0.2))
                    .frame(width: 60, height: 60)
                    .overlay(
                        Image(systemName: "photo")
                            .foregroundColor(Color(hex: nft.rarity.color))
                    )
                
                // NFT details
                VStack(alignment: .leading, spacing: 4) {
                    Text(nft.name)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    Text("Rarity: \(nft.rarity.displayName)")
                        .font(.caption)
                        .foregroundColor(Color(hex: nft.rarity.color))
                }
                
                Spacer()
            }
            .padding()
            .background(Color(.tertiarySystemBackground))
            .cornerRadius(12)
        }
    }
    
    // MARK: - Action Buttons View
    
    /**
     * Action buttons for navigation and completion
     * Provides different options based on generation state
     */
    private var actionButtonsView: some View {
        VStack(spacing: 12) {
            if generationStep == .complete {
                // Completion actions
                Button(action: viewGeneratedNFT) {
                    HStack {
                        Image(systemName: "eye")
                        Text("View NFT")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
                
                Button(action: dismiss) {
                    HStack {
                        Image(systemName: "checkmark")
                        Text("Done")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.tertiarySystemBackground))
                    .foregroundColor(.primary)
                    .cornerRadius(12)
                }
            } else {
                // Generation in progress
                Button(action: cancelGeneration) {
                    HStack {
                        Image(systemName: "xmark")
                        Text("Cancel Generation")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red)
                    .foregroundColor(.white)
                    .cornerRadius(12)
                }
            }
        }
    }
    
    // MARK: - Helper Methods
    
    /**
     * Check if a generation step is completed
     * 
     * - Parameter step: Step to check completion status for
     * - Returns: True if the step is completed
     */
    private func isStepCompleted(_ step: GenerationStep) -> Bool {
        let stepIndex = GenerationStep.allCases.firstIndex(of: step) ?? 0
        let currentIndex = GenerationStep.allCases.firstIndex(of: generationStep) ?? 0
        return stepIndex < currentIndex
    }
    
    /**
     * Start the NFT generation process
     * Initiates the step-by-step generation workflow
     */
    private func startGeneration() {
        // Simulate generation process
        simulateGeneration()
    }
    
    /**
     * Simulate the NFT generation process
     * Updates steps and progress for demonstration
     */
    private func simulateGeneration() {
        let steps = GenerationStep.allCases
        var currentStepIndex = 0
        
        Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { timer in
            if currentStepIndex < steps.count {
                generationStep = steps[currentStepIndex]
                generationProgress = Double(currentStepIndex + 1) / Double(steps.count)
                currentStepIndex += 1
            } else {
                timer.invalidate()
                // Generate sample NFT
                generatedNFT = NFT.sampleData[0]
            }
        }
    }
    
    /**
     * Cancel the current generation process
     * Stops generation and returns to previous view
     */
    private func cancelGeneration() {
        // Stop generation process
        dismiss()
    }
    
    /**
     * View the generated NFT
     * Navigates to NFT detail view
     */
    private func viewGeneratedNFT() {
        // Navigate to NFT detail view
        dismiss()
    }
}

// MARK: - Step Row Component

/**
 * Step row component for displaying generation steps
 * Shows step information with completion status
 */
struct StepRow: View {
    
    /// Generation step to display
    let step: NFTGenerationView.GenerationStep
    
    /// Whether this is the current step
    let isCurrent: Bool
    
    /// Whether this step is completed
    let isCompleted: Bool
    
    var body: some View {
        HStack(spacing: 16) {
            // Step status icon
            ZStack {
                Circle()
                    .fill(stepStatusColor)
                    .frame(width: 32, height: 32)
                
                if isCompleted {
                    Image(systemName: "checkmark")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundColor(.white)
                } else if isCurrent {
                    Image(systemName: step.icon)
                        .font(.caption)
                        .foregroundColor(.white)
                } else {
                    Image(systemName: "circle")
                        .font(.caption)
                        .foregroundColor(.white.opacity(0.5))
                }
            }
            
            // Step information
            VStack(alignment: .leading, spacing: 2) {
                Text(step.rawValue)
                    .font(.subheadline)
                    .fontWeight(isCurrent ? .bold : .medium)
                    .foregroundColor(isCurrent ? .primary : .secondary)
                
                Text(step.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(stepBackgroundColor)
        .cornerRadius(12)
    }
    
    /// Color for step status icon
    private var stepStatusColor: Color {
        if isCompleted {
            return .green
        } else if isCurrent {
            return step.color
        } else {
            return .gray
        }
    }
    
    /// Background color for step row
    private var stepBackgroundColor: Color {
        if isCurrent {
            return step.color.opacity(0.1)
        } else if isCompleted {
            return Color.green.opacity(0.1)
        } else {
            return Color(.tertiarySystemBackground)
        }
    }
}

// MARK: - Preview

#Preview {
    NFTGenerationView(location: Location.sampleData[0])
        .environmentObject(NFTManager())
}
