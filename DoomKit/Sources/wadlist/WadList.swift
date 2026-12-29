import DoomKit
import Foundation

/// Lists the contents of WAD files: `swift run --package-path DoomKit wadlist wads/doom1.wad`
@main
struct WadList {
    static func main() {
        let paths = CommandLine.arguments.dropFirst()
        guard !paths.isEmpty else {
            fail("Usage: wadlist file.wad [more files]")
        }

        do {
            try print(WadListing(contentsOf: paths.map { URL(filePath: $0) }))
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
