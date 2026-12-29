@testable import DoomKit
import Testing

struct RandomTests {
    /// The next numbers of a sequence, which is borrowed: `inout` changes it without copying it.
    private func take(_ count: Int, from random: inout Random) -> [Int] {
        (0 ..< count).map { _ in random.next() }
    }

    @Test func `the first number is the second of the table`() {
        var random = Random()
        #expect(take(4, from: &random) == [8, 109, 220, 222])
        #expect(random.index == 4)
    }

    @Test func `the numbers repeat after 256`() {
        var random = Random()
        let first = take(256, from: &random)
        #expect(random.index == 0)
        #expect(first.last == 0)
        #expect(take(256, from: &random) == first)
    }

    @Test func `the table is the one of the original`() {
        var random = Random()
        #expect(take(256, from: &random).reduce(0, +) == 32986)
    }

    @Test func `a sequence can go on from a position`() {
        var random = Random(index: 254)
        #expect(take(3, from: &random) == [249, 0, 8])
    }

    @Test func `reset goes back to the beginning`() {
        var random = Random()
        _ = take(10, from: &random)
        random.reset()
        #expect(random.next() == 8)
    }

    @Test func `two sequences do not affect each other`() {
        var simulation = Random()
        var menus = Random()
        _ = take(3, from: &menus)
        #expect(simulation.next() == 8)
        #expect(menus.next() == 222)
    }
}
