// Ported from linuxdoom-1.10/m_argv.h and m_argv.c, with the ways d_main.c reads the values
// Copyright (C) 1993-1996 by id Software, Inc. Licensed under the GNU GPL v2 (see LICENSE).

/// The command line of the game, such as `-skill 4 -file one.wad two.wad`.
struct Arguments {
    /// The options that the game understands. More will come as they are needed.
    enum Option: String, CaseIterable {
        case episode
        case fast
        case file
        case map
        case noMonsters = "nomonsters"
        case palette
        case picture
        case respawn
        case skill
        case turbo
        case warp
    }

    private let words: [String]

    /// Takes the words after the name of the program.
    init(_ words: some Sequence<String>) {
        self.words = Array(words)
    }

    /// The words before the first option.
    var files: ArraySlice<String> {
        words.prefix { !$0.hasPrefix("-") }
    }

    /// Whether the option was given.
    func contains(_ option: Option) -> Bool {
        position(of: option) != nil
    }

    /// The word after the option, or nil without the option or the word.
    subscript(option: Option) -> String? {
        guard let position = position(of: option) else {
            return nil
        }
        return words.dropFirst(position + 1).first
    }

    /// The word after the option, as a number or any other type that can be read from a text.
    ///
    /// The original uses atoi, which turns what is not a number into 0. Here it gives nil.
    subscript<Value: LosslessStringConvertible>(option: Option, as _: Value.Type) -> Value? {
        self[option].flatMap(Value.init)
    }

    /// All the words after the option, up to the next one that begins with a dash.
    func list(_ option: Option) -> ArraySlice<String> {
        guard let position = position(of: option) else {
            return []
        }
        return words[(position + 1)...].prefix {
            !$0.hasPrefix("-")
        }
    }

    /// M_CheckParm: where the option is, in upper or lower case. The original gives 0 when it is missing.
    private func position(of option: Option) -> Int? {
        words.firstIndex { $0.lowercased() == "-\(option.rawValue)" }
    }
}
