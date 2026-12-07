import CoreGraphics

enum ShortcutSender {
    static func send(_ action: MouseAction) {
        guard let (key, flags) = action.shortcut,
              let source = CGEventSource(stateID: .hidSystemState),
              let down = CGEvent(keyboardEventSource: source, virtualKey: key, keyDown: true),
              let up = CGEvent(keyboardEventSource: source, virtualKey: key, keyDown: false) else { return }
        if action == .previousDesktop || action == .nextDesktop {
            sendDesktopShortcut(down: down, up: up, source: source)
            return
        }
        down.flags = flags
        up.flags = flags
        down.post(tap: .cghidEventTap)
        up.post(tap: .cghidEventTap)
    }

    private static func sendDesktopShortcut(down: CGEvent, up: CGEvent, source: CGEventSource) {
        let controlKey: CGKeyCode = 59
        guard let controlDown = CGEvent(keyboardEventSource: source, virtualKey: controlKey, keyDown: true),
              let controlUp = CGEvent(keyboardEventSource: source, virtualKey: controlKey, keyDown: false) else { return }
        controlDown.type = .flagsChanged
        controlDown.flags = .maskControl
        controlUp.type = .flagsChanged
        controlUp.flags = []
        let arrowFlags: CGEventFlags = [.maskControl, .maskSecondaryFn, .maskNumericPad]
        down.flags = arrowFlags
        up.flags = arrowFlags
        controlDown.post(tap: .cghidEventTap)
        down.post(tap: .cghidEventTap)
        up.post(tap: .cghidEventTap)
        controlUp.post(tap: .cghidEventTap)
    }
}
