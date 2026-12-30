// Ported from linuxdoom-1.10/r_bsp.c (R_RenderBSPNode, R_AddLine, solidsegs) and r_segs.c (R_RenderSegLoop)
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

/// Draws what the camera sees. For now only the walls that hide all that is behind them, with plain colors.
struct Renderer {
    private static let ceilingColor: UInt8 = 5
    private static let floorColor: UInt8 = 76
    private static let allColumns = RangeSet(0 ..< View.width)

    private let view = View()

    /// It goes from near to far, and remembers the columns that already have a wall: nothing else is seen in them.
    func draw(_ level: Level, from camera: Camera, on screen: inout Screen) {
        var solid = RangeSet<Int>()
        level.bsp.visit(from: camera.position) { subSector in
            for seg in subSector.segs where seg.isSolid {
                draw(seg, from: camera, solid: &solid, on: &screen)
            }
            return solid != Self.allColumns
        }
    }

    /// R_AddLine and R_ClipSolidWallSegment: draws the parts of the wall that no other one hides.
    private func draw(_ seg: Seg, from camera: Camera, solid: inout RangeSet<Int>, on screen: inout Screen) {
        let toStart = Angle(from: camera.position, to: seg.start)
        let toEnd = Angle(from: camera.position, to: seg.end)
        guard let columns = view.columns(from: toStart - camera.angle, to: toEnd - camera.angle) else {
            return
        }

        let wall = Wall(seg, toStart: toStart, from: camera)
        for part in RangeSet(columns).subtracting(solid).ranges {
            let scale = wall.scale(at: view.angle(ofColumn: part.lowerBound))
            let lastScale = wall.scale(at: view.angle(ofColumn: part.upperBound - 1))
            let steps = Int32(max(part.count - 1, 1))
            let scaleStep = Fixed(bits: (lastScale - scale).bits / steps)

            let sector = seg.frontSector
            var top = WallEdge(height: sector.ceilingHeight - camera.height, scale: scale, scaleStep: scaleStep)
            var bottom = WallEdge(height: sector.floorHeight - camera.height, scale: scale, scaleStep: scaleStep)
            for x in part {
                let first = min(max(top.firstRow, 0), View.height)
                let end = min(max(bottom.lastRow + 1, first), View.height)
                screen.fill(column: x, rows: 0 ..< first, color: Self.ceilingColor)
                screen.fill(column: x, rows: first ..< end, color: seg.color)
                screen.fill(column: x, rows: end ..< View.height, color: Self.floorColor)
                top.moveToNextColumn()
                bottom.moveToNextColumn()
            }
        }
        solid.insert(contentsOf: columns)
    }
}

private extension Seg {
    /// Nothing is seen through it: it has nothing behind, or it is a closed door.
    var isSolid: Bool {
        guard let backSector else {
            return true
        }
        return backSector.ceilingHeight <= frontSector.floorHeight
            || backSector.floorHeight >= frontSector.ceilingHeight
    }

    /// A gray for the light of the sector. As in the original, the walls along an axis change a bit: it shows corners.
    var color: UInt8 {
        let isHorizontal = start.y == end.y
        let isVertical = start.x == end.x
        let light = frontSector.light / 16 + (isHorizontal ? -1 : isVertical ? 1 : 0)
        return UInt8(110 - 2 * min(max(light, 0), 15))
    }
}
