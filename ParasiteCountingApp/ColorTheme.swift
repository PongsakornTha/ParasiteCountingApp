import SwiftUI

// MARK: - Enhanced Vibrant Color Theme
// Lemon Green and Orange - Premium Classy Edition

extension Color {
    // MARK: Primary Colors - Lemon Green Spectrum (Maximum Vibrancy)
    static let lemonGreen = Color(red: 0.75, green: 1.0, blue: 0.0)        // Electric lemon green
    static let lemonGreenLight = Color(red: 0.92, green: 1.0, blue: 0.5)   // Luminous light lemon
    static let lemonGreenDark = Color(red: 0.50, green: 0.80, blue: 0.0)   // Rich deep lemon
    
    // MARK: Complementary Colors - Orange Spectrum (Maximum Vibrancy)
    static let parasiteOrange = Color(red: 1.0, green: 0.50, blue: 0.0)    // Brilliant orange
    static let parasiteOrangeLight = Color(red: 1.0, green: 0.70, blue: 0.25) // Warm light orange
    static let parasiteOrangeDark = Color(red: 0.90, green: 0.35, blue: 0.0)  // Deep burnt orange
    
    // MARK: Accent Colors (Premium)
    static let citrusYellow = Color(red: 1.0, green: 0.95, blue: 0.0)      // Brilliant yellow
    static let mintAccent = Color(red: 0.6, green: 1.0, blue: 0.4)         // Vibrant mint
    static let neonGlow = Color(red: 0.85, green: 1.0, blue: 0.2)          // Neon highlight
    
    // MARK: Backgrounds (Subtle and Classy)
    static let warmBackground = Color(red: 0.99, green: 0.97, blue: 0.89)  // Warm cream
    static let coolBackground = Color(red: 0.93, green: 0.99, blue: 0.91)  // Cool mint white
    static let softWhite = Color(red: 0.98, green: 0.98, blue: 0.95)       // Soft white
}

// MARK: - Premium Gradient Definitions
extension LinearGradient {
    static let vibrantCitrus = LinearGradient(
        colors: [.lemonGreen, .citrusYellow, .parasiteOrange],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let electricLemon = LinearGradient(
        colors: [.neonGlow, .lemonGreen, .lemonGreenDark],
        startPoint: .top,
        endPoint: .bottom
    )
    
    static let fireOrange = LinearGradient(
        colors: [.parasiteOrangeLight, .parasiteOrange, .parasiteOrangeDark],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    static let sunsetGlow = LinearGradient(
        colors: [.citrusYellow, .parasiteOrange],
        startPoint: .leading,
        endPoint: .trailing
    )
    
    static let freshMint = LinearGradient(
        colors: [.mintAccent, .lemonGreen],
        startPoint: .leading,
        endPoint: .trailing
    )
}

// MARK: - Radial Gradients for Depth
extension RadialGradient {
    static let orangeGlow = RadialGradient(
        colors: [.parasiteOrangeLight, .parasiteOrange.opacity(0.3), .clear],
        center: .center,
        startRadius: 5,
        endRadius: 100
    )
    
    static let lemonGlow = RadialGradient(
        colors: [.lemonGreenLight, .lemonGreen.opacity(0.3), .clear],
        center: .center,
        startRadius: 5,
        endRadius: 100
    )
}

// MARK: - Premium Shadow & Effect Modifiers
extension View {
    /// Vibrant citrus shadow with color
    func citrusShadow(intensity: CGFloat = 1.0) -> some View {
        self.shadow(color: Color.parasiteOrange.opacity(0.3 * intensity), radius: 12, x: 0, y: 6)
            .shadow(color: Color.parasiteOrange.opacity(0.15 * intensity), radius: 4, x: 0, y: 2)
    }
    
    /// Electric lemon glow effect
    func lemonGlow(intensity: CGFloat = 1.0) -> some View {
        self.shadow(color: Color.lemonGreen.opacity(0.4 * intensity), radius: 16, x: 0, y: 0)
            .shadow(color: Color.lemonGreen.opacity(0.2 * intensity), radius: 8, x: 0, y: 0)
    }
    
    /// Combined vibrant glow
    func vibrantGlow() -> some View {
        self
            .shadow(color: Color.lemonGreen.opacity(0.3), radius: 12, x: -4, y: 0)
            .shadow(color: Color.parasiteOrange.opacity(0.3), radius: 12, x: 4, y: 0)
    }
    
    /// Luxury glass effect
    func luxuryGlass() -> some View {
        self
            .background(.ultraThinMaterial)
            .overlay {
                RoundedRectangle(cornerRadius: 16)
                    .stroke(
                        LinearGradient(
                            colors: [.white.opacity(0.5), .white.opacity(0.1)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            }
    }
}

// MARK: - Animated Color Modifiers
struct PulseEffect: ViewModifier {
    @State private var isPulsing = false
    let color: Color
    
    func body(content: Content) -> some View {
        content
            .shadow(color: color.opacity(isPulsing ? 0.6 : 0.2), radius: isPulsing ? 20 : 8)
            .animation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true), value: isPulsing)
            .onAppear { isPulsing = true }
    }
}

extension View {
    func pulsingGlow(color: Color) -> some View {
        modifier(PulseEffect(color: color))
    }
}
