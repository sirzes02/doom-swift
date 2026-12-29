@testable import DoomKit
import Testing

struct BoundingBoxTests {
    /// From -10 to 10 on both axes.
    private let box = BoundingBox(left: -10, bottom: -10, right: 10, top: 10)

    @Test func `extending moves only the sides that need it`() {
        var box = box
        box.extend(to: Point(x: 20, y: 5))
        #expect(box == BoundingBox(left: -10, bottom: -10, right: 20, top: 10))

        box.extend(to: Point(x: 0, y: -30))
        #expect(box == BoundingBox(left: -10, bottom: -30, right: 20, top: 10))
    }

    @Test func `a point inside changes nothing`() {
        #expect(box.extended(to: Point(x: 3, y: -4)) == box)
    }

    @Test func `a copy is another box`() {
        let bigger = box.extended(to: Point(x: 50, y: 50))
        #expect(bigger.right == 50)
        #expect(box.right == 10)
    }

    @Test func `the box of a thing is a square around it`() {
        let thing = BoundingBox(center: Point(x: 100, y: -50), radius: 16)
        #expect(thing == BoundingBox(left: 84, bottom: -66, right: 116, top: -34))
    }

    @Test func `a box encloses all the points`() throws {
        let points = [Point(x: 5, y: 1), Point(x: -2, y: 8), Point(x: 3, y: -7)]
        let box = try #require(BoundingBox(enclosing: points))
        #expect(box == BoundingBox(left: -2, bottom: -7, right: 5, top: 8))
    }

    @Test func `the box of one point has no size`() throws {
        let box = try #require(BoundingBox(enclosing: [Point(x: 7, y: 9)]))
        #expect(box == BoundingBox(left: 7, bottom: 9, right: 7, top: 9))
    }

    @Test func `there is no box without points`() {
        #expect(BoundingBox(enclosing: []) == nil)
    }

    @Test(arguments: [
        (Point(x: 0, y: 0), true),
        (Point(x: 14, y: 14), true),
        (Point(x: 15, y: 0), false),
        (Point(x: 0, y: -15), false),
        (Point(x: 14, y: 40), false)
    ])
    func `boxes overlap when they share more than a side`(center: Point, expected: Bool) {
        let other = BoundingBox(center: center, radius: 5)
        #expect(box.overlaps(other) == expected)
        #expect(other.overlaps(box) == expected)
    }
}
