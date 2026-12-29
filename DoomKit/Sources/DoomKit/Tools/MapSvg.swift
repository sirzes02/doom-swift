package import Foundation

/// A map seen from above, as an SVG image. Not in the original: it shows the maps before there is a window.
package struct MapSvg {
    private static let margin = 64

    private let image: SvgElement

    package init(name: String, contentsOf urls: [URL]) throws {
        try self.init(MapData(name: name, from: Wad(contentsOf: urls)))
    }

    init(_ map: MapData) {
        let box = BoundingBox(enclosing: map.vertexes) ?? BoundingBox(center: Point(x: 0, y: 0), radius: 0)
        let (left, top) = (Int(box.left) - Self.margin, -Int(box.top) - Self.margin)
        let (right, bottom) = (Int(box.right) + Self.margin, -Int(box.bottom) + Self.margin)

        image = SvgElement("svg", [
            "xmlns": "http://www.w3.org/2000/svg",
            "viewBox": "\(left) \(top) \(right - left) \(bottom - top)",
            "style": "background:black"
        ]) {
            SvgElement("g", ["stroke-width": 8, "stroke-linecap": "round"]) {
                for line in map.lines {
                    Self.draw(line, from: map.vertexes[line.start], to: map.vertexes[line.end])
                }
            }
            for thing in map.things where !thing.flags.contains(.onlyMultiplayer) {
                Self.draw(thing)
            }
        }
    }

    /// In the map y grows upwards and in an SVG downwards, so every y changes its sign.
    private static func draw(_ line: MapLine, from start: Point, to end: Point) -> SvgElement {
        SvgElement("line", [
            "x1": Int(start.x), "y1": -Int(start.y), "x2": Int(end.x), "y2": -Int(end.y), "stroke": color(of: line)
        ])
    }

    private static func draw(_ thing: MapThing) -> SvgElement {
        // The types from 1 to 4 are the places where the players start
        let isPlayer = 1 ... 4 ~= thing.type
        return SvgElement("circle", [
            "cx": Int(thing.position.x), "cy": -Int(thing.position.y),
            "r": isPlayer ? 24 : 12, "fill": isPlayer ? "lime" : "deepskyblue"
        ])
    }

    /// What does something, such as a door or a switch, in yellow; the walls in red, and the steps in gray.
    private static func color(of line: MapLine) -> String {
        switch (line.special, line.left) {
        case (1..., _): "gold"
        case (_, nil): "red"
        case (_, .some): "dimgray"
        }
    }
}

extension MapSvg: CustomStringConvertible {
    package var description: String {
        image.description
    }
}
