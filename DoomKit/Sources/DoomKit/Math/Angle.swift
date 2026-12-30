// Ported from linuxdoom-1.10/tables.h (angle_t, SlopeDiv) and r_main.c (R_PointToAngle)
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

/// An angle in 32 bits: all the values of `UInt32` make one turn, so going past 360 degrees starts again at 0.
///
/// 0 is east, and it grows counterclockwise: 90 degrees is north.
struct Angle: Hashable, BitwiseCopyable {
    static let degrees45 = Angle(bits: 0x2000_0000)
    static let degrees90 = Angle(bits: 0x4000_0000)
    static let degrees180 = Angle(bits: 0x8000_0000)
    static let degrees270 = Angle(bits: 0xC000_0000)

    let bits: UInt32
}

// MARK: - Other ways to make an angle

extension Angle {
    /// The one that has this position in the tables.
    init(fineIndex: Int) {
        bits = UInt32(fineIndex) << 19
    }

    /// As P_SpawnMapThing: the things of a map only look in 8 directions.
    init(degrees: Int) {
        bits = UInt32(truncatingIfNeeded: degrees / 45) &* Self.degrees45.bits
    }
}

// MARK: - Arithmetic

/// Additions and subtractions wrap around, and here it is not an accident: 350 + 20 degrees are 10.
extension Angle: AdditiveArithmetic {
    static let zero = Angle(bits: 0)

    static func + (lhs: Angle, rhs: Angle) -> Angle {
        Angle(bits: lhs.bits &+ rhs.bits)
    }

    static func - (lhs: Angle, rhs: Angle) -> Angle {
        Angle(bits: lhs.bits &- rhs.bits)
    }

    static prefix func - (value: Angle) -> Angle {
        zero - value
    }
}

/// Without a sign: -10 degrees are 350, so they are greater than 90.
extension Angle: Comparable {
    static func < (lhs: Angle, rhs: Angle) -> Bool {
        lhs.bits < rhs.bits
    }
}

// MARK: - Trigonometry

extension Angle {
    /// The position in the tables: the high 13 bits.
    var fineIndex: Int {
        Int(bits >> 19)
    }

    var sine: Fixed {
        Tables.sine[fineIndex]
    }

    /// The sine a quarter of a turn later.
    var cosine: Fixed {
        Tables.sine[fineIndex + Tables.fineAngles / 4]
    }

    /// Only for angles from -90 to 90 degrees: the table has nothing else.
    ///
    /// But a wall seen from its very edge asks for more. The original reads what comes next in memory, the sines, and
    /// so does this.
    var tangent: Fixed {
        let index = (self + .degrees90).fineIndex
        return index < Tables.tangent.count ? Tables.tangent[index] : Tables.sine[index - Tables.tangent.count]
    }
}

// MARK: - From a point to another

extension Angle {
    /// R_PointToAngle2: the direction in which `target` is seen from `origin`.
    init(from origin: Point, to target: Point) {
        guard origin != target else {
            self = .zero
            return
        }

        let x = target.x - origin.x
        let y = target.y - origin.y
        let width = x.magnitude
        let height = y.magnitude

        // The table has only the first 45 degrees; the other seven parts of the turn are its reflections
        let isFlat = width > height
        let slope = isFlat ? Angle(rise: height, run: width) : Angle(rise: width, run: height)
        let step = Angle(bits: 1)

        self = switch (isFlat, x >= 0, y >= 0) {
        case (true, true, true): slope
        case (false, true, true): .degrees90 - step - slope
        case (false, false, true): .degrees90 + slope
        case (true, false, true): .degrees180 - step - slope
        case (true, false, false): .degrees180 + slope
        case (false, false, false): .degrees270 - step - slope
        case (false, true, false): .degrees270 + slope
        case (true, true, false): -slope
        }
    }

    /// SlopeDiv: the angle, up to 45 degrees, that climbs `rise` in `run`.
    private init(rise: Fixed, run: Fixed) {
        let numerator = UInt32(bitPattern: rise.bits)
        let denominator = UInt32(bitPattern: run.bits)
        let index = denominator < 512 ? Tables.slopeRange : min(
            (numerator << 3) / (denominator >> 8),
            Tables.slopeRange
        )
        self = Tables.arcTangent[Int(index)]
    }
}
