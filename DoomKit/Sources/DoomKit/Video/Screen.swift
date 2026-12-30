// Ported from linuxdoom-1.10/v_video.h and v_video.c
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

import os

/// The picture that the game draws, by rows. Each pixel is the number of a color of the palette.
///
/// It cannot be copied: there is always one owner, and a copy by mistake does not compile.
struct Screen: ~Copyable {
    static let width = 320
    static let height = 200

    private static let logger = Logger(subsystem: "DoomKit", category: "Screen")

    private(set) var pixels = [UInt8](repeating: 0, count: width * height)

    /// `screen[x, y]`: the number of the color.
    subscript(x: Int, y: Int) -> UInt8 {
        get { pixels[y * Self.width + x] }
        set { pixels[y * Self.width + x] = newValue }
    }

    /// V_DrawPatch and V_DrawPatchFlipped: draws the picture with its origin at (x, y).
    ///
    /// A picture that does not fit is reported and not drawn. The original stops the game if it was flipped.
    mutating func draw(_ patch: Patch, x: Int = 0, y: Int = 0, flipped: Bool = false) {
        let left = x - patch.leftOffset
        let top = y - patch.topOffset
        guard left >= 0, left + patch.width <= Self.width, top >= 0, top + patch.height <= Self.height else {
            Self.logger.warning("Patch at \(left), \(top) does not fit in the screen (ignored)")
            return
        }

        for column in 0 ..< patch.width {
            drawColumn(flipped ? patch.width - 1 - column : column, of: patch, x: left + column, top: top)
        }
    }

    /// F_DrawPatchCol: draws only one column of the picture, in the column `x` of the screen.
    mutating func drawColumn(_ column: Int, of patch: Patch, x: Int, top: Int = 0) {
        var target = pixels.mutableSpan
        for post in patch.posts(ofColumn: column) {
            var position = (top + post.top) * Self.width + x
            for source in post.pixels {
                target[position] = patch.bytes[source]
                position += Self.width
            }
        }
    }

    /// Paints a part of a column with a single color.
    mutating func fill(column x: Int, rows: Range<Int>, color: UInt8) {
        var target = pixels.mutableSpan
        for y in rows {
            target[y * Self.width + x] = color
        }
    }

    /// V_CopyRect: copies a part of another screen to the same place or to a different one.
    mutating func copy(from source: borrowing Screen, columns: Range<Int>, rows: Range<Int>, toX x: Int, y: Int) {
        for (offset, row) in rows.enumerated() {
            let from = row * Self.width + columns.lowerBound
            let to = (y + offset) * Self.width + x
            pixels.replaceSubrange(to ..< to + columns.count, with: source.pixels[from ..< from + columns.count])
        }
    }
}
