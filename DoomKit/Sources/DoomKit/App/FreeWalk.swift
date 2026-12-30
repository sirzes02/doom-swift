/// Walks through the map, and through its walls too. It lets us look around before there is a player.
struct FreeWalk {
    /// Units of the map per tic, about the same as the player.
    private static let speed = 8
    /// angleturn, in g_game.c: what the player turns in a tic.
    private static let turn = Angle(bits: 640 << 16)
    /// VIEWHEIGHT: how high the eyes are over the floor.
    private static let eyes: Fixed = 41

    private(set) var position: Point
    private(set) var angle: Angle

    init(from start: MapThing) {
        position = start.position
        angle = Angle(degrees: start.degrees)
    }

    /// Moves one tic: W and S walk, and A and D turn.
    mutating func update(_ keyboard: Keyboard) {
        switch keyboard.direction("a", "d") {
        case -1: angle += Self.turn
        case 1: angle -= Self.turn
        default: break
        }

        let distance = Fixed(Self.speed * keyboard.direction("s", "w"))
        position.x += distance * angle.cosine
        position.y += distance * angle.sine
    }

    /// The eyes follow the floor of the room.
    func camera(in level: Level) -> Camera {
        let floor = level.bsp.subSector(at: position).sector.floorHeight
        return Camera(position: position, height: floor + Self.eyes, angle: angle)
    }
}
