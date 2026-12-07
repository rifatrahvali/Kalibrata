# Güvenlik

Uygulama Erişilebilirlik iznini kısayol üretimi ve CGEventTap erişimi için kullanır. Sistem Girdi İzleme izni de isteyebilir. Her iki izin macOS tarafından yönetilir. Root, kernel extension ve özel API kullanılmaz. Uygulamada ağ kodu, telemetri SDK'sı veya otomatik güncelleme bulunmaz. Yeniden eşleme kapanınca event tap kaldırılır. Kaynak kod güvenlik taraması ve çalışma zamanı ağ denetimi henüz yapılmadı.
