@testable import DoomKit
import Foundation
import Testing

struct WadListingTests {
    @Test func `every lump has its position, its name and its size`() throws {
        let listing = try WadListing(Wad(lumps: [
            Lump(name: "PLAYPAL", data: Data(count: 10752)),
            Lump(name: "F_START", data: Data())
        ]))
        #expect(listing.description == """
        2 lumps
            0  PLAYPAL     10752
            1  F_START         0
        """)
    }

    @Test(arguments: ["E1M1", "MAP01"])
    func `the maps come first`(name: String) throws {
        let listing = try WadListing(Wad(lumps: map(name)))
        #expect(listing.description.hasPrefix("\(name): 1 things, 2 lines, 3 sectors\n11 lumps\n"))
    }

    @Test(arguments: ["E1M10", "MAP1", "E1M1X", "TITLEPIC"])
    func `other names are not maps`(name: String) throws {
        let listing = try WadListing(Wad(lumps: [Lump(name: name, data: Data())]))
        #expect(listing.description.hasPrefix("1 lumps\n"))
    }

    @Test func `a map that is replaced is listed once`() throws {
        let listing = try WadListing(Wad(lumps: map("E1M1") + map("E1M1")))
        #expect(listing.description.hasPrefix("E1M1: 1 things, 2 lines, 3 sectors\n22 lumps\n"))
    }

    @Test func `a map without its lumps is an error`() {
        let wad = Wad(lumps: map("E1M1").dropLast())
        #expect(throws: WadError.lumpNotFound(name: "BLOCKMAP")) { try WadListing(wad) }
    }

    @Test func `a value is filled with spaces up to its width`() {
        #expect("[\(42, width: 5)]" == "[   42]")
        #expect("[\("AB", width: -5)]" == "[AB   ]")
        #expect("[\("too long", width: 3)]" == "[too long]")
    }
}

/// The lumps of a map with a thing, two lines and three sectors.
private func map(_ name: String) -> [Lump] {
    let sizes = [
        (name, 0), ("THINGS", 10), ("LINEDEFS", 28), ("SIDEDEFS", 0), ("VERTEXES", 0), ("SEGS", 0),
        ("SSECTORS", 0), ("NODES", 0), ("SECTORS", 78), ("REJECT", 0), ("BLOCKMAP", 0)
    ]
    return sizes.map { Lump(name: $0, data: Data(count: $1)) }
}
