// Ported from linuxdoom-1.10/w_wad.c (the names of 8 bytes)
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

extension RawSpan {
    /// Reads a text of up to `count` bytes, which ends before if there is a zero.
    func text(at offset: Int, count: Int) -> String {
        var text = ""
        for index in offset ..< offset + count {
            let byte = load(fromByteOffset: index, as: UInt8.self)
            guard byte != 0 else {
                break
            }
            text.unicodeScalars.append(Unicode.Scalar(byte))
        }
        return text
    }
}
