@testable import DoomKit
import Testing

struct ImpWalkTests {
    @Test(arguments: zip(["w", "a", "s", "d"] as [Key], [[160, 118], [158, 120], [160, 122], [162, 120]]))
    func `each key moves it to its side`(key: Key, place: [Int]) {
        let imp = walk([key], tics: 1)
        #expect([imp.x, imp.y] == place)
    }

    @Test func `it never leaves the screen`() {
        let first = walk(["w", "a"], tics: 500)
        #expect(first.x == 40)
        #expect(first.y == 70)

        let last = walk(["s", "d"], tics: 500)
        #expect(last.x == 280)
        #expect(last.y == 190)
    }

    @Test func `its picture changes every 6 tics`() {
        #expect([0, 5, 6, 12, 18, 23, 24].map { walk(["d"], tics: $0).step } == [0, 0, 1, 2, 3, 3, 0])
    }

    @Test func `it stands still without keys`() {
        var imp = walk(["d"], tics: 10)
        imp.update(Keyboard())
        #expect(imp.x == 180)
        #expect(imp.step == 0)
    }

    private func walk(_ keys: [Key], tics: Int) -> ImpWalk {
        var keyboard = Keyboard()
        for key in keys {
            keyboard.handle(.keyDown(key))
        }
        var imp = ImpWalk()
        for _ in 0 ..< tics {
            imp.update(keyboard)
        }
        return imp
    }
}
