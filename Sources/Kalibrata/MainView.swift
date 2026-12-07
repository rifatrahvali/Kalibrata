import AppKit
import SwiftUI

private enum Page: String, CaseIterable, Identifiable {
    case dashboard = "Genel Bakış"
    case mappings = "Tuş Atamaları"
    case profiles = "Profiller"
    case permissions = "İzinler ve Gizlilik"
    var id: String { rawValue }
    var symbol: String {
        switch self {
        case .dashboard: return "computermouse"
        case .mappings: return "cursorarrow.click.2"
        case .profiles: return "square.stack"
        case .permissions: return "hand.raised"
        }
    }
}

struct MainView: View {
    @EnvironmentObject private var model: AppModel
    @State private var page: Page? = .dashboard
    @State private var newName = ""
    @State private var newBundle = ""

    var body: some View {
        NavigationSplitView {
            List(Page.allCases, selection: $page) { item in
                Label(item.rawValue, systemImage: item.symbol).tag(item)
            }
            .navigationTitle("Kalibrata")
        } detail: {
            Group {
                switch page ?? .dashboard {
                case .dashboard: dashboard
                case .mappings: mappings
                case .profiles: profiles
                case .permissions: permissions
                }
            }
            .padding(24)
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        }
        .toolbar {
            ToolbarItem { Text(model.status).foregroundStyle(.secondary) }
        }
    }

    private var dashboard: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Kalibrata").font(.largeTitle.bold())
            Text("Kalibre et ve ata").foregroundStyle(.secondary)
            Text("Aktif profil: \(model.activeProfile.name)")
            Toggle("Yeniden eşleme", isOn: Binding(
                get: { model.settings.remappingEnabled },
                set: { model.setRemapping($0) }
            ))
            .toggleStyle(.switch)
            if !model.settings.remappingEnabled {
                Text("Atamalar çalışmadan önce yeniden eşlemeyi açın. İzin gerekirse bu uygulamayı Erişilebilirlik listesine ekleyin.")
                    .foregroundStyle(.orange)
                HStack {
                    Button("Erişilebilirlik ayarlarını aç") { model.openAccessibilitySettings() }
                    Button("Uygulamayı Finder’da göster") { model.showAppInFinder() }
                }
            }
            Text("Yan tuş olayları sistem genelinde yakalanır. Birden fazla mouse bağlıysa atamalar hepsine uygulanır.")
                .foregroundStyle(.secondary)
            Button("Tuşları ayarla") { page = .mappings }
            Spacer()
        }
    }

    private var mappings: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Tuş Atamaları").font(.largeTitle.bold())
            Picker("Düzenlenen profil", selection: $model.selectedProfileID) {
                ForEach(model.settings.profiles) { profile in Text(profile.name).tag(profile.id) }
            }
            .frame(width: 320)
            Text("Önce kalibrasyonu başlatıp farenin yan tuşlarına basın. Görülen numarayı aşağıdaki atamada kullanın.")
                .foregroundStyle(.secondary)
            if !model.settings.remappingEnabled {
                HStack {
                    Text("Atamalar şu anda pasif.").foregroundStyle(.orange)
                    Button("Yeniden eşlemeyi aç") { model.setRemapping(true) }
                    Button("Erişilebilirlik ayarları") { model.openAccessibilitySettings() }
                }
            }
            HStack {
                Button(model.calibrating ? "Kalibrasyonu bitir" : "Kalibrasyonu başlat") {
                    model.calibrating ? model.stopCalibration() : model.startCalibration()
                }
                if let button = model.lastButton { Text("Algılanan tuş: \(button)").monospacedDigit() }
            }
            ForEach(mappingButtons, id: \.self) { button in
                HStack {
                    Text("Tuş \(button)").frame(width: 90, alignment: .leading)
                    Picker("İşlev", selection: Binding(
                        get: { model.selectedProfile.action(for: button) },
                        set: { model.setAction($0, for: button) }
                    )) {
                        ForEach(MouseAction.allCases) { action in Text(action.title).tag(action) }
                    }
                    .labelsHidden()
                    .frame(width: 250)
                }
            }
            Spacer()
        }
    }

    private var mappingButtons: [Int] {
        let stored = model.selectedProfile.mappings.map(\.button)
        let detected = model.lastButton.map { [$0] } ?? []
        return Array(Set(Array(2..<8) + stored + detected)).filter { $0 >= 2 }.sorted()
    }

    private var profiles: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("Profiller").font(.largeTitle.bold())
            Text("Ön plandaki uygulamanın bundle kimliğiyle eşleşen profil otomatik etkinleşir.")
                .foregroundStyle(.secondary)
            List(model.settings.profiles, selection: $model.selectedProfileID) { profile in
                VStack(alignment: .leading) {
                    Text(profile.name)
                    Text(profile.bundleIdentifier ?? "Tüm uygulamalar").font(.caption).foregroundStyle(.secondary)
                }.tag(profile.id)
            }.frame(height: 180)
            HStack {
                TextField("Profil adı", text: $newName)
                TextField("Bundle kimliği (ör. com.apple.Safari)", text: $newBundle)
                Button("Ekle") {
                    model.addProfile(name: newName, bundleIdentifier: newBundle)
                    newName = ""
                    newBundle = ""
                }.disabled(newName.isEmpty || newBundle.isEmpty)
            }
            Button("Seçili profili sil", role: .destructive) { model.deleteSelectedProfile() }
                .disabled(model.selectedProfile.bundleIdentifier == nil)
            Spacer()
        }
    }

    private var permissions: some View {
        VStack(alignment: .leading, spacing: 18) {
            Text("İzinler ve Gizlilik").font(.largeTitle.bold())
            Text("Erişilebilirlik ve Girdi İzleme izinleri tuşları yakalamak ve kısayol üretmek için gerekebilir.")
            HStack {
                Button("Erişilebilirlik iznini aç") { model.requestAccessibility() }
                Button("Girdi İzleme ayarlarını aç") { model.openInputMonitoringSettings() }
            }
            Text("Ayarlar yalnızca ~/Library/Application Support/Kalibrata/settings.json dosyasında tutulur. Uygulama ağ bağlantısı kurmaz.")
                .foregroundStyle(.secondary)
            Button("Tüm ayarları sıfırla", role: .destructive) { model.reset() }
            Spacer()
        }
    }
}
