import MetalKit
import SwiftUI

/// Puts the view of Metal, which is of AppKit, inside SwiftUI.
struct ScreenView: NSViewRepresentable {
    let renderer: ScreenRenderer

    func makeNSView(context _: Context) -> MTKView {
        let view = MTKView(frame: .zero, device: renderer.device)
        view.colorPixelFormat = .bgra8Unorm
        view.delegate = renderer
        return view
    }

    func updateNSView(_: MTKView, context _: Context) {}
}
