// Ported from linuxdoom-1.10/r_main.c (viewx, viewy, viewz, viewangle, R_PointToDist)
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

/// Where the eyes of the player are, and where they look.
struct Camera {
    let position: Point
    /// How high the eyes are, in the same scale as the floors.
    let height: Fixed
    let angle: Angle

    /// R_PointToDist: how far a point is, with two divisions and two tables instead of a square root.
    func distance(to point: Point) -> Fixed {
        let x = (point.x - position.x).magnitude
        let y = (point.y - position.y).magnitude
        let (short, long) = (min(x, y), max(x, y))
        // The original divides by zero here, and reads outside its table
        guard long > 0 else {
            return 0
        }

        let slope = Int(short / long * Fixed(Int(Tables.slopeRange)))
        return long / Tables.arcTangent[slope].cosine
    }
}
