import DoomKit
import MetalKit

/// The view of the game. Besides showing the frames, it gets the keys.
final class GameView: MTKView {
    var onEvent: (Event) -> Void = { _ in }

    /// The keys go only to the view that accepts them.
    override var acceptsFirstResponder: Bool {
        true
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        window?.makeFirstResponder(self)
    }

    /// While a key is held, macOS sends it again and again. The game only wants the first one.
    override func keyDown(with event: NSEvent) {
        if !event.isARepeat, let key = Key(event) {
            onEvent(.keyDown(key))
        }
    }

    override func keyUp(with event: NSEvent) {
        if !event.isARepeat, let key = Key(event) {
            onEvent(.keyUp(key))
        }
    }
}

private extension Key {
    /// xlatekey: the key of the game for a key of macOS.
    init?(_ event: NSEvent) {
        switch event.specialKey {
        case .upArrow: self = .up
        case .downArrow: self = .down
        case .leftArrow: self = .left
        case .rightArrow: self = .right
        case .carriageReturn, .enter: self = .enter
        case .tab: self = .tab
        case .delete, .deleteForward: self = .backspace
        case let key? where (NSF1FunctionKey ... NSF12FunctionKey).contains(key.rawValue):
            self = .function(key.rawValue - NSF1FunctionKey + 1)
        case _?: return nil
        case nil: self.init(character: event.characters(byApplyingModifiers: [])?.first)
        }
    }

    /// The character is the one that the key writes alone: with Shift held, it is still the same key.
    init?(character: Character?) {
        switch character {
        case "\u{1B}": self = .escape
        case let character?: self = .character(character)
        case nil: return nil
        }
    }
}
