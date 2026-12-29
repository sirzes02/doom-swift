@testable import DoomKit
import Foundation
import Testing

struct WadTests {
    @Test func `the lumps are read in order`() throws {
        let wad = try Wad(data: file(lumps: [("FIRST", [1, 2, 3]), ("MARKER", []), ("LONGNAME", [4])]))
        #expect(wad.lumps.map(\.name) == ["FIRST", "MARKER", "LONGNAME"])
        #expect(wad.lumps.map { Array($0.data) } == [[1, 2, 3], [], [4]])
    }

    @Test func `the bytes of a lump start at 0`() throws {
        let wad = try Wad(data: file(lumps: [("A", [9, 9]), ("B", [7, 8])]))
        let data = try wad["B"].data
        #expect(data.bytes.load(fromByteOffset: 0, as: UInt8.self) == 7)
    }

    @Test func `a file can be a part of other data`() throws {
        let data = Data([0, 0, 0]) + file(lumps: [("A", [5])])
        #expect(try Array(Wad(data: data.dropFirst(3))["A"].data) == [5])
    }

    @Test func `a name is found in lower case and by its first 8 letters`() throws {
        let wad = try Wad(data: file(lumps: [("PLAYPAL", [1]), ("LONGNAME", [2])]))
        #expect(wad.position(of: "playpal") == 0)
        #expect(wad.position(of: "LONGNAMES") == 1)
        #expect(wad.position(of: "NOTHING") == nil)
    }

    @Test func `the last lump with a name wins`() throws {
        let game = try Wad(data: file(lumps: [("A", [1]), ("B", [2])]))
        let patch = try Wad(data: file("PWAD", lumps: [("A", [3])]))
        let both = game + patch
        #expect(both.position(of: "A") == 2)
        #expect(try Array(both["A"].data) == [3])
        #expect(try Array(both["B"].data) == [2])
    }

    @Test func `a missing lump is an error`() {
        #expect(throws: WadError.lumpNotFound(name: "NOTHING")) {
            try Wad(lumps: [])["NOTHING"]
        }
    }

    @Test(arguments: [Data(), Data("IWAD".utf8), Data("this is not a WAD".utf8)])
    func `other files are not a WAD`(data: Data) {
        #expect(throws: WadError.notAWad) { try Wad(data: data) }
    }

    @Test(arguments: [(-1, 12), (1, 12), (0, -1), (0, 13), (Int32.max, Int32.max)])
    func `the directory has to be inside the file`(count: Int32, directory: Int32) {
        let data = Data("IWAD".utf8) + bytes(count) + bytes(directory)
        #expect(throws: WadError.directoryOutOfBounds) { try Wad(data: data) }
    }

    @Test(arguments: [(-1, 0), (0, -1), (0, 29), (28, 1), (Int32.max, Int32.max)])
    func `a lump has to be inside the file`(position: Int32, size: Int32) {
        let entry = bytes(position) + bytes(size) + Data("BAD".utf8) + Data(count: 5)
        let data = Data("IWAD".utf8) + bytes(1) + bytes(12) + entry
        #expect(throws: WadError.lumpOutOfBounds(name: "BAD")) { try Wad(data: data) }
    }

    @Test func `a file that is not a WAD is a single lump`() throws {
        let folder = FileManager.default.temporaryDirectory.appending(path: UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: folder) }

        let demo = folder.appending(path: "demo1.lmp")
        try Data([1, 2]).write(to: demo)
        #expect(try Array(Wad(contentsOf: demo)["DEMO1"].data) == [1, 2])

        let long = folder.appending(path: "verylongname.lmp")
        try Data().write(to: long)
        #expect(throws: WadError.nameTooLong("VERYLONGNAME")) { try Wad(contentsOf: long) }
    }

    /// The WAD is not in the repository, so without it this test is skipped.
    @Test(.enabled(if: FileManager.default.fileExists(atPath: shareware.path)))
    func `the shareware WAD is read`() throws {
        let wad = try Wad(contentsOf: shareware)
        #expect(wad.lumps.count == 1264)
        #expect(wad.lumps.first?.name == "PLAYPAL")
        #expect(try wad["PLAYPAL"].data.count == 14 * 256 * 3)
        #expect(try wad["COLORMAP"].data.count == 34 * 256)
        #expect(wad.position(of: "E1M1") != nil)
    }
}

/// wads/doom1.wad, from the folder of the project.
private let shareware = URL(filePath: #filePath)
    .deletingLastPathComponent()
    .appending(path: "../../../../wads/doom1.wad")
    .standardizedFileURL

private func bytes(_ value: Int32) -> Data {
    let bits = UInt32(bitPattern: value)
    return Data([0, 8, 16, 24].map { UInt8(truncatingIfNeeded: bits >> $0) })
}

/// Makes a WAD: the header, the data of the lumps and the directory.
private func file(_ kind: String = "IWAD", lumps: [(name: String, data: [UInt8])]) -> Data {
    var content = Data()
    var directory = Data()
    for lump in lumps {
        directory += bytes(Int32(12 + content.count)) + bytes(Int32(lump.data.count))
        directory += Data(lump.name.utf8) + Data(count: 8 - lump.name.utf8.count)
        content += lump.data
    }
    return Data(kind.utf8) + bytes(Int32(lumps.count)) + bytes(Int32(12 + content.count)) + content + directory
}
