// Ported from linuxdoom-1.10/r_segs.c (R_StoreWallRange) and r_main.c (R_ScaleFromGlobalAngle)
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

/// A seg seen from the camera: it says how big each part of it is.
struct Wall {
    private let camera: Camera
    /// The direction that goes straight out of the wall.
    private let normal: Angle
    /// How far the wall is, measured straight towards it.
    private let distance: Fixed

    /// The start is seen in the direction `toStart`.
    init(_ seg: Seg, toStart: Angle, from camera: Camera) {
        self.camera = camera
        normal = seg.angle + .degrees90
        let turn = normal - toStart
        let offset = min(turn, -turn, .degrees90)
        distance = camera.distance(to: seg.start) * (.degrees90 - offset).sine
    }

    /// R_ScaleFromGlobalAngle: how many pixels one unit of the wall takes, seen at an angle from the center.
    func scale(at angle: Angle) -> Fixed {
        // Not `cosine`: it reads the end of the table, which is not exactly like its beginning
        let numerator = View.centerX * (.degrees90 + camera.angle + angle - normal).sine
        let denominator = distance * (.degrees90 + angle).sine
        let smallest = Fixed(bits: 256)
        let largest: Fixed = 64
        // So near that the division does not fit
        guard denominator.bits > numerator.bits >> 16 else {
            return largest
        }
        return min(max(numerator / denominator, smallest), largest)
    }
}

/// The row of the top or the bottom of a wall. In each column it moves the same, so there is only one division.
struct WallEdge {
    /// HEIGHTBITS: 12 bits of fraction, and not 16, so that rows far out of the screen fit.
    private static let fractionBits = 12
    private static let one: Int32 = 1 << fractionBits

    private var position: Int32
    private let step: Int32

    /// The height is from the eyes, and the scale the one of the first column.
    init(height: Fixed, scale: Fixed, scaleStep: Fixed) {
        let shift = Fixed.fractionBits - Self.fractionBits
        let height = Fixed(bits: height.bits >> shift)
        position = (View.centerY.bits >> shift) &- (height * scale).bits
        step = (-(height * scaleStep)).bits
    }

    /// The row where the edge is, or the next one if it is between two.
    var firstRow: Int {
        Int((position &+ (Self.one - 1)) >> Self.fractionBits)
    }

    var lastRow: Int {
        Int(position >> Self.fractionBits)
    }

    mutating func moveToNextColumn() {
        position &+= step
    }
}
