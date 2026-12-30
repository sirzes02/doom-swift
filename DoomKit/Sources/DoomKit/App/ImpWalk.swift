/// An imp that walks with W, A, S and D. It lets us try the clock and the keyboard before there is a game.
struct ImpWalk {
    /// The imp seen from the front, in the four steps of its walk.
    static let sprites = ["TROOA1", "TROOB1", "TROOC1", "TROOD1"]

    /// How long each step lasts, as in the game.
    private static let ticsPerStep = 6
    /// Pixels per tic.
    private static let speed = 2

    /// Where its feet are on the screen.
    private(set) var x = 160
    private(set) var y = 120

    private var walkedTics = 0

    /// The number of its picture in `sprites`.
    var step: Int {
        walkedTics / Self.ticsPerStep % Self.sprites.count
    }

    /// Moves one tic. The limits keep the whole imp on the screen: a patch that does not fit is not drawn.
    mutating func update(_ keyboard: Keyboard) {
        let right = keyboard.direction("a", "d")
        let down = keyboard.direction("w", "s")
        guard (right, down) != (0, 0) else {
            walkedTics = 0
            return
        }

        x = min(max(x + right * Self.speed, 40), 280)
        y = min(max(y + down * Self.speed, 70), 190)
        walkedTics += 1
    }
}
