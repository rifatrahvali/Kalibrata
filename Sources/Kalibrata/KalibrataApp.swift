import SwiftUI

@main struct KalibrataApp: App {
    @StateObject private var model = AppModel()

    var body: some Scene {
        WindowGroup("Kalibrata") {
            MainView()
                .environmentObject(model)
                .frame(minWidth: 740, minHeight: 520)
        }
        MenuBarExtra("Kalibrata", systemImage: "computermouse") {
            Text(model.status)
            Text("Aktif profil: \(model.activeProfile.name)")
            Divider()
            Button(model.settings.remappingEnabled ? "Yeniden eşlemeyi duraklat" : "Yeniden eşlemeyi etkinleştir") {
                model.setRemapping(!model.settings.remappingEnabled)
            }
            Button("Varsayılan ayarlara dön") { model.reset() }
            Divider()
            Button("Çık") { NSApplication.shared.terminate(nil) }
        }
    }
}
