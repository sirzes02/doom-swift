@testable import DoomKit
import Testing

struct RendererTests {
    /// The gray of the walls from north to south, in rooms with a light of 160.
    private let wall: UInt8 = 88

    @Test func `a wall that is near fills the screen`() throws {
        let screen = try draw(Level(twoRooms()), angle: .degrees180)
        #expect((0 ..< Screen.height).allSatisfy { screen[160, $0] == wall })
    }

    @Test func `through an open line the next room is seen`() throws {
        // The wall is at 150, so each unit takes 160 / 150 pixels: from 87 over the eyes to 25 under them
        let screen = try draw(Level(twoRooms()), angle: .zero)
        #expect([7, 8, 126, 127].map { screen[160, $0] } == [5, wall, wall, 76])
    }

    @Test func `a closed door hides the next room`() throws {
        let level = try Level(twoRooms())
        level.sectors[1].ceilingHeight = level.sectors[1].floorHeight
        level.sectors[0].floorHeight = 16
        let screen = draw(level, angle: .zero)
        #expect((0 ..< 170).allSatisfy { screen[160, $0] == wall })
    }

    @Test func `a closed room covers all the columns`() throws {
        for angle in [Angle.zero, .degrees45, .degrees90, .degrees180, .degrees270] {
            let screen = try draw(Level(twoRooms()), angle: angle)
            #expect(!screen.pixels.contains(0))
        }
    }

    private func draw(_ level: Level, angle: Angle) -> Screen {
        var screen = Screen()
        Renderer().draw(level, from: Camera(position: Point(x: 50, y: 50), height: 41, angle: angle), on: &screen)
        return screen
    }
}
