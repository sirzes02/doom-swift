@testable import DoomKit
import Foundation
import Testing

struct MapSvgTests {
    @Test func `an element without children closes itself`() {
        #expect(SvgElement("line", ["x1": 1, "stroke": "red"]).description == #"<line x1="1" stroke="red"/>"#)
    }

    @Test func `a builder takes elements and loops`() {
        let group = SvgElement("g") {
            SvgElement("a")
            for number in 1 ... 2 {
                SvgElement("b", ["n": number])
            }
        }
        #expect(group.description == """
        <g>
        <a/>
        <b n="1"/>
        <b n="2"/>
        </g>
        """)
    }

    @Test func `the image has the map inside with a margin`() throws {
        let svg = try MapSvg(map()).description
        #expect(svg.contains(#"viewBox="-64 -264 228 328""#))
    }

    @Test func `the color of a line says what it is`() throws {
        let svg = try MapSvg(map()).description
        #expect(svg.contains(#"<line x1="0" y1="0" x2="100" y2="-200" stroke="red"/>"#))
        #expect(svg.contains(#"<line x1="100" y1="-200" x2="0" y2="0" stroke="dimgray"/>"#))
        #expect(svg.contains(#"<line x1="0" y1="0" x2="0" y2="0" stroke="gold"/>"#))
    }

    @Test func `the things are circles, without those of several players`() throws {
        let svg = try MapSvg(map()).description
        #expect(svg.contains(#"<circle cx="10" cy="-20" r="24" fill="lime"/>"#))
        #expect(svg.contains(#"<circle cx="30" cy="-40" r="12" fill="deepskyblue"/>"#))
        #expect(svg.components(separatedBy: "<circle").count == 3)
    }

    @Test func `the lines of the room are green`() throws {
        let map = try twoRooms()
        let svg = MapSvg(map, room: Level(map).sectors[0]).description
        #expect(svg.contains(#"<line x1="100" y1="0" x2="0" y2="0" stroke="lime"/>"#))
        #expect(svg.components(separatedBy: "lime\"/>").count == 1 + 4 + 1)
    }

    /// Two vertexes; a wall, a step and a door; the player, a monster, and a weapon only for several players.
    private func map() throws -> MapData {
        let parts: KeyValuePairs = [
            "E1M1": [],
            "THINGS": [10, 20, 0, 1, 7, 30, 40, 0, 3004, 7, 50, 60, 0, 2001, 16 + 7],
            "LINEDEFS": [0, 1, 1, 0, 0, 0, -1, 1, 0, 4, 0, 0, 0, 1, 0, 0, 4, 1, 0, 0, 1],
            "SIDEDEFS": [], "VERTEXES": [0, 0, 100, 200], "SEGS": [], "SSECTORS": [], "NODES": [], "SECTORS": [],
            "REJECT": [], "BLOCKMAP": []
        ]
        let lumps = parts.map { name, values in
            Lump(
                name: name,
                data: Data(values.flatMap { [UInt8(truncatingIfNeeded: $0), UInt8(truncatingIfNeeded: $0 >> 8)] })
            )
        }
        return try MapData(name: "E1M1", from: Wad(lumps: lumps))
    }
}
