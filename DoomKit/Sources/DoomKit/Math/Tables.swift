// Ported from linuxdoom-1.10/tables.h and tables.c
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

import Foundation

/// The tables of the original. They are read from files because no formula gives exactly the same numbers.
///
/// An enum without cases: it only groups names, nobody can make a value of it.
enum Tables {
    /// How many parts the tables split a turn into.
    static let fineAngles = 8192

    /// Into how many parts `arcTangent` splits the slopes from 0 to 1.
    static let slopeRange: UInt32 = 2048

    /// finesine: a turn and a quarter, so the cosine can be read from it too.
    static let sine = load("finesine", count: fineAngles * 5 / 4, as: Fixed.init(bits:))

    /// finetangent: only half a turn, from -90 to 90 degrees.
    static let tangent = load("finetangent", count: fineAngles / 2, as: Fixed.init(bits:))

    /// tantoangle: the angles from 0 to 45 degrees, by their slope.
    static let arcTangent = load("tantoangle", count: Int(slopeRange) + 1) { Angle(bits: UInt32(bitPattern: $0)) }

    /// Reads a file written by scripts/generate-tables.sh, with a number on each line.
    ///
    /// Without its tables the game cannot do anything, so an error here stops the program.
    private static func load<Element>(
        _ name: String,
        count: Int,
        as convert: (Int32) -> Element
    ) -> [Element] {
        guard let url = Bundle.module.url(forResource: name, withExtension: "txt"), let text = try? String(
            contentsOf: url,
            encoding: .utf8
        ) else {
            fatalError("Missing table: \(name)")
        }

        let numbers = text.split(separator: "\n").compactMap { Int32($0) }
        precondition(numbers.count == count, "The table \(name) has \(numbers.count) numbers, not \(count)")
        return numbers.map(convert)
    }
}
