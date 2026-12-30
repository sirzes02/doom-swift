// Ported from linuxdoom-1.10/d_event.h (event_t) and g_game.c (gamekeydown)
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

/// Something that the player did.
public enum Event: Equatable, Sendable {
    case keyDown(Key)
    case keyUp(Key)
}

/// Remembers which keys are held.
struct Keyboard {
    private var held: Set<Key> = []

    mutating func handle(_ event: Event) {
        switch event {
        case let .keyDown(key): held.insert(key)
        case let .keyUp(key): held.remove(key)
        }
    }

    mutating func releaseAll() {
        held.removeAll()
    }

    /// -1 if only the first key is held, 1 if only the second one is, and 0 with both or none.
    func direction(_ negative: Key, _ positive: Key) -> Int {
        switch (held.contains(negative), held.contains(positive)) {
        case (true, false): -1
        case (false, true): 1
        case (true, true), (false, false): 0
        }
    }
}
