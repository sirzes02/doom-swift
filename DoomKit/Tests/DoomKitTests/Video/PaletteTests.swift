@testable import DoomKit
import Foundation
import Testing

struct PaletteTests {
    @Test func `the lump has one palette after another`() {
        let data = Data((0 ..< 2 * Palette.size).map { $0 < Palette.size ? 10 : 20 })
        let palettes = Palette.all(in: Lump(name: "PLAYPAL", data: data))
        #expect(palettes.map(\.bytes.count) == [768, 768])
        #expect(palettes.map(\.bytes.first) == [11, 21])
    }

    /// Some numbers of the original table. Even without brightness, the first half of the colors is 1 more.
    @Test(arguments: [
        (0, 0, 1),
        (0, 127, 128),
        (0, 128, 128),
        (0, 255, 255),
        (1, 0, 2),
        (2, 1, 7),
        (3, 100, 143),
        (4, 0, 16),
        (4, 255, 255)
    ])
    func `the brightness is that of the table`(brightness: Int, value: Int, expected: UInt8) {
        #expect(Palette.level(value, brightness: brightness) == expected)
    }

    @Test func `each brightness is clearer than the last one`() {
        for brightness in 1 ... Palette.maxBrightness {
            #expect(Palette.level(50, brightness: brightness) > Palette.level(50, brightness: brightness - 1))
        }
    }
}
