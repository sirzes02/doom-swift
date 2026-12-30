// Ported from linuxdoom-1.10/r_main.c (R_InitTextureMapping) and r_bsp.c (R_AddLine)
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

/// Turns directions into columns of the screen. It sees 90 degrees, half of them to each side of the center.
struct View {
    static let width = Screen.width
    static let height = Screen.height
    static let centerX = Fixed(width / 2)
    static let centerY = Fixed(height / 2)

    /// viewangletox: the column of each direction, from -90 to 90 degrees.
    private let columns: [Int]
    /// xtoviewangle: the direction of each column, and at the end that of the right edge.
    private let angles: [Angle]

    /// clipangle: the direction of the left edge.
    private var edge: Angle {
        angles[0]
    }

    init() {
        let focalLength = Self.centerX / Angle.degrees45.tangent
        let almostOne = Fixed(bits: 0xFFFF)
        let columns = Tables.tangent.map { tangent in
            switch tangent {
            case let tangent where tangent > 2: -1
            case let tangent where tangent < -2: Self.width + 1
            default: min(max(Int(Self.centerX - tangent * focalLength + almostOne), -1), Self.width + 1)
            }
        }

        // The columns go down as the angle grows: the first one that is not after x is the one of x
        angles = (0 ... Self.width).map { x in
            let index = columns.prefix { $0 > x }.count
            return Angle(fineIndex: index) - .degrees90
        }
        self.columns = columns.map { min(max($0, 0), Self.width) }
    }

    /// The direction of a column, from the center. To the left it is positive.
    func angle(ofColumn x: Int) -> Angle {
        angles[x]
    }

    /// The columns between two directions, from the center. It is nil from behind, out of the view or in no column.
    func columns(from left: Angle, to right: Angle) -> Range<Int>? {
        var (left, right) = (left, right)
        let span = left - right
        guard span < .degrees180 else {
            return nil
        }

        if left + edge > edge + edge {
            guard left - edge < span else {
                return nil
            }
            left = edge
        }
        if edge - right > edge + edge {
            guard -edge - right < span else {
                return nil
            }
            right = -edge
        }

        let range = column(at: left) ..< column(at: right)
        return range.isEmpty ? nil : range
    }

    private func column(at angle: Angle) -> Int {
        columns[(angle + .degrees90).fineIndex]
    }
}
