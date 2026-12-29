import DoomKit
import Foundation

/// Lists the contents of WAD files: `swift run --package-path DoomKit wadlist wads/doom1.wad`
///
/// With `-map E1M1` at the end, it draws that map as an SVG image instead.
@main
struct WadList {
    static func main() {
        let words = CommandLine.arguments.dropFirst().split(separator: "-map", maxSplits: 1)
        guard let paths = words.first else {
            fail("Usage: wadlist file.wad [more files] [-map name]")
        }

        do {
            let files = paths.map { URL(filePath: $0) }
            if let name = words.dropFirst().first?.first {
                try print(MapSvg(name: name, contentsOf: files))
            } else {
                try print(WadListing(contentsOf: files))
            }
        } catch {
            fail("\(error)")
        }
    }

    /// Writes to the error output, so the message is not mixed with the list, and ends with an error code.
    private static func fail(_ message: String) -> Never {
        try? FileHandle.standardError.write(contentsOf: Data("\(message)\n".utf8))
        exit(EXIT_FAILURE)
    }
}
