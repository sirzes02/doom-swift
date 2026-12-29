import DoomKit
import Foundation

/// Lists the contents of WAD files: `swift run --package-path DoomKit wadlist wads/doom1.wad`
///
/// With `-map E1M1` at the end, it draws that map as an SVG image instead, and with `-picture TITLEPIC` it saves that
/// picture as titlepic.png.
@main
struct WadList {
    static func main() {
        do {
            try print(WadTool.run(CommandLine.arguments.dropFirst(), folder: .currentDirectory()))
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
