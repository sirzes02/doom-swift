/// A piece of an SVG image, with others inside. It is written as a tree, as the views of SwiftUI.
struct SvgElement {
    let name: String
    let attributes: KeyValuePairs<String, any CustomStringConvertible>
    let children: [SvgElement]

    init(
        _ name: String,
        _ attributes: KeyValuePairs<String, any CustomStringConvertible> = [:],
        @SvgBuilder children: () -> [SvgElement] = { [] }
    ) {
        self.name = name
        self.attributes = attributes
        self.children = children()
    }
}

/// The text of the image. The values are not escaped: all of them are ours.
extension SvgElement: CustomStringConvertible {
    var description: String {
        let start = ([name] + attributes.map { "\($0)=\"\($1)\"" }).joined(separator: " ")
        guard !children.isEmpty else {
            return "<\(start)/>"
        }
        return "<\(start)>\n\(children.map(\.description).joined(separator: "\n"))\n</\(name)>"
    }
}

/// Turns the elements that a closure names, one after another, into a list. The compiler calls these functions.
@resultBuilder
enum SvgBuilder {
    /// A single element.
    static func buildExpression(_ element: SvgElement) -> [SvgElement] {
        [element]
    }

    /// All that is between two braces.
    static func buildBlock(_ parts: [SvgElement]...) -> [SvgElement] {
        parts.flatMap(\.self)
    }

    /// The turns of a `for`.
    static func buildArray(_ parts: [[SvgElement]]) -> [SvgElement] {
        parts.flatMap(\.self)
    }
}
