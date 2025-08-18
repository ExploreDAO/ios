import SwiftUI

/**
 * ExploreDAO Logo View Component
 * 
 * A SwiftUI component that renders the official ExploreDAO logo
 * with the geometric triangle design and gradient colors.
 * The logo represents the bridge between physical exploration
 * and digital asset creation.
 * 
 * Design Elements:
 * - Geometric triangle outline with rounded corners
 * - Circle node positioned at the triangle's base
 * - Purple to magenta gradient (#5B2EFF → #6F2DFF → #FF2EA6)
 * - Optional text label "ExploreDAO"
 * - Scalable vector graphics for crisp display
 * 
 * Usage:
 * - App header branding
 * - Empty state illustrations
 * - Loading screens
 * - Marketing materials
 * 
 * Founded: January 8th, 2022
 * Version: 1.0.0
 * 
 * @author ExploreDAO Team
 * @since January 2022
 */
struct LogoView: View {
    
    /// Size of the logo in points
    let size: CGFloat
    
    /// Whether to display the text label below the symbol
    let showText: Bool
    
    /**
     * Initialize the logo view
     * 
     * - Parameter size: Width and height of the logo in points
     * - Parameter showText: Whether to display the "ExploreDAO" text
     */
    init(size: CGFloat = 100, showText: Bool = true) {
        self.size = size
        self.showText = showText
    }
    
    var body: some View {
        VStack(spacing: 8) {
            // Logo symbol
            logoSymbol
                .frame(width: size, height: size)
            
            // Text label
            if showText {
                logoText
            }
        }
    }
    
    /**
     * The geometric logo symbol (triangle + circle)
     * Rendered using SwiftUI Path and Circle components
     */
    private var logoSymbol: some View {
        ZStack {
            // Triangle outline
            trianglePath
                .stroke(
                    logoGradient,
                    style: StrokeStyle(
                        lineWidth: size * 0.09,
                        lineCap: .round,
                        lineJoin: .round
                    )
                )
            
            // Circle node
            circleNode
        }
    }
    
    /**
     * Triangle path forming the main logo shape
     * Uses proportional sizing based on the logo size
     */
    private var trianglePath: some View {
        Path { path in
            path.move(to: CGPoint(x: size * 0.1, y: size * 0.1))
            path.addLine(to: CGPoint(x: size * 0.1, y: size * 0.7))
            path.addLine(to: CGPoint(x: size * 0.65, y: size * 0.4))
            path.closeSubpath()
        }
    }
    
    /**
     * Circle node positioned at the triangle's base
     * Represents the connection point between physical and digital worlds
     */
    private var circleNode: some View {
        Circle()
            .fill(Color.clear)
            .frame(width: size * 0.22, height: size * 0.22)
            .overlay(
                Circle()
                    .stroke(logoGradient, lineWidth: size * 0.09)
            )
            .offset(x: size * 0.27, y: size * 0.2)
    }
    
    /**
     * The "ExploreDAO" text label
     * Uses the same gradient as the symbol for consistency
     */
    private var logoText: some View {
        Text("ExploreDAO")
            .font(.system(size: size * 0.15, weight: .bold, design: .default))
            .foregroundStyle(logoGradient)
    }
    
    /**
     * Logo gradient from purple to magenta
     * Matches the official brand colors
     */
    private var logoGradient: LinearGradient {
        LinearGradient(
            colors: [
                Color(red: 0.357, green: 0.180, blue: 1.0), // #5B2EFF
                Color(red: 0.435, green: 0.176, blue: 1.0), // #6F2DFF
                Color(red: 1.0, green: 0.180, blue: 0.651)  // #FF2EA6
            ],
            startPoint: .leading,
            endPoint: .trailing
        )
    }
}

#Preview {
    VStack(spacing: 20) {
        LogoView(size: 100, showText: true)
        LogoView(size: 60, showText: false)
        LogoView(size: 150, showText: true)
    }
    .padding()
}
