import CoreGraphics
@testable import DoomKit
import Foundation
import ImageIO
import Testing

struct WadToolTests {
    @Test func `without files it says how to use it`() {
        #expect(throws: ToolError.usage) { try WadTool.run([], folder: .temporaryDirectory) }
        #expect(throws: ToolError.usage) { try WadTool.run(["-map", "E1M1"], folder: .temporaryDirectory) }
    }

    @Test func `the picture is in the middle with the colors of its palette`() throws {
        let image = try Picture(name: "PATCH", palette: 1, from: wad).image
        #expect(image.width == 320)
        #expect(image.height == 200)
        let pixels = try #require(image.dataProvider?.data as Data?)
        #expect(pixels[99 * 320 + 159] == 3)
        #expect(pixels.count { $0 != 0 } == 1)
        #expect(image.colorSpace?.colorTable?[9] == 21)
    }

    @Test func `a palette that is not there is an error`() {
        #expect(throws: ToolError.noPalette(2, count: 2)) { try Picture(name: "PATCH", palette: 2, from: wad) }
    }

    @Test func `the picture is saved as a file`() throws {
        let file = URL.temporaryDirectory.appending(path: "\(UUID().uuidString).png")
        defer { try? FileManager.default.removeItem(at: file) }
        try Picture(name: "PATCH", palette: 0, from: wad).save(to: file)
        let source = try #require(CGImageSourceCreateWithURL(file as CFURL, nil))
        #expect(CGImageSourceCreateImageAtIndex(source, 0, nil)?.width == 320)
    }

    @Test func `a folder that is not there is an error`() throws {
        let picture = try Picture(name: "PATCH", palette: 0, from: wad)
        #expect(throws: ToolError.notSaved("a.png")) { try picture.save(to: URL(filePath: "/nothing/a.png")) }
    }

    /// A patch with only one pixel, of the color 3, and two palettes: one of 10 and another one of 20.
    private let wad = Wad(lumps: [
        Lump(name: "PLAYPAL", data: Data((0 ..< 2 * Palette.size).map { $0 < Palette.size ? 10 : 20 })),
        lump(height: 1, columns: [[(0, [3])]])
    ])
}
