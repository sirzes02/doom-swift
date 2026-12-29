// Ported from linuxdoom-1.10/doomdata.h and p_setup.c (P_SetupLevel, the reading of the lumps)
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

/// A map as the WAD stores it: its parts name each other by their position.
struct MapData {
    let name: String
    let things: [MapThing]
    let lines: [MapLine]
    let sides: [MapSide]
    let vertexes: [Point]
    let segs: [MapSeg]
    let subSectors: [MapSubSector]
    let nodes: [MapNode]
    let sectors: [MapSector]
    /// Which sectors cannot see each other.
    let reject: Lump
    /// The lines that go through each square of the map.
    let blockMap: Lump

    /// Reads the lumps that follow the one with the name of the map, such as E1M1.
    init(name: String, from wad: Wad) throws(WadError) {
        guard let label = wad.position(of: name) else {
            throw .lumpNotFound(name: name)
        }
        let lumps = wad.lumps.dropFirst(label + 1).prefix(Part.allCases.count)

        func lump(_ part: Part) throws(WadError) -> Lump {
            guard let lump = lumps.first(where: { $0.name == part.rawValue }) else {
                throw .lumpNotFound(name: part.rawValue)
            }
            return lump
        }

        self.name = wad.lumps[label].name
        things = try lump(.things).records()
        lines = try lump(.lines).records()
        sides = try lump(.sides).records()
        vertexes = try lump(.vertexes).records()
        segs = try lump(.segs).records()
        subSectors = try lump(.subSectors).records()
        nodes = try lump(.nodes).records()
        sectors = try lump(.sectors).records()
        reject = try lump(.reject)
        blockMap = try lump(.blockMap)
    }

    /// The lumps of a map. All the maps use the same names, so they are only looked for right after its label.
    private enum Part: String, CaseIterable {
        case things = "THINGS"
        case lines = "LINEDEFS"
        case sides = "SIDEDEFS"
        case vertexes = "VERTEXES"
        case segs = "SEGS"
        case subSectors = "SSECTORS"
        case nodes = "NODES"
        case sectors = "SECTORS"
        case reject = "REJECT"
        case blockMap = "BLOCKMAP"
    }
}
