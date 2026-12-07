# Kalibrata

Kalibre et ve ata. macOS 13+ üzerinde mouse yan tuşlarına kısayol atayan yerel SwiftUI uygulaması. Kaynak kodda ağ istemcisi veya harici bağımlılık yoktur.

## Çalıştırma

Xcode 16.4 ve Swift 6.1.2 ile geliştirildi. `Kalibrata.xcodeproj` dosyasını Xcode'da açabilir veya proje dizininde `./script/build_and_run.sh` çalıştırabilirsiniz. Derlenen uygulama `dist/Kalibrata.app` içindedir.

Çalıştırma betiği varsa yerel Apple Development sertifikasıyla imzalar. Birden fazla sertifika varsa `KALIBRATA_SIGNING_IDENTITY` ortam değişkenine kullanılacak sertifikanın kimliğini verin. macOS izinleri imzalanan uygulamaya bağlıdır. Uygulamayı yeniden imzaladıktan sonra Erişilebilirlik iznini tekrar vermek gerekebilir.

İlk açılışta Erişilebilirlik ve gerekirse Girdi İzleme izinlerini macOS Sistem Ayarları'ndan verin. Uygulamada kalibrasyonu başlatıp tuşlara basın, görünen numaralara işlev atayın, sonra yeniden eşlemeyi etkinleştirin. Atamalar başlangıçta kapalıdır. İzin penceresi açılırsa izni verip uygulamaya dönün. Tuş 0 ve 1 için atama arayüzü yoktur.

## Kapsam ve kısıtlar

Şu an tek tıklamada sistem kısayolları, sol ve sağ masaüstüne geçiş (Control + Sol/Sağ Ok), devre dışı bırakma, profiller, kalibrasyon ve menü çubuğundan duraklatma vardır. CGEventTap fiziksel cihaz kimliği sağlamadığından atamalar bağlı tüm mouselara uygulanır. Trackpad ve klavyeden girdi kaydı yapılmaz. Kısayollar fiziksel macOS keycode değerleri kullandığından Türkçe F gibi düzenlerde karakter eşleşmesi ayrıca doğrulanmalıdır. Masaüstü geçişi macOS klavye kısayolu ayarına bağlıdır.

Fiziksel fareyle macOS 15.8.1 üzerinde kullanıcı tarafından doğrulanan sonuçlar: orta tuş 2, arkadaki yan tuş 4, öndeki yan tuş 3 olarak algılandı. Orta tuşun “Bul” ataması Chrome veya Finder'da arama alanını açtı. Arkadaki yan tuş sol masaüstüne, öndeki yan tuş sağ masaüstüne geçti. Diğer hazır işlevler ve bağlantı türleri fiziksel olarak doğrulanmadı.

Makro editörü, HID++ donanım erişimi, DPI, pil, gelişmiş tetikleyiciler, çoklu cihaz ayrımı, otomatik başlatma, Universal Binary, DMG ve notarization bu sürümde bulunmuyor. Donanım özellikleri için doğrulanmamış komut gönderilmez.

## Test

`swift test --disable-sandbox`
