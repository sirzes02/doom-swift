@testable import DoomKit
import Testing

struct ArgumentsTests {
    private let arguments = Arguments(["-skill", "4", "-file", "one.wad", "two.wad", "-FAST"])

    @Test func `an option is found in upper or lower case`() {
        #expect(arguments.contains(.fast))
        #expect(arguments.contains(.skill))
        #expect(!arguments.contains(.respawn))
    }

    @Test func `the value is the word after the option`() {
        #expect(arguments[.skill] == "4")
        #expect(arguments[.file] == "one.wad")
    }

    @Test func `without the option or the word there is no value`() {
        #expect(arguments[.warp] == nil)
        #expect(arguments[.fast] == nil)
    }

    @Test func `a value is read as another type`() {
        #expect(arguments[.skill, as: Int.self] == 4)
        #expect(arguments[.skill, as: Double.self] == 4.0)
        #expect(arguments[.file, as: Int.self] == nil)
        #expect(arguments[.warp, as: Int.self] == nil)
    }

    @Test func `a list ends at the next option`() {
        #expect(arguments.list(.file) == ["one.wad", "two.wad"])
        #expect(arguments.list(.fast).isEmpty)
        #expect(arguments.list(.warp).isEmpty)
    }

    @Test func `the name of the program is dropped by who makes them`() {
        let arguments = Arguments(["/Applications/Doom.app", "-warp", "1", "3"].dropFirst())
        #expect(arguments.list(.warp).compactMap { Int($0) } == [1, 3])
    }

    @Test(arguments: Arguments.Option.allCases)
    func `every option can be written`(option: Arguments.Option) {
        #expect(Arguments(["-\(option.rawValue)"]).contains(option))
    }

    @Test func `the files are the words before the options`() {
        #expect(Arguments(["a.wad", "b.wad", "-map", "E1M1"]).files == ["a.wad", "b.wad"])
        #expect(arguments.files.isEmpty)
    }

    @Test func `without words there is nothing`() {
        #expect(!Arguments([]).contains(.fast))
    }
}
