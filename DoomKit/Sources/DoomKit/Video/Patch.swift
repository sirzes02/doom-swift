// Ported from linuxdoom-1.10/r_defs.h (patch_t, post_t)
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

/// A picture stored by columns. What no post covers is transparent.
struct Patch {
    let width: Int
    let height: Int
    /// How far the origin is from the left side. In a monster, for example, it is between its feet.
    let leftOffset: Int
    let topOffset: Int
    /// The whole lump. The posts say where their pixels are in it.
    let bytes: [UInt8]

    private let columnStarts: [Int]

    init(_ lump: Lump) {
        var reader = RecordReader(lump.data)
        width = reader.integer()
        height = reader.integer()
        leftOffset = reader.integer()
        topOffset = reader.integer()
        columnStarts = (0 ..< width).map { _ in reader.integer(Int32.self) }
        bytes = Array(lump.data)
    }

    /// The posts of a column, from top to bottom.
    func posts(ofColumn column: Int) -> Posts {
        Posts(bytes: bytes, position: columnStarts[column])
    }
}

/// A run of pixels going down, `top` rows below the top of its picture.
struct Post: Equatable {
    let top: Int
    /// Where its pixels are in the bytes of the patch.
    let pixels: Range<Int>
}

/// Goes through the posts of a column. It reads each one when it is asked for, so it needs no memory for them.
struct Posts: Sequence, IteratorProtocol {
    private static let endOfColumn = 0xFF

    fileprivate let bytes: [UInt8]
    fileprivate var position: Int

    /// Each post is its top, its length, a byte that is not drawn, the pixels and another byte that is not drawn.
    mutating func next() -> Post? {
        let top = Int(bytes[position])
        guard top != Self.endOfColumn else {
            return nil
        }

        let start = position + 3
        let end = start + Int(bytes[position + 1])
        position = end + 1
        return Post(top: top, pixels: start ..< end)
    }
}
