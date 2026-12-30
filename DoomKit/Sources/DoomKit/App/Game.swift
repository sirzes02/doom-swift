// Ported from linuxdoom-1.10/d_main.c (IdentifyVersion, D_PageDrawer)
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

public import Foundation

/// The game, as the app sees it. For now it shows the title, and a map to walk through.
public struct Game {
    /// The files that can have the game, in the order in which the original looks for them.
    private static let names = [
        "doom2f.wad", "doom2.wad", "plutonia.wad", "tnt.wad", "doomu.wad", "doom.wad", "doom1.wad"
    ]

    private let palettes: [Palette]
    private let title: Patch
    private let level: Level
    private let start: MapThing
    private let renderer = Renderer()

    private var clock = TicClock()
    private var keyboard = Keyboard()
    private var mode = Mode.title

    /// Looks for the WAD in the folder that DOOMWADDIR says, as the original, or in `wads`.
    public init(environment: [String: String] = ProcessInfo.processInfo.environment) throws {
        let folder = URL(filePath: environment["DOOMWADDIR"] ?? "wads", directoryHint: .isDirectory)
        let files = Self.names.lazy.map { folder.appending(path: $0) }
        guard let file = files.first(where: { FileManager.default.fileExists(atPath: $0.path) }) else {
            throw GameError.noWad(folder: folder.path)
        }

        let wad = try Wad(contentsOf: file)
        palettes = try Palette.all(in: wad["PLAYPAL"])
        title = try Patch(wad["TITLEPIC"])
        // Only the second game has MAP01
        level = try Level(MapData(name: wad.position(of: "MAP01") == nil ? "E1M1" : "MAP01", from: wad))
        guard let start = level.playerStart else {
            throw GameError.noStart(map: level.name)
        }
        self.start = start
    }

    public mutating func handle(_ event: Event) {
        keyboard.handle(event)
        if case .title = mode, event == .keyDown(.enter) {
            mode = .walking(FreeWalk(from: start))
        }
    }

    /// For when the window stops getting the keys: it will not know when they are released.
    public mutating func releaseKeys() {
        keyboard.releaseAll()
    }

    /// Moves the game until now. It can be nothing: the monitor shows more pictures per second than the tics.
    public mutating func update(at now: SuspendingClock.Instant = .now) {
        for _ in 0 ..< clock.newTics(at: now) {
            if case var .walking(walk) = mode {
                walk.update(keyboard)
                mode = .walking(walk)
            }
        }
    }

    /// What has to be on the window now.
    public func frame() -> Frame {
        var screen = Screen()
        switch mode {
        case .title: screen.draw(title)
        case let .walking(walk): renderer.draw(level, from: walk.camera(in: level), on: &screen)
        }
        return Frame(pixels: screen.pixels, colors: palettes[0].bytes)
    }

    /// What the player is doing. Enter goes from the title to the map.
    private enum Mode {
        case title
        case walking(FreeWalk)
    }
}

/// A picture for the window, by rows: each pixel is the number of one of its 256 colors.
public struct Frame: Sendable {
    public static let width = Screen.width
    public static let height = Screen.height

    public let pixels: [UInt8]
    /// The red, the green and the blue of each color, one after another.
    public let colors: [UInt8]
}

enum GameError: LocalizedError, Equatable {
    case noWad(folder: String)
    case noStart(map: String)

    var errorDescription: String? {
        switch self {
        case let .noWad(folder): "There is no WAD of the game in \(folder)"
        case let .noStart(map): "The map \(map) has no place for the player"
        }
    }
}
