// Ported from linuxdoom-1.10/doomdata.h, with the conversions of p_setup.c
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

/// mapvertex_t
extension Point: WadRecord {
    static let size = 4

    init(from reader: inout RecordReader) {
        self = reader.point()
    }
}

/// mapthing_t: a monster, an item, a lamp, the place where a player starts...
struct MapThing: WadRecord {
    static let size = 10

    let position: Point
    /// In degrees, not as an `Angle`.
    let degrees: Int
    let type: Int
    let flags: Flags

    init(from reader: inout RecordReader) {
        position = reader.point()
        degrees = reader.integer()
        type = reader.integer()
        flags = Flags(rawValue: reader.integer())
    }

    struct Flags: OptionSet {
        static let easy = Flags(rawValue: 1 << 0)
        static let normal = Flags(rawValue: 1 << 1)
        static let hard = Flags(rawValue: 1 << 2)
        /// A sound is not enough to wake it: it has to see the player.
        static let ambush = Flags(rawValue: 1 << 3)
        static let onlyMultiplayer = Flags(rawValue: 1 << 4)

        let rawValue: Int
    }
}

/// maplinedef_t: a line between two vertexes.
struct MapLine: WadRecord {
    static let size = 14

    let start: Int
    let end: Int
    let flags: Flags
    let special: Int
    let tag: Int
    let right: Int
    /// The original has -1 in the lines with only one side.
    let left: Int?

    init(from reader: inout RecordReader) {
        start = reader.integer()
        end = reader.integer()
        flags = Flags(rawValue: reader.integer())
        special = reader.integer()
        tag = reader.integer()
        right = reader.integer()
        let left = reader.integer()
        self.left = left == -1 ? nil : left
    }

    struct Flags: OptionSet {
        static let blocking = Flags(rawValue: 1 << 0)
        static let blocksMonsters = Flags(rawValue: 1 << 1)
        static let twoSided = Flags(rawValue: 1 << 2)
        /// The texture begins at the top of the hole, and not at the edge that moves.
        static let topUnpegged = Flags(rawValue: 1 << 3)
        static let bottomUnpegged = Flags(rawValue: 1 << 4)
        /// The automap shows it as a normal wall.
        static let secret = Flags(rawValue: 1 << 5)
        /// A sound does not go through two of these.
        static let blocksSound = Flags(rawValue: 1 << 6)
        static let neverOnMap = Flags(rawValue: 1 << 7)
        /// The player has already seen it, so the automap draws it.
        static let mapped = Flags(rawValue: 1 << 8)

        let rawValue: Int
    }
}

/// mapsidedef_t: what one side of a line looks like. A texture named "-" is no texture.
struct MapSide: WadRecord {
    static let size = 30

    let textureOffset: Fixed
    let rowOffset: Fixed
    let topTexture: String
    let bottomTexture: String
    let middleTexture: String
    let sector: Int

    init(from reader: inout RecordReader) {
        textureOffset = reader.fixed()
        rowOffset = reader.fixed()
        topTexture = reader.name()
        bottomTexture = reader.name()
        middleTexture = reader.name()
        sector = reader.integer()
    }
}

/// mapsector_t: an area with the same floor, ceiling and light.
struct MapSector: WadRecord {
    static let size = 26

    let floorHeight: Fixed
    let ceilingHeight: Fixed
    let floorFlat: String
    let ceilingFlat: String
    let light: Int
    let special: Int
    let tag: Int

    init(from reader: inout RecordReader) {
        floorHeight = reader.fixed()
        ceilingHeight = reader.fixed()
        floorFlat = reader.name()
        ceilingFlat = reader.name()
        light = reader.integer()
        special = reader.integer()
        tag = reader.integer()
    }
}

/// mapseg_t: the part of a line that is in one subsector.
struct MapSeg: WadRecord {
    static let size = 12

    let start: Int
    let end: Int
    let angle: Angle
    let line: Int
    /// 0 is the right side of the line and 1 the left one.
    let side: Int
    let offset: Fixed

    init(from reader: inout RecordReader) {
        start = reader.integer()
        end = reader.integer()
        angle = Angle(bits: UInt32(reader.integer(UInt16.self)) << 16)
        line = reader.integer()
        side = reader.integer()
        offset = reader.fixed()
    }
}

/// mapsubsector_t: a convex piece of a sector, as the segs around it.
struct MapSubSector: WadRecord {
    static let size = 4

    let segs: Range<Int>

    init(from reader: inout RecordReader) {
        let count = reader.integer(UInt16.self)
        let first = reader.integer(UInt16.self)
        segs = first ..< first + count
    }
}

/// mapnode_t: a line that cuts a piece of the map in two.
struct MapNode: WadRecord {
    static let size = 28

    let origin: Point
    let delta: Point
    let rightBox: BoundingBox
    let leftBox: BoundingBox
    let right: Child
    let left: Child

    init(from reader: inout RecordReader) {
        origin = reader.point()
        delta = reader.point()
        rightBox = reader.box()
        leftBox = reader.box()
        right = Child(bits: reader.integer(UInt16.self))
        left = Child(bits: reader.integer(UInt16.self))
    }

    /// What is on each side: another cut, or a piece that needs no more cuts.
    enum Child: Hashable {
        case node(Int)
        case subSector(Int)

        /// NF_SUBSECTOR: the highest of the 16 bits says which of the two it is.
        init(bits: Int) {
            self = bits & 0x8000 == 0 ? .node(bits) : .subSector(bits & 0x7FFF)
        }
    }
}
