import SwiftUI

// Theme-independent palette. No system semantic colors anywhere.
enum TideTheme {
    // Sky / dawn
    static let skyTop = Color(red: 0.74, green: 0.86, blue: 0.92)
    static let skyBottom = Color(red: 0.97, green: 0.93, blue: 0.86)
    static let dawn = Color(red: 0.98, green: 0.74, blue: 0.58)

    // Water
    static let waterDeep = Color(red: 0.11, green: 0.45, blue: 0.50)
    static let waterMid = Color(red: 0.20, green: 0.62, blue: 0.64)
    static let waterLight = Color(red: 0.42, green: 0.78, blue: 0.78)
    static let foam = Color(red: 0.93, green: 0.98, blue: 0.97)

    // Sand
    static let sand = Color(red: 0.95, green: 0.90, blue: 0.78)
    static let sandWet = Color(red: 0.85, green: 0.79, blue: 0.64)
    static let sandDark = Color(red: 0.74, green: 0.66, blue: 0.50)

    // Surfaces
    static let background = Color(red: 0.96, green: 0.97, blue: 0.97)
    static let card = Color(red: 1.0, green: 1.0, blue: 1.0)
    static let cardAlt = Color(red: 0.92, green: 0.95, blue: 0.95)

    // Text
    static let textPrimary = Color(red: 0.13, green: 0.24, blue: 0.27)
    static let textSecondary = Color(red: 0.36, green: 0.46, blue: 0.48)
    static let textOnAccent = Color(red: 1.0, green: 1.0, blue: 1.0)

    // Accents
    static let accent = Color(red: 0.12, green: 0.55, blue: 0.58)
    static let accentSoft = Color(red: 0.78, green: 0.91, blue: 0.90)
    static let brine = Color(red: 0.20, green: 0.62, blue: 0.64)
    static let pearl = Color(red: 0.86, green: 0.80, blue: 0.92)
    static let pearlDeep = Color(red: 0.55, green: 0.45, blue: 0.72)
    static let coral = Color(red: 0.96, green: 0.56, blue: 0.50)
    static let gold = Color(red: 0.95, green: 0.78, blue: 0.42)

    static let shadow = Color.black.opacity(0.08)
    static let divider = Color(red: 0.86, green: 0.89, blue: 0.89)
    static let disabled = Color(red: 0.80, green: 0.83, blue: 0.83)
}

// Number abbreviation: K / M / B / T / Qa / Qi ...
enum TideFormat {
    private static let suffixes = ["", "K", "M", "B", "T", "Qa", "Qi", "Sx", "Sp", "Oc", "No", "De"]

    static func short(_ value: Double) -> String {
        if value.isNaN || value.isInfinite { return "0" }
        let v = max(0, value)
        if v < 1000 {
            if v < 10 && v != floor(v) {
                return String(format: "%.1f", v)
            }
            return String(Int(v))
        }
        var idx = 0
        var n = v
        while n >= 1000 && idx < suffixes.count - 1 {
            n /= 1000
            idx += 1
        }
        if n >= 100 {
            return String(format: "%.0f%@", n, suffixes[idx])
        } else if n >= 10 {
            return String(format: "%.1f%@", n, suffixes[idx])
        } else {
            return String(format: "%.2f%@", n, suffixes[idx])
        }
    }

    static func shortInt(_ value: Int) -> String { short(Double(value)) }

    static func rate(_ value: Double) -> String { short(value) + "/s" }

    static func percent(_ value: Double) -> String {
        return String(format: "%.0f%%", value * 100)
    }

    static func multiplier(_ value: Double) -> String {
        if value >= 100 { return String(format: "x%.0f", value) }
        if value >= 10 { return String(format: "x%.1f", value) }
        return String(format: "x%.2f", value)
    }
}
