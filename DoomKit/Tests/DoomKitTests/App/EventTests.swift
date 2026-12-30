@testable import DoomKit
import Testing

struct EventTests {
    @Test func `a key can be written as text`() {
        let key: Key = "w"
        #expect(key == .character("w"))
        #expect(key != .function(1))
    }

    @Test func `the direction is that of the key that is held`() {
        var keyboard = Keyboard()
        #expect(keyboard.direction("a", "d") == 0)

        keyboard.handle(.keyDown("a"))
        #expect(keyboard.direction("a", "d") == -1)

        keyboard.handle(.keyDown("d"))
        #expect(keyboard.direction("a", "d") == 0)

        keyboard.handle(.keyUp("a"))
        #expect(keyboard.direction("a", "d") == 1)
    }

    @Test func `all the keys can be released at the same time`() {
        var keyboard = Keyboard()
        keyboard.handle(.keyDown("a"))
        keyboard.handle(.keyDown(.up))
        keyboard.releaseAll()
        #expect(keyboard.direction("a", "d") == 0)
        #expect(keyboard.direction(.up, .down) == 0)
    }
}
