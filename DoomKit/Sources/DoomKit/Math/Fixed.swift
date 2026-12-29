// Ported from linuxdoom-1.10/m_fixed.h and m_fixed.c
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

/// A 16.16 fixed-point number: the high 16 bits are the integer part, the low 16 the fraction.
struct Fixed: Hashable, BitwiseCopyable {
    static let fractionBits = 16

    static let min = Fixed(bits: .min)
    static let max = Fixed(bits: .max)

    let bits: Int32

    /// Takes the bits as they are: `Fixed(bits: 1)` is 1/65536.
    init(bits: Int32) {
        self.bits = bits
    }

    /// Converts an integer: `Fixed(3)` is 3.0. What does not fit in 16 bits is lost, as in the original.
    init(_ integer: Int) {
        bits = Int32(truncatingIfNeeded: integer) << Self.fractionBits
    }

    /// The absolute value. That of `min` does not fit and is `min` again, as with `abs` in C.
    var magnitude: Fixed {
        Fixed(bits: Int32(truncatingIfNeeded: bits.magnitude))
    }
}

// MARK: - Arithmetic

/// Additions and subtractions wrap around, as the original expects.
extension Fixed: AdditiveArithmetic {
    static func + (lhs: Fixed, rhs: Fixed) -> Fixed {
        Fixed(bits: lhs.bits &+ rhs.bits)
    }

    static func - (lhs: Fixed, rhs: Fixed) -> Fixed {
        Fixed(bits: lhs.bits &- rhs.bits)
    }

    static prefix func - (value: Fixed) -> Fixed {
        zero - value
    }
}

extension Fixed {
    /// FixedMul: multiplies in 64 bits, so the product does not overflow before the shift.
    static func * (lhs: Fixed, rhs: Fixed) -> Fixed {
        let product = Int64(lhs.bits) * Int64(rhs.bits)
        return Fixed(bits: Int32(truncatingIfNeeded: product >> fractionBits))
    }

    /// FixedDiv: a quotient that is too big, division by zero included, gives `max` or `min`.
    static func / (lhs: Fixed, rhs: Fixed) -> Fixed {
        guard lhs.magnitude.bits >> 14 < rhs.magnitude.bits else {
            return (lhs.bits ^ rhs.bits) < 0 ? min : max
        }
        // The original divides with doubles; with integers the result is the same.
        // Only `min` can still give a quotient that does not fit: Int32 stops the program, as I_Error did.
        let quotient = (Int64(lhs.bits) << fractionBits) / Int64(rhs.bits)
        return Fixed(bits: Int32(quotient))
    }
}

// MARK: - Comparison and conversions

extension Fixed: Comparable {
    static func < (lhs: Fixed, rhs: Fixed) -> Bool {
        lhs.bits < rhs.bits
    }
}

extension Fixed: ExpressibleByIntegerLiteral {
    init(integerLiteral value: Int) {
        self.init(value)
    }
}

/// Only to read the values in the debugger and the tests: the game never uses `Double`.
extension Fixed: CustomStringConvertible {
    var description: String {
        "\(Double(bits) / 65536)"
    }
}

extension Int {
    /// The integer part, rounded down: -0.5 gives -1.
    init(_ value: Fixed) {
        self = Int(value.bits >> Fixed.fractionBits)
    }
}
