import MetalKit
import SwiftUI

/// Puts the view of Metal, which is of AppKit, inside SwiftUI.
struct ScreenView: NSViewRepresentable {
    let renderer: ScreenRenderer

    func makeNSView(context _: Context) -> GameView {
        let view = GameView(frame: .zero, device: renderer.device)
        view.colorPixelFormat = .bgra8Unorm
        view.delegate = renderer
        view.onEvent = renderer.handle
        return view
    }

    func updateNSView(_: GameView, context _: Context) {}
}
