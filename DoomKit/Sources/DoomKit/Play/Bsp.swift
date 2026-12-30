// Ported from linuxdoom-1.10/r_main.c (R_PointOnSide, R_PointInSubsector)
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

/// A piece of the map: cut in two, or so simple that nothing in it can hide the rest.
indirect enum Bsp {
    case node(MapNode, right: Bsp, left: Bsp)
    case subSector(SubSector)

    /// R_PointInSubsector: goes down through the cuts until the piece that has the point.
    func subSector(at point: Point) -> SubSector {
        switch self {
        case let .subSector(subSector): subSector
        case let .node(node, right, left): (node.isOnLeft(point) ? left : right).subSector(at: point)
        }
    }

    /// R_RenderBSPNode: goes through the pieces from near to far, until `body` says that it does not want more.
    @discardableResult
    func visit(from point: Point, _ body: (SubSector) -> Bool) -> Bool {
        switch self {
        case let .subSector(subSector):
            return body(subSector)
        case let .node(node, right, left):
            let (near, far) = node.isOnLeft(point) ? (left, right) : (right, left)
            return near.visit(from: point, body) && far.visit(from: point, body)
        }
    }
}

extension MapNode {
    /// R_PointOnSide: which side of the cut the point is on. On the cut itself it can be either.
    func isOnLeft(_ point: Point) -> Bool {
        if delta.x == 0 {
            return point.x <= origin.x ? delta.y > 0 : delta.y < 0
        }
        if delta.y == 0 {
            return point.y <= origin.y ? delta.x < 0 : delta.x > 0
        }

        let toPoint = Point(x: point.x - origin.x, y: point.y - origin.y)
        // With only one sign or three of them negative, the signs are enough
        if (delta.x.bits ^ delta.y.bits ^ toPoint.x.bits ^ toPoint.y.bits) < 0 {
            return (delta.y.bits ^ toPoint.x.bits) < 0
        }

        // The direction loses its fraction, as in the original
        let left = Fixed(bits: Int32(Int(delta.y))) * toPoint.x
        let right = toPoint.y * Fixed(bits: Int32(Int(delta.x)))
        return right >= left
    }
}
