# KIVRIM KARGO · Faz 6 · v0.6.0

**15 Aralık 2026** · Godot 4.7.2 · Compatibility · TR/EN · Çevrim dışı

## Oyuncuya yansıyan değişiklikler

Yeni [uygulama ikonu](../assets/brand/launcher.png) kıvrılan üç paketi gösteriyor. Ayarlar'da [gizlilik metni](ekranlar/v6/privacy6.png) çevrim dışı okunabiliyor. 054 ve 153'te çakışma simgesiyle dönüş yönlerini ayırdık. Yön düğmelerinde hata ve öneri işaretlerini büyük metinlerden uzaklaştırdık.

Bölümler ve kurallar değişmedi. 162 teslimat, 18 rota ve kart, altı istasyon, 18 geliştirme, altı altın plaka, ücretsiz ipucu ve 12 ses efekti korundu. 162 benzersiz pulun 108'i istasyonlara, 54'ü plakalara yeter. Reklam, ödeme veya hesap eklenmedi. v1–v5 dosyaları okunuyor. Yazma biçimi v5 olarak kaldı.

## Testler

`2a2ef08` üzerinde başlangıçtaki 2.228.980 kontrol yeniden geçti. Son sürümde **2.229.893 otomatik kontrol ve 0 hata**. Paket testleri ve tekrar koşuları toplamın dışında.

| Grup | Kontrol | Sonuç |
|---|---:|---|
| [Bulmaca](COZUM_RAPORU.md) | 2.061.143 | 162/162 çözüm, 34.204 durum, 458.644 önizleme, 1.440 hamle. 1.829 ipucu ve tüm eski referanslar eşleşti. |
| Kayıt, ekonomi ve ses | 1.465 | Tam ve 161 teslimatlık v5 profilleri, eski biçimler, yedek kurtarma, ödül ve harcama kontrolleri. |
| Arayüz | 120.263 | 648 yerleşim, tüm çözümlerin ekranda oynatılması, fare ve dokunma. |
| Erişilebilirlik | 30.991 | 1.680 yerleşim, üç yazı boyutu, iki dil, yüksek kontrast, güvenli alan ve klavye. |
| Hareket ve çizim | 15.533 + 498 | Dönüş, geri alma, kapalı animasyon, istasyon ve kart görünümleri. |

[Performans ölçümlerinde](PERFORMANS_RAPORU.md) 054'ün önizlemesindeki medyan çizim çağrısı 41'den 31'e indi. 720×1280, 1080×1920 ve 1080×2400'de Pixel 8 AVD üzerinde 18 normal oyun turunun tamamı 58 FPS ve 20 ms p95 eşiklerini geçti. 126 stres alt ölçümünün yedisi geçmedi.

## Dağıtım

[Windows ZIP](../build/KivrimKargo-Windows-x64-0.6.0.zip) ve [Android debug APK](../build/android/KivrimKargo-debug.apk) kurulum ve kayıt kontrolünden geçti. [Test AAB'sinden](../build/android/KivrimKargo-0.6.0-TEST-ONLY.aab) üretilen APK, 16 KB emülatörde çalıştı. [Mağaza görselleri](magaza/README.md), [metinler](MAGAZA_METINLERI.md) ve [iOS ön ayarı](IOS_DERLEME_HAZIRLIGI.md) hazırlandı.

**Yayın hazırlığı PARTIAL.** Üretim imzası, macOS/Xcode, destek ve politika adresleri, resmî yaş derecelendirmesi bekliyor. Fiziksel cihaz ve [insan oyuncu testi](OYUNCU_TEST_PLANI.md) **NOT TESTED**. [Ayrıntılı durum ve kanıtlar](YAYIN_HAZIRLIK_RAPORU.md).
