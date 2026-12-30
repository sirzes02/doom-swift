@testable import DoomKit
import Foundation
import Testing

struct LevelTests {
    @Test func `the parts have each other`() throws {
        let level = try Level(twoRooms())
        let step = level.lines[6]
        #expect(step.right.sector === level.sectors[0])
        #expect(step.left?.sector === level.sectors[1])
        #expect(level.lines[0].left == nil)
        #expect(step.start == Point(x: 100, y: 100))
        #expect(level.playerStart?.position == Point(x: 50, y: 50))
    }

    @Test func `a sector that changes does it for all its lines`() throws {
        let level = try Level(twoRooms())
        level.sectors[1].ceilingHeight = 8
        #expect(level.lines[6].left?.sector.ceilingHeight == 8)
        #expect(level.lines[3].right.sector.ceilingHeight == 8)
    }

    @Test func `each sector has its lines, and the shared one is in both`() throws {
        let level = try Level(twoRooms())
        let numbers = level.sectors.map { sector in
            sector.lines.map { line in level.lines.firstIndex { $0 === line } }
        }
        #expect(numbers == [[0, 1, 2, 6], [3, 4, 5, 6]])
    }

    @Test func `a dash is no texture`() throws {
        let level = try Level(twoRooms())
        #expect(level.lines[0].right.middleTexture == "BRICK")
        #expect(level.lines[0].right.topTexture == nil)
    }

    @Test func `a seg knows what is behind it`() throws {
        let level = try Level(twoRooms())
        let right = level.bsp.subSector(at: Point(x: 150, y: 50))
        #expect(right.segs.count == 4)
        #expect(right.segs.first?.backSector == nil)

        let step = try #require(right.segs.last)
        #expect(step.side === level.lines[6].left)
        #expect(step.frontSector === level.sectors[1])
        #expect(step.backSector === level.sectors[0])
    }

    @Test func `the cuts lead to the room of a point`() throws {
        let level = try Level(twoRooms())
        #expect(level.bsp.subSector(at: Point(x: 99, y: 50)).sector === level.sectors[0])
        #expect(level.bsp.subSector(at: Point(x: 101, y: 50)).sector === level.sectors[1])
    }

    @Test func `the pieces are visited from near to far, until one is enough`() throws {
        let level = try Level(twoRooms())
        var visited: [Int] = []
        let isComplete = level.bsp.visit(from: Point(x: 150, y: 50)) { subSector in
            visited.append(subSector.segs.startIndex)
            return true
        }
        #expect(visited == [4, 0])
        #expect(isComplete)

        visited = []
        level.bsp.visit(from: Point(x: 50, y: 50)) { subSector in
            visited.append(subSector.segs.startIndex)
            return false
        }
        #expect(visited == [0])
    }

    @Test func `nothing is left when the level ends`() throws {
        weak var sector: Sector?
        weak var line: Line?
        do {
            let level = try Level(twoRooms())
            sector = level.sectors[0]
            line = level.lines[6]
            #expect(sector != nil)
            #expect(line != nil)
            withExtendedLifetime(level) {}
        }
        #expect(sector == nil)
        #expect(line == nil)
    }

    @Test(arguments: [
        // To the north, east, northeast and northwest. On the cut itself, the side is the one of the original
        (Point(x: 0, y: 10), [true, false, true]),
        (Point(x: 10, y: 0), [true, false, false]),
        (Point(x: 10, y: 10), [true, false, true]),
        (Point(x: -10, y: 10), [true, true, false])
    ])
    func `a cut has two sides`(delta: Point, isOnLeft: [Bool]) {
        let node = node(delta: delta)
        let points = [Point(x: -5, y: 5), Point(x: 5, y: -5), Point(x: 0, y: 0)]
        #expect(points.map { node.isOnLeft($0) } == isOnLeft)
    }

    /// The WAD is not in the repository, so without it this test is skipped.
    @Test(.enabled(if: FileManager.default.fileExists(atPath: shareware.path)), arguments: 1 ... 9)
    func `in the shareware maps each seg is in its own piece`(number: Int) throws {
        let level = try Level(MapData(name: "E1M\(number)", from: Wad(contentsOf: shareware)))
        #expect(level.sectors.allSatisfy { sector in
            sector.lines.allSatisfy { $0.right.sector === sector || $0.left?.sector === sector }
        })
        let start = try #require(level.playerStart)
        #expect(!level.bsp.subSector(at: start.position).sector.lines.isEmpty)
    }

    private func node(delta: Point) -> MapNode {
        let values = [0, 0, Int(delta.x), Int(delta.y)] + Array(repeating: 0, count: 10)
        var reader = RecordReader(words(values))
        return MapNode(from: &reader)
    }
}

/// wads/doom1.wad, from the folder of the project.
private let shareware = URL(filePath: #filePath)
    .deletingLastPathComponent()
    .appending(path: "../../../../wads/doom1.wad")
    .standardizedFileURL

/// Two square rooms of 100 x 100, side by side. The line 6 is between them, and the player is in the first one.
///
///     2---1---4       1
///     | 0 | 1 |     0   2 ...
///     1---0---5
func twoRooms() throws -> MapData {
    try MapData(name: "E1M1", from: Wad(lumps: twoRoomsLumps()))
}

func twoRoomsLumps() -> [Lump] {
    let vertexes = [100, 0, 0, 0, 0, 100, 100, 100, 200, 100, 200, 0]
    let walls = [(0, 1, 0), (1, 2, 0), (2, 3, 0), (3, 4, 1), (4, 5, 1), (5, 0, 1)]
    let lines = walls.enumerated().flatMap { [$1.0, $1.1, 1, 0, 0, $0, -1] } + [3, 0, 4, 0, 0, 6, 7]
    let sides = (walls.map { ("BRICK", $0.2) } + [("-", 0), ("-", 1)]).reduce(into: Data()) { data, side in
        data += words([0, 0]) + name("-") + name("-") + name(side.0) + words([side.1])
    }
    let sectors = [0, 16].reduce(into: Data()) { data, floor in
        data += words([floor, 128]) + name("FLOOR") + name("CEIL") + words([160, 0, 0])
    }
    let segs = [0, 1, 2, 6, 3, 4, 5].flatMap { line in
        let ends = line == 6 ? (3, 0) : (walls[line].0, walls[line].1)
        // To the west, to the north, to the east and to the south
        let angle = [-0x8000, 0x4000, 0, 0, -0x4000, -0x8000, -0x4000][line]
        return [ends.0, ends.1, angle, line, 0, 0]
    } + [0, 3, 0x4000, 6, 1, 0]

    let lumps = [
        ("E1M1", Data()), ("THINGS", words([50, 50, 0, 1, 7])), ("LINEDEFS", words(lines)), ("SIDEDEFS", sides),
        ("VERTEXES", words(vertexes)), ("SEGS", words(segs)), ("SSECTORS", words([4, 0, 4, 4])),
        // The cut goes to the north: the first room is on its left
        ("NODES", words([100, 0, 0, 100, 100, 0, 100, 200, 100, 0, 0, 100, -0x8000 + 1, -0x8000])),
        ("SECTORS", sectors), ("REJECT", Data()), ("BLOCKMAP", Data())
    ]
    return lumps.map { Lump(name: $0, data: $1) }
}

private func words(_ values: [Int]) -> Data {
    Data(values.flatMap { [UInt8(truncatingIfNeeded: $0), UInt8(truncatingIfNeeded: $0 >> 8)] })
}

private func name(_ text: String) -> Data {
    Data(text.utf8) + Data(count: 8 - text.utf8.count)
}
