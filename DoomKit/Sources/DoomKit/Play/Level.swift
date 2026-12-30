// Ported from linuxdoom-1.10/p_setup.c (P_SetupLevel, P_GroupLines)
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

/// A map ready to be played: its parts have each other, and not their numbers. While it lives, so do they.
final class Level {
    let name: String
    let things: [MapThing]
    let sectors: [Sector]
    let lines: [Line]
    let bsp: Bsp

    /// Where the first player begins.
    var playerStart: MapThing? {
        things.first { $0.type == 1 }
    }

    /// Each list needs the ones before it.
    init(_ map: MapData) {
        let sectors = map.sectors.map(Sector.init)
        let sides = map.sides.map { Side($0, sector: sectors[$0.sector]) }
        let lines = map.lines.map { Line($0, vertexes: map.vertexes, sides: sides) }
        let segs = map.segs.map { Seg($0, vertexes: map.vertexes, lines: lines) }

        func part(_ child: MapNode.Child) -> Bsp {
            switch child {
            case let .subSector(number):
                return .subSector(SubSector(segs: segs[map.subSectors[number].segs]))
            case let .node(number):
                let node = map.nodes[number]
                return .node(node, right: part(node.right), left: part(node.left))
            }
        }

        name = map.name
        things = map.things
        self.sectors = sectors
        self.lines = lines
        // The last node is the first cut. A map with only one subsector has none
        bsp = part(map.nodes.isEmpty ? .subSector(0) : .node(map.nodes.count - 1))
        groupLines()
    }

    /// P_GroupLines: gives each sector its lines. One with the same sector on both sides is added only once.
    private func groupLines() {
        for line in lines {
            line.right.sector.lines.append(line)
            if let back = line.left?.sector, back !== line.right.sector {
                back.lines.append(line)
            }
        }
    }
}
