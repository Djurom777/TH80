import SwiftUI

struct Gradients {
    // Ocean gradient: from deep ocean to dark teal
    static let oceanGradient = LinearGradient(
        gradient: Gradient(colors: [Color.deepOcean, Color.darkTeal]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // Button glow: from primary teal to lighter teal
    static let buttonGlow = LinearGradient(
        gradient: Gradient(colors: [Color.primaryTeal, Color(hex: "#20A393")]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    
    // Card background with subtle gradient
    static let cardGradient = LinearGradient(
        gradient: Gradient(colors: [Color.darkTeal, Color.darkTeal.opacity(0.8)]),
        startPoint: .top,
        endPoint: .bottom
    )
    
    // Success gradient for positive elements
    static let successGradient = LinearGradient(
        gradient: Gradient(colors: [Color.seaGreen, Color.seaGreen.opacity(0.8)]),
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
}
