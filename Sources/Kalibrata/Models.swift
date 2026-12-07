import Foundation
import CoreGraphics

enum MouseAction: String, Codable, CaseIterable, Identifiable {
    case original, disabled, copy, paste, cut, undo, redo, selectAll, save, find
    case newTab, closeTab, reopenTab, back, forward, screenshot, spotlight
    case previousDesktop, nextDesktop

    var id: String { rawValue }

    var title: String {
        switch self {
        case .original: return "Varsayılan"
        case .disabled: return "Devre dışı"
        case .copy: return "Kopyala"
        case .paste: return "Yapıştır"
        case .cut: return "Kes"
        case .undo: return "Geri al"
        case .redo: return "Yinele"
        case .selectAll: return "Tümünü seç"
        case .save: return "Kaydet"
        case .find: return "Bul"
        case .newTab: return "Yeni sekme"
        case .closeTab: return "Sekmeyi kapat"
        case .reopenTab: return "Kapatılan sekmeyi aç"
        case .back: return "Önceki sayfa"
        case .forward: return "Sonraki sayfa"
        case .screenshot: return "Ekran görüntüsü"
        case .spotlight: return "Spotlight"
        case .previousDesktop: return "Sol masaüstüne geç"
        case .nextDesktop: return "Sağ masaüstüne geç"
        }
    }

    var shortcut: (CGKeyCode, CGEventFlags)? {
        let command = CGEventFlags.maskCommand
        switch self {
        case .copy: return (8, command)
        case .paste: return (9, command)
        case .cut: return (7, command)
        case .undo: return (6, command)
        case .redo: return (6, [command, .maskShift])
        case .selectAll: return (0, command)
        case .save: return (1, command)
        case .find: return (3, command)
        case .newTab: return (17, command)
        case .closeTab: return (13, command)
        case .reopenTab: return (17, [command, .maskShift])
        case .back: return (123, command)
        case .forward: return (124, command)
        case .screenshot: return (20, [command, .maskShift])
        case .spotlight: return (49, command)
        case .previousDesktop: return (123, .maskControl)
        case .nextDesktop: return (124, .maskControl)
        case .original, .disabled: return nil
        }
    }
}

struct Mapping: Codable, Equatable {
    var button: Int
    var action: MouseAction
}

struct Profile: Codable, Identifiable, Equatable {
    var id: UUID = UUID()
    var name: String
    var bundleIdentifier: String?
    var mappings: [Mapping] = []

    func action(for button: Int) -> MouseAction {
        mappings.first { $0.button == button }?.action ?? .original
    }
}

struct SettingsFile: Codable {
    var schemaVersion = 1
    var remappingEnabled = false
    var profiles = [Profile(name: "Genel")]
}
