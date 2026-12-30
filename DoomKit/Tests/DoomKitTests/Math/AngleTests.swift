@testable import DoomKit
import Testing

struct AngleTests {
    private let degrees45 = Angle(bits: 0x2000_0000)

    @Test func `a whole turn goes back to the beginning`() {
        #expect(Angle.degrees270 + .degrees180 == .degrees90)
        #expect(Angle.degrees90 - .degrees180 == .degrees270)
        #expect(-Angle.degrees90 == .degrees270)
    }

    @Test func `the fine index splits a turn into 8192 parts`() {
        #expect(Angle.zero.fineIndex == 0)
        #expect(Angle.degrees90.fineIndex == 2048)
        #expect(Angle(bits: .max).fineIndex == 8191)
    }

    @Test func `an angle can be made from its position in the tables or from degrees`() {
        #expect(Angle(fineIndex: 2048) == .degrees90)
        #expect(Angle(degrees: 90) == .degrees90)
        #expect(Angle(degrees: 315) == -.degrees45)
        #expect(Angle(degrees: 360) == .zero)
    }

    @Test func `the angles are compared without a sign`() {
        #expect(Angle.degrees90 < .degrees180)
        #expect(-Angle.degrees45 > .degrees270)
    }

    @Test func `the tables have the numbers of the original`() {
        #expect(Tables.sine.prefix(3).map(\.bits) == [25, 75, 125])
        #expect(Tables.tangent.first?.bits == -170_910_304)
        #expect(Tables.arcTangent.last == degrees45)
    }

    @Test func `sine and cosine`() {
        #expect(Angle.zero.sine.bits == 25)
        #expect(Angle.zero.cosine.bits == 65535)
        #expect(Angle.degrees90.sine.bits == 65535)
        #expect(Angle.degrees180.cosine.bits == -65535)
        #expect(Angle.degrees270.sine.bits == -65535)
    }

    @Test func `tangent`() {
        #expect(degrees45.tangent > Fixed(1))
        #expect((-degrees45).tangent < Fixed(0))
        #expect(Angle.degrees90.tangent == Tables.sine[0])
    }

    @Test(arguments: [
        (Point(x: 10, y: 0), Angle.zero),
        (Point(x: 10, y: 10), Angle(bits: 0x1FFF_FFFF)),
        (Point(x: 0, y: 10), Angle(bits: 0x3FFF_FFFF)),
        (Point(x: -10, y: 10), Angle(bits: 0x6000_0000)),
        (Point(x: -10, y: 0), Angle(bits: 0x7FFF_FFFF)),
        (Point(x: -10, y: -10), Angle(bits: 0x9FFF_FFFF)),
        (Point(x: 0, y: -10), Angle(bits: 0xC000_0000)),
        (Point(x: 10, y: -10), Angle(bits: 0xE000_0000))
    ])
    func `the direction of a point`(target: Point, expected: Angle) {
        let origin = Point(x: 100, y: -200)
        let moved = Point(x: origin.x + target.x, y: origin.y + target.y)
        #expect(Angle(from: origin, to: moved) == expected)
    }

    @Test func `a point seen from itself is at zero`() {
        let point = Point(x: 5, y: 5)
        #expect(Angle(from: point, to: point) == .zero)
    }
}
