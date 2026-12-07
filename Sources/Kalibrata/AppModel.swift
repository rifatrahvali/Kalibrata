import AppKit
import ApplicationServices
import SwiftUI

@MainActor final class AppModel: ObservableObject {
    @Published var settings: SettingsFile
    @Published var activeProfileID: UUID
    @Published var selectedProfileID: UUID
    @Published var lastButton: Int?
    @Published var calibrating = false
    @Published var status = "Yeniden eşleme kapalı"

    private let store = SettingsStore()
    private let engine = MouseEventEngine()
    private var appObserver: NSObjectProtocol?
    private var pendingEnable = false

    init() {
        let loaded = store.load()
        settings = loaded
        let generalID = loaded.profiles.first(where: { $0.bundleIdentifier == nil })!.id
        activeProfileID = generalID
        selectedProfileID = generalID
        engine.onButton = { [weak self] button in
            Task { @MainActor in self?.lastButton = button }
        }
        engine.onFailure = { [weak self] in
            Task { @MainActor in
                self?.settings.remappingEnabled = false
                self?.status = "Girdi izleme durdu. Yeniden etkinleştirin."
                self?.persist()
            }
        }
        appObserver = NSWorkspace.shared.notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil, queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.updateActiveProfile()
                if self?.pendingEnable == true && AXIsProcessTrusted() {
                    self?.enable(promptForPermission: false)
                }
            }
        }
        updateActiveProfile()
        if loaded.remappingEnabled { enable(promptForPermission: false) }
    }

    var selectedProfile: Profile {
        settings.profiles.first(where: { $0.id == selectedProfileID }) ?? settings.profiles[0]
    }

    var activeProfile: Profile {
        settings.profiles.first(where: { $0.id == activeProfileID }) ?? settings.profiles[0]
    }

    func updateActiveProfile() {
        let bundle = NSWorkspace.shared.frontmostApplication?.bundleIdentifier
        activeProfileID = settings.profiles.first(where: { $0.bundleIdentifier == bundle && bundle != nil })?.id
            ?? settings.profiles.first(where: { $0.bundleIdentifier == nil })!.id
        configureEngine()
    }

    func setAction(_ action: MouseAction, for button: Int) {
        guard let index = settings.profiles.firstIndex(where: { $0.id == selectedProfileID }) else { return }
        settings.profiles[index].mappings.removeAll { $0.button == button }
        if action != .original { settings.profiles[index].mappings.append(Mapping(button: button, action: action)) }
        persist()
        configureEngine()
    }

    func addProfile(name: String, bundleIdentifier: String) {
        let name = name.trimmingCharacters(in: .whitespacesAndNewlines)
        let bundleIdentifier = bundleIdentifier.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !name.isEmpty, !bundleIdentifier.isEmpty else { return }
        let profile = Profile(name: name, bundleIdentifier: bundleIdentifier)
        settings.profiles.append(profile)
        selectedProfileID = profile.id
        persist()
        updateActiveProfile()
    }

    func deleteSelectedProfile() {
        guard selectedProfile.bundleIdentifier != nil else { return }
        settings.profiles.removeAll { $0.id == selectedProfileID }
        selectedProfileID = settings.profiles.first!.id
        persist()
        updateActiveProfile()
    }

    func setRemapping(_ enabled: Bool) {
        if enabled { enable() } else {
            pendingEnable = false
            engine.stop()
            settings.remappingEnabled = false
            status = "Yeniden eşleme kapalı"
            persist()
        }
    }

    private func enable(promptForPermission: Bool = true) {
        guard AXIsProcessTrusted() else {
            pendingEnable = promptForPermission
            settings.remappingEnabled = false
            status = "Erişilebilirlik izni gerekli"
            if promptForPermission { requestAccessibility() }
            persist()
            return
        }
        guard engine.start() else {
            pendingEnable = true
            settings.remappingEnabled = false
            status = "Girdi izleme izni veya Event Tap erişimi gerekli"
            persist()
            return
        }
        pendingEnable = false
        settings.remappingEnabled = true
        status = "Yeniden eşleme açık"
        configureEngine()
        persist()
    }

    func requestAccessibility() {
        let options = [kAXTrustedCheckOptionPrompt.takeUnretainedValue() as String: true] as CFDictionary
        _ = AXIsProcessTrustedWithOptions(options)
    }

    func openAccessibilitySettings() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!)
    }

    func showAppInFinder() {
        NSWorkspace.shared.activateFileViewerSelecting([Bundle.main.bundleURL])
    }

    func openInputMonitoringSettings() {
        NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_ListenEvent")!)
    }

    func startCalibration() {
        calibrating = true
        lastButton = nil
        if engine.start() {
            configureEngine()
            status = "Bir mouse tuşuna basın"
        } else {
            calibrating = false
            status = "Girdi izleme izni gerekli"
        }
    }

    func stopCalibration() {
        calibrating = false
        if !settings.remappingEnabled { engine.stop() }
        configureEngine()
        status = settings.remappingEnabled ? "Yeniden eşleme açık" : "Yeniden eşleme kapalı"
    }

    func reset() {
        engine.stop()
        settings = SettingsFile()
        selectedProfileID = settings.profiles[0].id
        activeProfileID = selectedProfileID
        calibrating = false
        status = "Varsayılan ayarlara dönüldü"
        persist()
    }

    private func configureEngine() {
        let actions = activeProfile.mappings.reduce(into: [Int: MouseAction]()) { result, mapping in
            result[mapping.button] = mapping.action
        }
        engine.configure(actions: settings.remappingEnabled ? actions : [:], calibrating: calibrating)
    }

    private func persist() {
        do { try store.save(settings) }
        catch { status = "Ayarlar kaydedilemedi: \(error.localizedDescription)" }
    }

    deinit {
        if let appObserver { NSWorkspace.shared.notificationCenter.removeObserver(appObserver) }
        engine.stop()
    }
}
