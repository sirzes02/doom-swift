import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

/// A picture of the WAD in the middle of the screen, to save it in a file. Not in the original.
struct Picture {
    let image: CGImage

    init(name: String, palette number: Int, from wad: Wad) throws {
        let palettes = try Palette.all(in: wad["PLAYPAL"])
        guard palettes.indices.contains(number) else {
            throw ToolError.noPalette(number, count: palettes.count)
        }

        let patch = try Patch(wad[name])
        var screen = Screen()
        screen.draw(
            patch,
            x: (Screen.width - patch.width) / 2 + patch.leftOffset,
            y: (Screen.height - patch.height) / 2 + patch.topOffset
        )
        guard let image = screen.image(with: palettes[number]) else {
            throw ToolError.noImage(name)
        }
        self.image = image
    }

    func save(to url: URL) throws {
        let type = UTType.png.identifier as CFString
        guard let file = CGImageDestinationCreateWithURL(url as CFURL, type, 1, nil) else {
            throw ToolError.notSaved(url.lastPathComponent)
        }
        CGImageDestinationAddImage(file, image, nil)
        guard CGImageDestinationFinalize(file) else {
            throw ToolError.notSaved(url.lastPathComponent)
        }
    }
}

extension Screen {
    /// A copy of the screen as an image of the system, which also keeps the colors in a palette.
    func image(with palette: Palette) -> CGImage? {
        guard let rgb = CGColorSpace(name: CGColorSpace.sRGB),
              let colors = unsafe CGColorSpace(
                  indexedBaseSpace: rgb,
                  last: Palette.colors - 1,
                  colorTable: palette.bytes
              ),
              let provider = CGDataProvider(data: Data(pixels) as CFData)
        else {
            return nil
        }

        return unsafe CGImage(
            width: Self.width,
            height: Self.height,
            bitsPerComponent: 8,
            bitsPerPixel: 8,
            bytesPerRow: Self.width,
            space: colors,
            bitmapInfo: [],
            provider: provider,
            decode: nil,
            shouldInterpolate: false,
            intent: .defaultIntent
        )
    }
}
