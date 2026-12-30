// Ported from linuxdoom-1.10/r_defs.h (sector_t, side_t, line_t, seg_t, subsector_t)
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

/// An area with one floor and one ceiling. It is a class: when a door opens, all its walls have to see it.
final class Sector {
    var floorHeight: Fixed
    var ceilingHeight: Fixed
    var floorFlat: String
    let ceilingFlat: String
    var light: Int
    var special: Int
    let tag: Int
    /// The lines around it. They need the sectors to exist first, so the level adds them at the end.
    var lines: [Line] = []

    init(_ data: MapSector) {
        floorHeight = data.floorHeight
        ceilingHeight = data.ceilingHeight
        floorFlat = data.floorFlat
        ceilingFlat = data.ceilingFlat
        light = data.light
        special = data.special
        tag = data.tag
    }
}

/// What a line shows to the sector in front of it. A texture is nil where nothing is drawn.
final class Side {
    var textureOffset: Fixed
    let rowOffset: Fixed
    var topTexture: String?
    var bottomTexture: String?
    var middleTexture: String?
    /// The sector has its lines, and they have their sides. If this one kept the sector too, nobody would free them.
    unowned let sector: Sector

    init(_ data: MapSide, sector: Sector) {
        textureOffset = data.textureOffset
        rowOffset = data.rowOffset
        topTexture = Self.texture(data.topTexture)
        bottomTexture = Self.texture(data.bottomTexture)
        middleTexture = Self.texture(data.middleTexture)
        self.sector = sector
    }

    /// R_TextureNumForName: a name that starts with a dash means that there is no texture.
    private static func texture(_ name: String) -> String? {
        name.hasPrefix("-") ? nil : name
    }
}

/// A line of the map. Without a left side, nobody can be behind it.
final class Line {
    let start: Point
    let end: Point
    var flags: MapLine.Flags
    var special: Int
    let tag: Int
    let right: Side
    let left: Side?

    init(_ data: MapLine, vertexes: [Point], sides: [Side]) {
        start = vertexes[data.start]
        end = vertexes[data.end]
        flags = data.flags
        special = data.special
        tag = data.tag
        right = sides[data.right]
        left = data.left.map { sides[$0] }
    }
}

/// The part of one side of a line that is in one subsector. The renderer draws segs, not lines.
struct Seg {
    let start: Point
    let end: Point
    let angle: Angle
    let offset: Fixed
    let line: Line
    let side: Side
    /// What is seen through the line, or nil if it is a wall.
    let backSector: Sector?

    var frontSector: Sector {
        side.sector
    }

    init(_ data: MapSeg, vertexes: [Point], lines: [Line]) {
        start = vertexes[data.start]
        end = vertexes[data.end]
        angle = data.angle
        offset = data.offset
        line = lines[data.line]

        // The original does not check that the left side is there
        let isRight = data.side == 0
        side = isRight ? line.right : line.left ?? line.right
        let other = isRight ? line.left : line.right
        backSector = line.flags.contains(.twoSided) ? other?.sector : nil
    }
}

/// A convex piece of a sector, with the walls that it has.
struct SubSector {
    let segs: ArraySlice<Seg>
    let sector: Sector

    init(segs: ArraySlice<Seg>) {
        self.segs = segs
        sector = segs[segs.startIndex].frontSector
    }
}
