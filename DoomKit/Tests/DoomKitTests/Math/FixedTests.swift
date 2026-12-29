@testable import DoomKit
import Testing

struct FixedTests {
    private let half = Fixed(bits: 0x8000)

    @Test func `an integer goes in the high 16 bits`() {
        #expect(Fixed(3).bits == 0x30000)
        #expect(Fixed(-1).bits == -0x10000)
    }

    @Test func `a literal is a whole number`() {
        let three: Fixed = 3
        #expect(three == Fixed(3))
        #expect(half * 2 == 1)
    }

    @Test(arguments: [3, 0, -3])
    func `whole numbers survive the round trip`(integer: Int) {
        #expect(Int(Fixed(integer)) == integer)
    }

    @Test func `the integer part is rounded down`() {
        #expect(Int(half) == 0)
        #expect(Int(-half) == -1)
    }

    @Test func `additions and subtractions wrap around`() {
        #expect(Fixed.max + Fixed(bits: 1) == .min)
        #expect(Fixed.min - Fixed(bits: 1) == .max)
        #expect(-Fixed.min == .min)
    }

    @Test func `adding in place comes from AdditiveArithmetic`() {
        var value: Fixed = 1
        value += half
        #expect(value.bits == 0x18000)
    }

    @Test func `the product keeps the fraction`() {
        #expect(half * half == Fixed(bits: 0x4000))
        #expect(Fixed(-3) * half == Fixed(bits: -0x18000))
    }

    @Test func `the product is rounded down`() {
        #expect(Fixed(bits: -1) * half == Fixed(bits: -1))
    }

    @Test func `the quotient drops what does not fit in the fraction`() {
        #expect(Fixed(1) / 2 == half)
        #expect(Fixed(1) / 3 == Fixed(bits: 0x5555))
        #expect(Fixed(-1) / 3 == Fixed(bits: -0x5555))
    }

    @Test(arguments: [
        (Fixed(1), Fixed(0), Fixed.max),
        (Fixed(-1), Fixed(0), Fixed.min),
        (Fixed(30000), Fixed(bits: 1), Fixed.max),
        (Fixed(30000), Fixed(bits: -1), Fixed.min)
    ])
    func `a quotient that is too big gives the limit`(dividend: Fixed, divisor: Fixed, expected: Fixed) {
        #expect(dividend / divisor == expected)
    }

    @Test func `values are ordered`() {
        #expect(Fixed(-1) < half)
        #expect([Fixed(2), half, Fixed(-1)].sorted() == [Fixed(-1), half, Fixed(2)])
    }

    @Test func `the description is a decimal number`() {
        #expect("\(Fixed(1) + half)" == "1.5")
    }
}
