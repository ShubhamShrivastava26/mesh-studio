import Foundation

/// An sRGB colour with every component in `0...1`.
///
/// Kept as plain numbers so documents encode to readable JSON and the model
/// stays free of SwiftUI. `Color` conversions live in `RGBAColor+SwiftUI.swift`.
struct RGBAColor: Codable, Hashable, Sendable {
    var red: Double
    var green: Double
    var blue: Double
    var alpha: Double

    init(red: Double, green: Double, blue: Double, alpha: Double = 1) {
        self.red = red.clamped(to: 0...1)
        self.green = green.clamped(to: 0...1)
        self.blue = blue.clamped(to: 0...1)
        self.alpha = alpha.clamped(to: 0...1)
    }

    /// Reads `#RGB`, `#RRGGBB` or `#RRGGBBAA`, with or without the leading `#` or `0x`.
    init?(hex: String) {
        var text = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if text.hasPrefix("#") {
            text.removeFirst()
        } else if text.lowercased().hasPrefix("0x") {
            text.removeFirst(2)
        }
        guard !text.isEmpty, text.allSatisfy(\.isHexDigit) else { return nil }

        if text.count == 3 {
            text = text.map { "\($0)\($0)" }.joined()
        }
        guard text.count == 6 || text.count == 8, let value = UInt64(text, radix: 16) else {
            return nil
        }

        func channel(_ shift: UInt64) -> Double {
            Double((value >> shift) & 0xFF) / 255
        }

        if text.count == 6 {
            self.init(red: channel(16), green: channel(8), blue: channel(0))
        } else {
            self.init(red: channel(24), green: channel(16), blue: channel(8), alpha: channel(0))
        }
    }

    /// `#RRGGBB`, or `#RRGGBBAA` when the colour isn't fully opaque.
    var hexString: String {
        func byte(_ component: Double) -> Int { Int((component * 255).rounded()) }
        if byte(alpha) < 255 {
            return String(format: "#%02X%02X%02X%02X", byte(red), byte(green), byte(blue), byte(alpha))
        }
        return String(format: "#%02X%02X%02X", byte(red), byte(green), byte(blue))
    }

    /// Linear blend between two colours; `fraction` 0 gives `self`, 1 gives `other`.
    func mixed(with other: RGBAColor, by fraction: Double) -> RGBAColor {
        RGBAColor(
            red: red + (other.red - red) * fraction,
            green: green + (other.green - green) * fraction,
            blue: blue + (other.blue - blue) * fraction,
            alpha: alpha + (other.alpha - alpha) * fraction
        )
    }
}

extension Comparable {
    func clamped(to range: ClosedRange<Self>) -> Self {
        min(max(self, range.lowerBound), range.upperBound)
    }
}
