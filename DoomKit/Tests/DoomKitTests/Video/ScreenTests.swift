@testable import DoomKit
import Testing

struct ScreenTests {
    /// Two columns: the first one with a hole in the middle.
    private let patch = Patch(lump(height: 3, columns: [[(0, [1]), (2, [2])], [(0, [3, 4, 5])]]))

    @Test func `a part of a column can be painted`() {
        var screen = Screen()
        screen.fill(column: 3, rows: 1 ..< 3, color: 7)
        screen.fill(column: 4, rows: 5 ..< 5, color: 7)
        #expect((0 ..< 4).map { screen[3, $0] } == [0, 7, 7, 0])
        #expect(screen.pixels.count { $0 == 7 } == 2)
    }

    @Test func `a pixel is at its column and its row`() {
        var screen = Screen()
        screen[319, 199] = 7
        #expect(screen.pixels.count == 64000)
        #expect(screen.pixels.last == 7)
    }

    @Test func `a patch does not draw its holes`() {
        var screen = Screen()
        screen[10, 21] = 9
        screen.draw(patch, x: 10, y: 20)
        #expect(area(of: screen, x: 10, y: 20) == [[1, 3], [9, 4], [2, 5]])
    }

    @Test func `a flipped patch goes from right to left`() {
        var screen = Screen()
        screen.draw(patch, x: 10, y: 20, flipped: true)
        #expect(area(of: screen, x: 10, y: 20) == [[3, 1], [4, 0], [5, 2]])
    }

    @Test func `the origin of the patch goes to the place`() {
        var screen = Screen()
        screen.draw(Patch(lump(leftOffset: 1, topOffset: 2, height: 1, columns: [[(0, [6])]])), x: 5, y: 5)
        #expect(screen[4, 3] == 6)
    }

    @Test(arguments: [(-1, 0), (0, -1), (319, 0), (0, 198)])
    func `a patch that does not fit is not drawn`(x: Int, y: Int) {
        var screen = Screen()
        screen.draw(patch, x: x, y: y)
        #expect(screen.pixels.allSatisfy { $0 == 0 })
    }

    @Test func `a patch can touch the last corner`() {
        var screen = Screen()
        screen.draw(patch, x: 318, y: 197)
        #expect(screen[319, 199] == 5)
    }

    @Test func `a part of a screen is copied to another`() {
        var source = Screen()
        source.draw(patch)
        var screen = Screen()
        screen.copy(from: source, columns: 1 ..< 2, rows: 0 ..< 3, toX: 100, y: 50)
        #expect(area(of: screen, x: 100, y: 50) == [[3, 0], [4, 0], [5, 0]])
    }

    /// Two columns and three rows of the screen.
    private func area(of screen: borrowing Screen, x: Int, y: Int) -> [[UInt8]] {
        var rows: [[UInt8]] = []
        for row in y ..< y + 3 {
            rows.append([screen[x, row], screen[x + 1, row]])
        }
        return rows
    }
}
