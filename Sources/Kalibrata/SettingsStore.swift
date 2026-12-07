import Foundation

final class SettingsStore {
    let url: URL

    init(directory: URL? = nil) {
        let base = directory ?? FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask)[0]
        url = base.appendingPathComponent("Kalibrata/settings.json")
    }

    func load() -> SettingsFile {
        guard let data = try? Data(contentsOf: url),
              let settings = try? JSONDecoder().decode(SettingsFile.self, from: data),
              settings.schemaVersion == 1,
              settings.profiles.contains(where: { $0.bundleIdentifier == nil }) else {
            return SettingsFile()
        }
        return settings
    }

    func save(_ settings: SettingsFile) throws {
        try FileManager.default.createDirectory(at: url.deletingLastPathComponent(), withIntermediateDirectories: true)
        let data = try JSONEncoder().encode(settings)
        try data.write(to: url, options: .atomic)
    }
}
