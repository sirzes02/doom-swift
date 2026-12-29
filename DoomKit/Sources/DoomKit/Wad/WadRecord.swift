// Ported from linuxdoom-1.10/doomdata.h and p_setup.c (the way the lumps are read)
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

import Foundation

/// Something that a lump repeats many times, always with the same size.
protocol WadRecord {
    /// How many bytes each one takes in the lump.
    static var size: Int { get }

    init(from reader: inout RecordReader)
}

/// Reads the values of a lump one after another.
struct RecordReader {
    private let data: Data
    private(set) var offset = 0

    init(_ data: Data) {
        self.data = data
    }

    /// The next number. The type says how many bytes it takes and if it can be negative.
    mutating func integer<Value: FixedWidthInteger & ConvertibleFromBytes>(_: Value.Type = Int16.self) -> Int {
        defer { offset += MemoryLayout<Value>.size }
        return Int(data.bytes.load(fromByteOffset: offset, as: Value.self, .littleEndian))
    }

    /// The name of a picture, which takes 8 bytes.
    mutating func name() -> String {
        defer { offset += 8 }
        return data.bytes.text(at: offset, count: 8)
    }

    mutating func fixed() -> Fixed {
        Fixed(integer())
    }

    mutating func point() -> Point {
        Point(x: fixed(), y: fixed())
    }

    /// The WAD has the sides in another order than `BoundingBox`.
    mutating func box() -> BoundingBox {
        let (top, bottom, left, right) = (fixed(), fixed(), fixed(), fixed())
        return BoundingBox(left: left, bottom: bottom, right: right, top: top)
    }
}

extension Lump {
    /// All the records of the lump. What is left at the end, if it is not a whole record, is ignored.
    func records<Record: WadRecord>(of _: Record.Type = Record.self) -> [Record] {
        var reader = RecordReader(data)
        return (0 ..< data.count / Record.size).map { _ in Record(from: &reader) }
    }
}
