@testable import DoomKit
import Foundation
import Testing

struct GameTests {
    @Test func `without a WAD there is an error that says where it looked`() {
        #expect(throws: GameError.noWad(folder: "/nothing")) { try Game(environment: ["DOOMWADDIR": "/nothing"]) }
        #expect(GameError.noWad(folder: "/nothing").localizedDescription == "There is no WAD of the game in /nothing")
    }

    @Test func `the first file of the list is the one that is used`() throws {
        let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }

        try wad(color: 1).write(to: folder.appending(path: "doom1.wad"))
        #expect(try Game(environment: ["DOOMWADDIR": folder.path]).frame().pixels.first == 1)

        try wad(color: 2).write(to: folder.appending(path: "doom2.wad"))
        let frame = try Game(environment: ["DOOMWADDIR": folder.path]).frame()
        #expect(frame.pixels.first == 2)
        #expect(frame.pixels.count == Frame.width * Frame.height)
        #expect(frame.colors.count == Palette.size)
    }

    @Test func `the imp moves with the time and the keys`() throws {
        let folder = URL.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }
        try wad(color: 1).write(to: folder.appending(path: "doom1.wad"))

        var game = try Game(environment: ["DOOMWADDIR": folder.path])
        #expect(game.frame().pixels.firstIndex(of: 9) == 120 * Frame.width + 160)

        game.handle(.keyDown("d"))
        game.update(at: .now + .seconds(60))
        #expect(game.frame().pixels.firstIndex(of: 9) == 120 * Frame.width + 170)

        game.releaseKeys()
        game.update(at: .now + .seconds(120))
        #expect(game.frame().pixels.firstIndex(of: 9) == 120 * Frame.width + 170)
    }

    /// A WAD with a palette, a title of a single pixel and an imp of another one, of the color 9.
    private func wad(color: UInt8) -> Data {
        let lumps = [
            ("PLAYPAL", Data(count: Palette.size)),
            ("TITLEPIC", lump(height: 1, columns: [[(0, [color])]]).data)
        ] + ImpWalk.sprites.map { ($0, lump(height: 1, columns: [[(0, [9])]]).data) }
        var content = Data()
        var directory = Data()
        for (name, data) in lumps {
            directory += number(12 + content.count) + number(data.count)
            directory += Data(name.utf8) + Data(count: 8 - name.utf8.count)
            content += data
        }
        return Data("IWAD".utf8) + number(lumps.count) + number(12 + content.count) + content + directory
    }

    private func number(_ value: Int) -> Data {
        Data([0, 8, 16, 24].map { UInt8(truncatingIfNeeded: value >> $0) })
    }
}
