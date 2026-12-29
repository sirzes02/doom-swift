// Ported from linuxdoom-1.10/w_wad.h and w_wad.c
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

import Foundation

/// The lumps of one or more files, in order.
struct Wad {
    private static let headerSize = 12
    private static let entrySize = 16
    private static let nameLength = 8

    let lumps: [Lump]

    /// The position of each name. With a repeated name the last one stays, so a file replaces the lumps of the ones
    /// before it.
    private let positions: [String: Int]

    init(lumps: [Lump]) {
        self.lumps = lumps
        positions = Dictionary(
            lumps.enumerated().map { ($0.element.name, $0.offset) },
            uniquingKeysWith: { _, last in last }
        )
    }

    /// W_CheckNumForName: where the lump is, or nil. The name can be in upper or lower case, and only 8 letters count.
    func position(of name: String) -> Int? {
        positions[name.prefix(Self.nameLength).uppercased()]
    }

    /// W_GetNumForName and W_CacheLumpName: the lump with that name, which has to be there.
    subscript(name: String) -> Lump {
        get throws(WadError) {
            guard let position = position(of: name) else {
                throw .lumpNotFound(name: name)
            }
            return lumps[position]
        }
    }

    /// Puts the lumps of another file after these ones.
    static func + (lhs: Wad, rhs: Wad) -> Wad {
        Wad(lumps: lhs.lumps + rhs.lumps)
    }
}

// MARK: - Reading

extension Wad {
    /// Reads the header and the directory: where each lump is, how long it is and its name.
    init(data: Data) throws(WadError) {
        let bytes = data.bytes
        guard bytes.byteCount >= Self.headerSize, ["IWAD", "PWAD"].contains(bytes.text(at: 0, count: 4)) else {
            throw .notAWad
        }

        let count = Int(bytes.load(fromByteOffset: 4, as: Int32.self, .littleEndian))
        let directory = Int(bytes.load(fromByteOffset: 8, as: Int32.self, .littleEndian))
        guard count >= 0, directory >= 0, directory + count * Self.entrySize <= bytes.byteCount else {
            throw .directoryOutOfBounds
        }

        var lumps: [Lump] = []
        lumps.reserveCapacity(count)
        for index in 0 ..< count {
            try lumps.append(Self.lump(at: directory + index * Self.entrySize, in: data))
        }
        self.init(lumps: lumps)
    }

    /// W_AddFile: a file that is not a .wad is a single lump, named after the file.
    init(contentsOf url: URL) throws {
        let data = try Data(contentsOf: url, options: .mappedIfSafe)
        if url.pathExtension.lowercased() == "wad" {
            try self.init(data: data)
            return
        }

        let name = url.lastPathComponent.prefix { $0 != "." }.uppercased()
        guard name.count <= Self.nameLength else {
            throw WadError.nameTooLong(name)
        }
        self.init(lumps: [Lump(name: name, data: data)])
    }

    /// W_InitMultipleFiles: each file can replace the lumps of the ones before it.
    init(contentsOf urls: [URL]) throws {
        self = try urls.map(Wad.init(contentsOf:)).reduce(Wad(lumps: []), +)
    }

    /// Reads one entry of the directory (filelump_t).
    private static func lump(at offset: Int, in data: Data) throws(WadError) -> Lump {
        let bytes = data.bytes
        let position = Int(bytes.load(fromByteOffset: offset, as: Int32.self, .littleEndian))
        let size = Int(bytes.load(fromByteOffset: offset + 4, as: Int32.self, .littleEndian))
        let name = bytes.text(at: offset + 8, count: nameLength)

        guard position >= 0, size >= 0, position + size <= bytes.byteCount else {
            throw .lumpOutOfBounds(name: name)
        }
        return Lump(name: name, data: data.dropFirst(position).prefix(size))
    }
}
