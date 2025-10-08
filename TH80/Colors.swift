import SwiftUI

extension Color {
    // Background (deep ocean)
    static let deepOcean = Color(hex: "#0B1F2A")
    
    // Cards/panels (dark teal)
    static let darkTeal = Color(hex: "#132E3C")
    
    // Primary button (teal)
    static let primaryTeal = Color(hex: "#1E8E7E")
    
    // Accent (sunset gold)
    static let sunsetGold = Color(hex: "#F3B33D")
    
    // Positive/success (sea green)
    static let seaGreen = Color(hex: "#2EC27E")
    
    // Danger/reset (red)
    static let dangerRed = Color(hex: "#E14D4D")
    
    // Main text
    static let mainText = Color(hex: "#EAF2F7")
    
    // Secondary text
    static let secondaryText = Color(hex: "#9BB8C7")
    
    // Borders/dividers
    static let borderColor = Color(hex: "#1F3A4A")
    
    // Helper initializer for hex colors
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}
