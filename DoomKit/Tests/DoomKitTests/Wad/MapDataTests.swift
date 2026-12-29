@testable import DoomKit
import Foundation
import Testing

struct MapDataTests {
    @Test func `a reader goes through the values in order`() {
        var reader = RecordReader(Data([0xFF, 0xFF, 0xFF, 0xFF, 65, 66, 0, 0, 0, 0, 0, 0, 3, 0]))
        #expect(reader.integer() == -1)
        #expect(reader.integer(UInt16.self) == 65535)
        #expect(reader.name() == "AB")
        #expect(reader.fixed() == 3)
        #expect(reader.offset == 14)
    }

    @Test func `every record reads exactly its size`() {
        #expect(bytesRead(by: Point.self) == Point.size)
        #expect(bytesRead(by: MapThing.self) == MapThing.size)
        #expect(bytesRead(by: MapLine.self) == MapLine.size)
        #expect(bytesRead(by: MapSide.self) == MapSide.size)
        #expect(bytesRead(by: MapSector.self) == MapSector.size)
        #expect(bytesRead(by: MapSeg.self) == MapSeg.size)
        #expect(bytesRead(by: MapSubSector.self) == MapSubSector.size)
        #expect(bytesRead(by: MapNode.self) == MapNode.size)
    }

    @Test func `the bytes left at the end of a lump are ignored`() {
        let points = lump("VERTEXES", [1, 2, 3, 4, 5]).records(of: Point.self)
        #expect(points == [Point(x: 1, y: 2), Point(x: 3, y: 4)])
    }

    @Test func `a line has one or two sides`() throws {
        let lines = lump("LINEDEFS", [0, 1, 1, 0, 0, 7, -1, 1, 2, 4 + 32, 0, 0, 8, 9]).records(of: MapLine.self)
        try #require(lines.count == 2)
        #expect(lines[0].left == nil)
        #expect(lines[0].flags == .blocking)
        #expect(lines[1].left == 9)
        #expect(lines[1].flags == [.twoSided, .secret])
    }

    @Test func `the angle of a seg is the high half of an angle`() {
        let segs = lump("SEGS", [0, 1, 0x4000, 0, 0, 0, 0, 1, -0x8000, 0, 1, 0]).records(of: MapSeg.self)
        #expect(segs.map(\.angle) == [.degrees90, .degrees180])
    }

    @Test func `a node has its boxes and its children`() throws {
        let node = try #require(
            lump("NODES", [1, 2, 3, 4, 40, 10, 20, 30, 80, 50, 60, 70, 5, -0x8000 + 6]).records(of: MapNode.self).first
        )
        #expect(node.origin == Point(x: 1, y: 2))
        #expect(node.delta == Point(x: 3, y: 4))
        #expect(node.rightBox == BoundingBox(left: 20, bottom: 10, right: 30, top: 40))
        #expect(node.leftBox == BoundingBox(left: 60, bottom: 50, right: 70, top: 80))
        #expect(node.right == .node(5))
        #expect(node.left == .subSector(6))
    }

    @Test func `the lumps are the ones after the name of the map`() throws {
        let wad = Wad(lumps: map("E1M1", vertexes: [1, 1]) + map("E1M2", vertexes: [2, 2]))
        #expect(try MapData(name: "e1m1", from: wad).vertexes == [Point(x: 1, y: 1)])
        #expect(try MapData(name: "E1M2", from: wad).vertexes == [Point(x: 2, y: 2)])
        #expect(try MapData(name: "e1m1", from: wad).name == "E1M1")
    }

    @Test func `without the map or one of its lumps there is an error`() {
        let wad = Wad(lumps: map("E1M1", vertexes: []).dropLast())
        #expect(throws: WadError.lumpNotFound(name: "E1M9")) { try MapData(name: "E1M9", from: wad) }
        #expect(throws: WadError.lumpNotFound(name: "BLOCKMAP")) { try MapData(name: "E1M1", from: wad) }
    }

    /// The WAD is not in the repository, so without it this test is skipped.
    @Test(.enabled(if: FileManager.default.fileExists(atPath: shareware.path)), arguments: 1 ... 9)
    func `the shareware maps are read`(number: Int) throws {
        let map = try MapData(name: "E1M\(number)", from: Wad(contentsOf: shareware))
        #expect(map.things.contains { $0.type == 1 }, "There is no place for the first player")
        #expect(map.lines
            .allSatisfy { map.vertexes.indices.contains($0.start) && map.vertexes.indices.contains($0.end) })
        #expect(map.lines.allSatisfy { $0.flags.contains(.twoSided) == ($0.left != nil) })
        #expect(map.sides.allSatisfy { map.sectors.indices.contains($0.sector) })
        #expect(map.segs.allSatisfy { map.lines.indices.contains($0.line) })
        #expect(map.subSectors.last?.segs.upperBound == map.segs.count)
        #expect(map.nodes.count == map.subSectors.count - 1)
    }
}

/// wads/doom1.wad, from the folder of the project.
private let shareware = URL(filePath: #filePath)
    .deletingLastPathComponent()
    .appending(path: "../../../../wads/doom1.wad")
    .standardizedFileURL

private func bytesRead<Record: WadRecord>(by _: Record.Type) -> Int {
    var reader = RecordReader(Data(count: 100))
    _ = Record(from: &reader)
    return reader.offset
}

/// A lump made of numbers of 16 bits.
private func lump(_ name: String, _ values: [Int]) -> Lump {
    Lump(name: name, data: Data(values.flatMap { [UInt8(truncatingIfNeeded: $0), UInt8(truncatingIfNeeded: $0 >> 8)] }))
}

/// The lumps of a map that only has vertexes.
private func map(_ name: String, vertexes: [Int]) -> [Lump] {
    let names = [
        "THINGS",
        "LINEDEFS",
        "SIDEDEFS",
        "VERTEXES",
        "SEGS",
        "SSECTORS",
        "NODES",
        "SECTORS",
        "REJECT",
        "BLOCKMAP"
    ]
    return [lump(name, [])] + names.map { lump($0, $0 == "VERTEXES" ? vertexes : []) }
}
