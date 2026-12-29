// Ported from linuxdoom-1.10/w_wad.h (lumpinfo_t)
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

import Foundation

/// One piece of a WAD file: a picture, a sound, a part of a map...
struct Lump {
    let name: String

    /// A part of the data of the file, which is not copied. Read it with `data.bytes`, which always starts at 0.
    let data: Data
}
