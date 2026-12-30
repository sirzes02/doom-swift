// Ported from linuxdoom-1.10/i_system.c (I_GetTime) and d_net.c (NetUpdate)
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

/// Says when the game has to move. It moves 35 times per second, in steps called tics, in any computer.
struct TicClock {
    static let ticsPerSecond = 35

    private static let tic = Duration.seconds(1) / ticsPerSecond
    /// If the computer was busy for longer, the rest of the time is lost: the game waits instead of jumping.
    private static let limit = 5

    private let start: SuspendingClock.Instant
    private var tics = 0

    init(start: SuspendingClock.Instant = .now) {
        self.start = start
    }

    /// How many tics have passed since the last time that we asked.
    mutating func newTics(at now: SuspendingClock.Instant) -> Int {
        let total = Int(start.duration(to: now) / Self.tic)
        defer { tics = total }
        return min(total - tics, Self.limit)
    }
}
