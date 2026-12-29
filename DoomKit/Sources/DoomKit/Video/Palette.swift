// Ported from linuxdoom-1.10/v_video.c (gammatable) and i_video.c (I_SetPalette), with the table as a formula
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

import Foundation

/// The 256 colors of the screen.
struct Palette: Equatable {
    static let colors = 256
    static let size = colors * 3

    /// usegamma: from 0 to this one, each brightness makes the dark colors clearer than the last one.
    static let maxBrightness = 4

    /// The red, the green and the blue of each color, one after another.
    let bytes: [UInt8]

    /// The palettes of the lump PLAYPAL: the normal one, and those that tint the screen with pain or items.
    static func all(in lump: Lump, brightness: Int = 0) -> [Palette] {
        let levels = (0 ..< colors).map { level($0, brightness: brightness) }
        let bytes = lump.data.map { levels[Int($0)] }
        return stride(from: 0, through: bytes.count - size, by: size).map { start in
            Palette(bytes: Array(bytes[start ..< start + size]))
        }
    }

    /// The original has these numbers in a table. The formula gives all of them, without a single difference.
    static func level(_ value: Int, brightness: Int) -> UInt8 {
        UInt8((255 * pow(Double(value + 1) / 256, 1 - Double(brightness) / 8)).rounded())
    }
}
