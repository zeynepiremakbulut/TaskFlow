import SwiftUI

enum AppTheme {
    // Dark Developer / Computer Engineering Palette
    static let darkSurface = Color(hex: "#0F1015")
    static let darkSurfaceSecondary = Color(hex: "#1A1C24")
    static let cardWhite = Color(hex: "#171921").opacity(0.94)
    static let cardElevated = Color(hex: "#1F222D")
    static let cardBorder = Color.white.opacity(0.08)
    static let inputSurface = Color(hex: "#1E202A")

    static let limeAccent = Color(hex: "#C5E063")
    static let textPrimary = Color(hex: "#F4F5F8")
    static let textSecondary = Color(hex: "#9095A6")
    static let textOnAccent = Color(hex: "#0D0E12")

    static let purpleTag = Color(hex: "#A78BFA")
    static let purpleTagBg = Color(hex: "#271F42")
    static let meetBlue = Color(hex: "#2563EB")

    // Priority colors (tuned for dark mode)
    static let lowGreen = Color(hex: "#34D399")
    static let lowGreenBg = Color(hex: "#122C24")
    static let mediumAmber = Color(hex: "#FBBF24")
    static let mediumAmberBg = Color(hex: "#2D2211")
    static let highRed = Color(hex: "#F87171")
    static let highRedBg = Color(hex: "#32171B")

    static func priorityColor(_ priority: TaskPriority) -> Color {
        switch priority {
        case .low: return lowGreen
        case .medium: return mediumAmber
        case .high: return highRed
        }
    }

    static func priorityBg(_ priority: TaskPriority) -> Color {
        switch priority {
        case .low: return lowGreenBg
        case .medium: return mediumAmberBg
        case .high: return highRedBg
        }
    }
}

struct PastelMeshBackground: View {
    var body: some View {
        ZStack {
            Color(hex: "#0A0B0F")
            GeometryReader { geo in
                ZStack {
                    // Top deep violet/indigo glow
                    RadialGradient(
                        colors: [Color(hex: "#2E1E59").opacity(0.55), .clear],
                        center: .top,
                        startRadius: 20,
                        endRadius: geo.size.width * 0.65
                    )
                    // Left subtle cyber-teal glow
                    RadialGradient(
                        colors: [Color(hex: "#122B39").opacity(0.55), .clear],
                        center: .init(x: 0.12, y: 0.38),
                        startRadius: 20,
                        endRadius: geo.size.width * 0.55
                    )
                    // Right subtle emerald/lime glow
                    RadialGradient(
                        colors: [Color(hex: "#1D2C16").opacity(0.45), .clear],
                        center: .init(x: 0.9, y: 0.28),
                        startRadius: 20,
                        endRadius: geo.size.width * 0.5
                    )
                    // Bottom deep plum glow
                    RadialGradient(
                        colors: [Color(hex: "#25193E").opacity(0.5), .clear],
                        center: .init(x: 0.78, y: 0.92),
                        startRadius: 20,
                        endRadius: geo.size.width * 0.55
                    )
                }
            }
        }
        .ignoresSafeArea()
    }
}

extension Color {
    init(hex: String) {
        let cleaned = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: cleaned).scanHexInt64(&int)
        let r, g, b: UInt64
        switch cleaned.count {
        case 6:
            (r, g, b) = ((int >> 16) & 0xFF, (int >> 8) & 0xFF, int & 0xFF)
        default:
            (r, g, b) = (255, 255, 255)
        }
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: 1
        )
    }
}
