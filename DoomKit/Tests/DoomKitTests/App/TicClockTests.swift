@testable import DoomKit
import Testing

struct TicClockTests {
    private let start = SuspendingClock.now

    @Test func `there are 35 tics in each second`() {
        var clock = TicClock(start: start)
        var tics = 0
        for picture in 1 ... 600 {
            tics += clock.newTics(at: start + .seconds(1) * picture / 60)
        }
        #expect(tics == 350)
    }

    @Test func `a tic is given only once`() {
        var clock = TicClock(start: start)
        #expect(clock.newTics(at: start + .milliseconds(28)) == 0)
        #expect(clock.newTics(at: start + .milliseconds(29)) == 1)
        #expect(clock.newTics(at: start + .milliseconds(30)) == 0)
    }

    @Test func `after a long wait the game does not jump`() {
        var clock = TicClock(start: start)
        #expect(clock.newTics(at: start + .seconds(60)) == 5)
        #expect(clock.newTics(at: start + .seconds(60)) == 0)
        #expect(clock.newTics(at: start + .milliseconds(60029)) == 1)
    }
}
