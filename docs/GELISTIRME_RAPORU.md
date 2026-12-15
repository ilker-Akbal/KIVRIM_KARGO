# KIVRIM KARGO · Faz 4 · v0.4.0

**15 Aralık 2026** · Godot 4.7.2 · GDScript · Compatibility · TR/EN · Çevrim dışı

## Oyun ve görünüm

108 bölümün JSON verileri ve oyun kuralları `9cf73c0` ile aynı. 12 rota, 12 kart, 6 istasyon ve 18 geliştirme korundu. İstasyon başına 3 + 6 + 9 pul, toplam 108 pul gerekiyor.

[Seçilen eklem](ekranlar/uzun-secim-v4.png) hareket edecek paketleri vurguluyor. [Sol ve sağ önizlemeler](ekranlar/iki-yon-v4.png) şekil ve okla, [geçersiz iniş](ekranlar/sinir-v4.png) çarpı ve kısa açıklamayla ayrılıyor. [265 ms'lik dönüşte](ekranlar/kivrim-v4.png) zincir birlikte yükselip iniyor. Kazanılan pul ve kart [atlanabilir damga](ekranlar/damga-v4.png) ve [sonuçtan](ekranlar/sonuc-v4.png) önce kaydediliyor. 006, 014, 016, 037, 054, 090 ve 108'de bağlama göre kısa açıklamalar var.

[Rotalar](ekranlar/rotalar-v4.png), [istasyonlar](ekranlar/iskele-3.png) ve [albüm](ekranlar/album-v4.png) ortak görsel dili kullanıyor. [Ayarlarda](ekranlar/ayarlar-xl.png) üç metin boyutu, yüksek kontrast, animasyon anahtarı, ana ses, efekt düzeyi ve sessize alma var. 12 özgün efekt çevrim dışı çalışıyor. v1/v2/v3 dosyaları kendi özetleriyle doğrulanıp ilk başarılı kayıtta v4'e geçiyor.

## Doğrulama

Başlangıçta v0.3.0'ın 1.353.535 kontrolü geçti. **v0.4.0'da 1.378.761 kontrol geçti, 0 hata.** Paket testleri ve tekrarlar toplama eklenmedi.

| Grup | Kontrol | Sonuç |
|---|---:|---|
| [Kurallar ve BFS](COZUM_RAPORU.md) | 1.287.292 | 108/108 çözüm, 908 hamle, 21.443 durum, 286.208 önizleme ve 1.179 ipucu doğrulandı. |
| Arayüz | 65.677 | 432 yerleşim, 108 bölüm, kaydırma, ödüller ve menüler. |
| Erişilebilirlik | 16.249 | 960 yerleşim, TR/EN, klavye odağı, metin ve kontrast. 360×640, 720×1280, 1080×1920, 1080×2400 ve güvenli alan simülasyonu. |
| Tahta ve hareket | 8.082 | Önizleme, dönüş, hızlı giriş, geri alma, baştan başlatma, animasyon kapatma ve atlama. |
| Kayıt ve ses | 1.053 | Eski kayıtlar, yedek, tekil ödül ve satın alma, bakiye, ses kanalları ve efektler. |
| Çizim | 408 | 30 istasyon ve 24 kart görünümünün geometrisi. |

**Android.** İmza şemaları v2/v3 doğrulandı. Pixel 8 emülatöründe v0.3.0 üzerine APK güncellendi. [54 teslimat ve 42 pul](ekranlar/guncelleme-054.png), 54 rekor, istasyonlar ve tercihler korundu. ADB dokunuşlarıyla [055 yedi hamlede tamamlandı](ekranlar/guncelleme-055.png). Rota, istasyon ve albüm açıldı. Yeniden başlatınca [056, 43 pul](ekranlar/guncelleme-056.png), altı kart ve yeni ayarlar korundu.

**Windows.** ZIP'ten temiz çıkarılan dört dosya asıllarıyla bire bir eşleşti. EXE headless açıldı. Çıkarılan PCK üzerinde 65.677 arayüz kontrolü geçti.

## Açık noktalar ve paketler

[Android performansında](PERFORMANS_RAPORU.md) 58,51 FPS / 24,45 ms p95 ve tekrarda 57,50 FPS / 25,81 ms p95 ölçüldü. **58 FPS ve 20 ms hedefleri birlikte karşılanmadı.** Doğrudan SwiftShader GLES sürücüsünde boş sahnede de bağlama hatası var.

[Android görüntüleri](ekranlar) incelendi. Küçük okların kenarları ve büyük yazı boşlukları düzeltildi. [054'ün yoğun önizlemesinde](ekranlar/kontrast-v4.png) bir hücrede birden çok işaret bulunabiliyor. Bazı uzun etiketler sığdırılıyor. Test edilen dikdörtgen kontrollerin en dar boyutu 360 piksel genişlikte 45 pikseldi. Gerçek parmakla eklem seçimi, fiziksel telefon performansı, sesin dinleme değerlendirmesi, Windows görsel testi ve [insan oyuncu testi](OYUNCU_TEST_PLANI.md) **NOT TESTED**.

[Windows ZIP](../build/KivrimKargo-Windows-x64-0.4.0.zip) · [EXE](../build/windows/KivrimKargo.exe) ve [PCK](../build/windows/KivrimKargo.pck) · [Android debug APK](../build/android/KivrimKargo-debug.apk)
