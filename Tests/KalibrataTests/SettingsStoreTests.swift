import XCTest
@testable import Kalibrata

final class SettingsStoreTests: XCTestCase {
    func testDesktopActionsUseControlArrows() {
        XCTAssertEqual(MouseAction.previousDesktop.shortcut?.0, 123)
        XCTAssertEqual(MouseAction.nextDesktop.shortcut?.0, 124)
        XCTAssertEqual(MouseAction.previousDesktop.shortcut?.1, .maskControl)
        XCTAssertEqual(MouseAction.nextDesktop.shortcut?.1, .maskControl)
    }

    func testSettingsRoundTrip() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = SettingsStore(directory: directory)
        var settings = SettingsFile()
        settings.profiles[0].mappings = [Mapping(button: 3, action: .copy)]
        try store.save(settings)
        XCTAssertEqual(store.load().profiles[0].action(for: 3), .copy)
    }

    func testCorruptSettingsFallBackToDefaults() throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        let store = SettingsStore(directory: directory)
        try FileManager.default.createDirectory(at: store.url.deletingLastPathComponent(), withIntermediateDirectories: true)
        try Data("broken".utf8).write(to: store.url)
        XCTAssertFalse(store.load().remappingEnabled)
        XCTAssertEqual(store.load().profiles.count, 1)
    }
}
