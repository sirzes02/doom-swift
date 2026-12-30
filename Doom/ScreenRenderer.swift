import DoomKit
import MetalKit

/// Draws the frames of the game with Metal. The graphics card turns the numbers of the pixels into colors.
final class ScreenRenderer: NSObject, MTKViewDelegate {
    let device: any MTLDevice

    private var game: Game
    private let queue: any MTLCommandQueue
    private let pipeline: any MTLRenderPipelineState

    init(game: Game) throws {
        guard let device = MTLCreateSystemDefaultDevice(), let queue = device.makeCommandQueue() else {
            throw RendererError.noMetal
        }
        let library = try device.makeLibrary(source: shaders, options: nil)
        let description = MTLRenderPipelineDescriptor()
        description.vertexFunction = library.makeFunction(name: "corner")
        description.fragmentFunction = library.makeFunction(name: "color")
        description.colorAttachments[0].pixelFormat = .bgra8Unorm

        self.device = device
        self.game = game
        self.queue = queue
        pipeline = try device.makeRenderPipelineState(descriptor: description)
    }

    func handle(_ event: Event) {
        game.handle(event)
    }

    func mtkView(_: MTKView, drawableSizeWillChange _: CGSize) {}

    /// Called for each picture of the monitor. If something is not ready, it waits for the next one.
    func draw(in view: MTKView) {
        if view.window?.isKeyWindow != true {
            game.releaseKeys()
        }
        game.update()

        let frame = game.frame()
        guard let pass = view.currentRenderPassDescriptor,
              let drawable = view.currentDrawable,
              let pixels = device.makeBuffer(bytes: frame.pixels, length: frame.pixels.count),
              let commands = queue.makeCommandBuffer(),
              let encoder = commands.makeRenderCommandEncoder(descriptor: pass)
        else {
            return
        }

        encoder.setRenderPipelineState(pipeline)
        encoder.setFragmentBuffer(pixels, offset: 0, index: 0)
        encoder.setFragmentBytes(frame.colors, length: frame.colors.count, index: 1)
        encoder.drawPrimitives(type: .triangleStrip, vertexStart: 0, vertexCount: 4)
        encoder.endEncoding()
        commands.present(drawable)
        commands.commit()
    }
}

enum RendererError: LocalizedError {
    case noMetal

    var errorDescription: String? {
        "This computer cannot use Metal"
    }
}

/// The program of the graphics card, in the language of Metal. It is compiled when the app opens.
///
/// `corner` puts a rectangle over the whole view, and `color` runs for each point of it.
private let shaders = """
#include <metal_stdlib>
using namespace metal;

struct Corner {
    float4 position [[position]];
    float2 place;
};

vertex Corner corner(uint number [[vertex_id]]) {
    float2 place = float2(number & 1, number >> 1);
    return { float4(place.x * 2 - 1, 1 - place.y * 2, 0, 1), place };
}

fragment float4 color(Corner in [[stage_in]],
                      constant uchar *pixels [[buffer(0)]],
                      constant packed_uchar3 *colors [[buffer(1)]]) {
    const uint2 size = uint2(\(Frame.width), \(Frame.height));
    uint2 pixel = min(uint2(in.place * float2(size)), size - 1);
    uchar3 color = colors[pixels[pixel.y * size.x + pixel.x]];
    return float4(float3(color) / 255, 1);
}
"""
