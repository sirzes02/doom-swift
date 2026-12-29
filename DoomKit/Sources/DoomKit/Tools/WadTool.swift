package import Foundation

/// What `wadlist` does: it lists the WAD, draws one of its maps or saves one of its pictures.
package enum WadTool {
    /// Gives the text to show. The pictures are saved in the folder.
    package static func run(_ words: some Sequence<String>, folder: URL) throws -> String {
        let arguments = Arguments(words)
        let files = arguments.files.map { URL(filePath: $0) }
        guard !files.isEmpty else {
            throw ToolError.usage
        }

        if let name = arguments[.map] {
            return try MapSvg(name: name, contentsOf: files).description
        }
        if let name = arguments[.picture] {
            let palette = arguments[.palette, as: Int.self] ?? 0
            let file = folder.appending(path: "\(name.lowercased()).png")
            try Picture(name: name, palette: palette, from: Wad(contentsOf: files)).save(to: file)
            return "Saved \(file.lastPathComponent)"
        }

        return try WadListing(contentsOf: files).description
    }
}

enum ToolError: Error, Equatable {
    case usage
    case noPalette(Int, count: Int)
    case noImage(String)
    case notSaved(String)
}

extension ToolError: CustomStringConvertible {
    var description: String {
        switch self {
        case .usage: "Usage: wadlist file.wad [more files] [-map name] [-picture name [-palette number]]"
        case let .noPalette(number, count): "There is no palette \(number): they go from 0 to \(count - 1)"
        case let .noImage(name): "The picture \(name) cannot be made"
        case let .notSaved(file): "The file \(file) cannot be saved"
        }
    }
}
