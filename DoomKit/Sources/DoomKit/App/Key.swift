// Ported from linuxdoom-1.10/doomdef.h (KEY_RIGHTARROW and the others)
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

/// A key of the keyboard. The original gives a number to each one.
public enum Key: Hashable, Sendable {
    /// A key that writes something. The letters are always lowercase.
    case character(Character)
    /// F1 is `function(1)`.
    case function(Int)
    case up, down, left, right
    case escape, enter, tab, backspace
}

/// Lets us write `"w"` where a key is expected.
extension Key: ExpressibleByExtendedGraphemeClusterLiteral {
    public init(extendedGraphemeClusterLiteral value: Character) {
        self = .character(value)
    }
}
