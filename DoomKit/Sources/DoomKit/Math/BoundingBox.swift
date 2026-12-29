// Ported from linuxdoom-1.10/m_bbox.h and m_bbox.c, with the box checks of p_map.c
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

/// A rectangle of the map with its sides along the axes.
struct BoundingBox: Hashable, BitwiseCopyable {
    var left: Fixed
    var bottom: Fixed
    var right: Fixed
    var top: Fixed

    /// M_AddToBox: grows just enough to hold the point.
    ///
    /// The original looks at the right side only when the left one did not move (`else if`), because its boxes begin
    /// inside out. Ours always hold a point, so every side is checked.
    mutating func extend(to point: Point) {
        left = min(left, point.x)
        bottom = min(bottom, point.y)
        right = max(right, point.x)
        top = max(top, point.y)
    }

    /// The same, but leaves this box as it is and gives a new one.
    func extended(to point: Point) -> BoundingBox {
        var box = self
        box.extend(to: point)
        return box
    }

    /// The check of PIT_CheckLine: two boxes that only touch do not overlap.
    func overlaps(_ other: BoundingBox) -> Bool {
        left < other.right && right > other.left && bottom < other.top && top > other.bottom
    }
}

// MARK: - Other ways to make a box

/// In an extension, so the struct keeps the memberwise initializer.
extension BoundingBox {
    /// The square that a thing takes up, as P_CheckPosition makes it.
    init(center: Point, radius: Fixed) {
        self.init(
            left: center.x - radius,
            bottom: center.y - radius,
            right: center.x + radius,
            top: center.y + radius
        )
    }

    /// The smallest box that holds all the points, or nil without points: the original has M_ClearBox for that.
    init?(enclosing points: some Sequence<Point>) {
        var iterator = points.makeIterator()
        guard let first = iterator.next() else {
            return nil
        }

        self.init(center: first, radius: 0)
        while let point = iterator.next() {
            extend(to: point)
        }
    }
}
