import Foundation

/// Reads and writes lists of hex colours, for pasting a palette in and copying one out.
enum HexPalette {
    private static let separators = CharacterSet.whitespacesAndNewlines
        .union(CharacterSet(charactersIn: ",;|[](){}\"'`"))

    /// Every hex colour in free-form text, in the order it appears.
    ///
    /// Accepts `#RRGGBB`, `#RRGGBBAA` and `0xRRGGBB` tokens separated by spaces, commas,
    /// semicolons or new lines, so a palette copied from Figma, Coolors or code all work.
    /// Three-digit shorthand needs its `#`, so ordinary words like "bad" aren't read as colours.
    static func parse(_ text: String) -> [RGBAColor] {
        text.components(separatedBy: separators).compactMap { token in
            let digits = token.hasPrefix("#") ? token.dropFirst() : Substring(token)
            if digits.count == 3 && !token.hasPrefix("#") { return nil }
            return RGBAColor(hex: token)
        }
    }

    /// One hex code per line.
    static func format(_ colors: [RGBAColor]) -> String {
        colors.map(\.hexString).joined(separator: "\n")
    }
}
