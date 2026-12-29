@testable import DoomKit
import Foundation
import Testing

struct PatchTests {
    @Test func `the size and the origin come first`() {
        let patch = Patch(lump(leftOffset: 3, topOffset: -4, height: 5, columns: [[], []]))
        #expect(patch.width == 2)
        #expect(patch.height == 5)
        #expect(patch.leftOffset == 3)
        #expect(patch.topOffset == -4)
    }

    @Test func `a column has any number of posts`() {
        let patch = Patch(lump(height: 9, columns: [[], [(1, [7, 8])], [(0, [1]), (4, [2, 3, 4])]]))
        #expect(pixels(of: patch, column: 0) == [:])
        #expect(pixels(of: patch, column: 1) == [1: [7, 8]])
        #expect(pixels(of: patch, column: 2) == [0: [1], 4: [2, 3, 4]])
    }

    @Test func `the posts can be read again`() {
        let posts = Patch(lump(height: 2, columns: [[(0, [1, 2])]])).posts(ofColumn: 0)
        #expect(Array(posts) == Array(posts))
        #expect(Array(posts).count == 1)
    }

    private func pixels(of patch: Patch, column: Int) -> [Int: [UInt8]] {
        Dictionary(uniqueKeysWithValues: patch.posts(ofColumn: column).map { ($0.top, Array(patch.bytes[$0.pixels])) })
    }
}

/// Makes the lump of a patch. The bytes that are not drawn are 99.
func lump(
    leftOffset: Int = 0,
    topOffset: Int = 0,
    height: Int,
    columns: [[(top: UInt8, pixels: [UInt8])]]
) -> Lump {
    var starts = Data()
    var content = Data()
    for column in columns {
        starts += bytes(8 + columns.count * 4 + content.count, count: 4)
        for post in column {
            content += [post.top, UInt8(post.pixels.count), 99] + post.pixels + [99]
        }
        content.append(0xFF)
    }
    let header = [columns.count, height, leftOffset, topOffset].map { bytes($0, count: 2) }.reduce(Data(), +)
    return Lump(name: "PATCH", data: header + starts + content)
}

private func bytes(_ value: Int, count: Int) -> Data {
    Data((0 ..< count).map { UInt8(truncatingIfNeeded: value >> ($0 * 8)) })
}
