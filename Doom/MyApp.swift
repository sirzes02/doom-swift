import DoomKit
import SwiftUI

@main struct MyApp: App {
    private let renderer = Result { try ScreenRenderer(game: Game()) }

    var body: some Scene {
        Window("DOOM", id: "game") {
            ContentView(renderer: renderer)
        }
        .defaultSize(width: 960, height: 720)
    }
}
