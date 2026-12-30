@testable import DoomKit
import Testing

struct FreeWalkTests {
    @Test func `the W key walks to where it looks, and S back`() throws {
        // The player of the two rooms looks to the east
        var walk = try walk()
        walk.update(keyboard("w"))
        #expect(Int(walk.position.x + 1) == 58)
        #expect(Int(walk.position.y) == 50)

        walk.update(keyboard("s"))
        walk.update(keyboard("s"))
        #expect(Int(walk.position.x) == 42)
    }

    @Test func `the A key turns to the left and D to the right`() throws {
        var walk = try walk()
        walk.update(keyboard("a"))
        #expect(walk.angle == Angle(bits: 640 << 16))

        walk.update(keyboard("d"))
        walk.update(keyboard("d"))
        #expect(walk.angle == -Angle(bits: 640 << 16))
        #expect(walk.position == Point(x: 50, y: 50))
    }

    @Test func `the eyes follow the floor`() throws {
        let level = try Level(twoRooms())
        var walk = try walk()
        #expect(walk.camera(in: level).height == 41)

        for _ in 0 ..< 7 {
            walk.update(keyboard("w"))
        }
        #expect(walk.camera(in: level).height == 57)
    }

    private func walk() throws -> FreeWalk {
        try FreeWalk(from: #require(Level(twoRooms()).playerStart))
    }

    private func keyboard(_ key: Key) -> Keyboard {
        var keyboard = Keyboard()
        keyboard.handle(.keyDown(key))
        return keyboard
    }
}
