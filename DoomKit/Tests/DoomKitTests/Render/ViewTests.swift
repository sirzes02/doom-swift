@testable import DoomKit
import Testing

struct ViewTests {
    private let view = View()

    @Test func `the center and the edges`() {
        // The left edge is a bit further than 45 degrees
        #expect(view.columns(from: .degrees45, to: .zero) == 1 ..< 160)
        #expect(view.columns(from: .zero, to: -.degrees45) == 160 ..< 320)
        #expect(view.angle(ofColumn: 160) == .zero)
        #expect(view.angle(ofColumn: 0) > .zero)
        #expect(view.angle(ofColumn: 319) > .degrees180)
    }

    @Test func `what goes out of the view is cut`() {
        #expect(view.columns(from: .degrees90, to: .zero) == 0 ..< 160)
        #expect(view.columns(from: .degrees90, to: -.degrees45 - .degrees45 + Angle(bits: 1)) == 0 ..< 320)
    }

    @Test func `there are no columns from behind, out of the view or in a single point`() {
        #expect(view.columns(from: .zero, to: .degrees45) == nil)
        #expect(view.columns(from: .degrees180, to: .degrees90) == nil)
        #expect(view.columns(from: -.degrees90, to: .degrees180) == nil)
        #expect(view.columns(from: .zero, to: .zero) == nil)
    }

    @Test func `the distance to a point`() {
        let camera = Camera(position: Point(x: 10, y: 10), height: 0, angle: .zero)
        #expect(Int(camera.distance(to: Point(x: 40, y: 50)) + Fixed(bits: 0x8000)) == 50)
        #expect(Int(camera.distance(to: Point(x: -90, y: 10)) + Fixed(bits: 0x8000)) == 100)
        #expect(camera.distance(to: camera.position) == 0)
    }
}
