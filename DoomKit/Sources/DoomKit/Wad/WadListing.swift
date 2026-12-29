package import Foundation

/// What is inside one or more WAD files, as a text: first the maps and then all the lumps.
///
/// The original has nothing like this. It is `package`, so `wadlist` can use it but the app cannot.
package struct WadListing {
    private let lumps: [Lump]
    private let maps: [MapData]

    /// Reads the files as the game does with `-file`: each one can replace the lumps of the ones before it.
    package init(contentsOf urls: [URL]) throws {
        let wads = try urls.map(Wad.init(contentsOf:))
        try self.init(wads.reduce(Wad(lumps: []), +))
    }

    init(_ wad: Wad) throws(WadError) {
        lumps = wad.lumps
        // A map that another file replaces is there twice, but only the last one counts
        let names = lumps.enumerated()
            .filter { wad.position(of: $1.name) == $0 }
            .map(\.element.name)
            .filter { $0.wholeMatch(of: /E\dM\d|MAP\d\d/) != nil }
        maps = try names.map { name throws(WadError) in
            try MapData(name: name, from: wad)
        }
    }
}

extension WadListing: CustomStringConvertible {
    package var description: String {
        let mapLines = maps.map { map in
            "\(map.name): \(map.things.count) things, \(map.lines.count) lines, \(map.sectors.count) sectors"
        }
        let lumpLines = lumps.enumerated().map { position, lump in
            "\(position, width: 5)  \(lump.name, width: -8)  \(lump.data.count, width: 7)"
        }
        return (mapLines + ["\(lumps.count) lumps"] + lumpLines).joined(separator: "\n")
    }
}

extension DefaultStringInterpolation {
    /// Fills with spaces up to the width, as `%5d` and `%-8s` of printf: a negative one puts them at the end.
    mutating func appendInterpolation(_ value: some CustomStringConvertible, width: Int) {
        let text = value.description
        let spaces = String(repeating: " ", count: max(0, abs(width) - text.count))
        appendLiteral(width < 0 ? text + spaces : spaces + text)
    }
}
