// Ported from linuxdoom-1.10/w_wad.c (the calls to I_Error)
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

/// The data of the game cannot be used.
enum WadError: Error, Equatable {
    /// It does not start with IWAD or PWAD.
    case notAWad
    /// The list of lumps is not inside the file.
    case directoryOutOfBounds
    case lumpOutOfBounds(name: String)
    case lumpNotFound(name: String)
    /// A file that is a single lump, with a name of more than 8 letters.
    case nameTooLong(String)
}
