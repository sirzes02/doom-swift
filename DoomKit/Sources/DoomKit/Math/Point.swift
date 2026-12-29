// Ported from linuxdoom-1.10/r_defs.h (vertex_t)
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

/// A place of the map. As in the map, y grows upwards.
struct Point: Hashable, BitwiseCopyable {
    var x: Fixed
    var y: Fixed
}
