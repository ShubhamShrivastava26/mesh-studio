import Testing
@testable import MeshStudio

struct HexPaletteTests {
    @Test func readsTheCommonFormats() {
        let colors = HexPalette.parse("#FF0000, 00ff00\n#00F; 0x0000FF [#11223380]")
        #expect(colors.map(\.hexString) == ["#FF0000", "#00FF00", "#0000FF", "#0000FF", "#11223380"])
    }

    @Test func ignoresWordsThatLookLikeShorthand() {
        #expect(HexPalette.parse("bad add cafe #abc").map(\.hexString) == ["#AABBCC"])
    }

    @Test func roundTripsThroughText() {
        let colors = [Fixtures.red, RGBAColor(hex: "#7B5CFF")!, Fixtures.white]
        #expect(HexPalette.parse(HexPalette.format(colors)) == colors.map { RGBAColor(hex: $0.hexString)! })
    }

    @Test(arguments: ["", "#", "#12", "#12345", "#GGGGGG", "1234567"])
    func rejectsInvalidCodes(text: String) {
        #expect(RGBAColor(hex: text) == nil)
    }

    @Test func clampsOutOfRangeComponents() {
        let color = RGBAColor(red: 1.4, green: -0.2, blue: 0.5)
        #expect(color.red == 1)
        #expect(color.green == 0)
    }
}
