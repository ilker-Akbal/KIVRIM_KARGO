# KIVRIM KARGO · v0.7.0-rc2

**30 Aralık 2026 · RELEASE CANDIDATE PARTIAL**

Windows ve Android için yerel test paketleri üretildi. Üretim imzası, iOS doğrulaması, kamuya açık politika ve destek sayfaları, mağaza beyanları, performans kabulü ve gerçek cihaz kontrolleri açık. **Mağazaya gönderim önerilmiyor.** Hiçbir dosya GitHub’a, Play Console’a, App Store Connect’e, TestFlight’a veya barındırma hizmetine gönderilmedi.

**ANDROID RELEASE BLOCKED · IOS BUILD BLOCKED · STORE METADATA BLOCKED · PERFORMANCE PARTIAL.** Her engel için gereken bilgi, onay ve son test [kapatma planında](YAYIN_ENGEL_KAPATMA_PLANI.md).

## Doğrulanan kapsam

- Godot 4.7.2 stable, Compatibility. Başlangıçta `main` temizdi ve son commit `6d3b49b` idi. Oyunun 20 betiği, sahneleri, varlıkları ve bölüm JSON’ları değişmedi. Android 0.7.0 (8), Windows 0.7.0.0, iOS ön ayarı 0.7.0 (7).
- **PASS · 2.229.893 otomatik kontrol, 0 hata.** RC1’in altı test grubunun sonuçları RC2’de yeniden üretildi. [Dağılım](GELISTIRME_RAPORU.md) ve [çözümler](COZUM_RAPORU.md). 162/162 en kısa yol, 34.204 BFS durumu, 458.644 önizleme, 1.440 çözüm hamlesi ve 1.829 ipucu doğrulandı. Eklem, yönlü teslimat, geri alma, yeniden başlatma ve kazanma koşulları korundu.
- **PASS · Kayıt ve ekonomi.** v1–v5, v5 ile yeniden açma ve bozuk kayıttan yedeğe dönüş sınandı. 18 rota ve kart, altı istasyon ve 18 aşama, altı plaka korunuyor. 162 pul, 108 + 54 harcamayı karşılıyor. İpucu sınırsız. Geri alma ve yeniden başlatma ücretsiz. Yeni içerik, reklam, ödeme veya hesap yok.
- **PASS · Arayüz.** TR/EN, üç yazı boyutu, yüksek kontrast, kapalı hareket, yön işaretleri, güvenli alan ve menüler. 1.680 erişilebilirlik ve 648 arayüz yerleşimi sınandı. 12 ses efekti kod ve kaynak düzeyinde doğrulandı. Cihaz hoparlöründen dinleme yapılmadı.

## Durum ve kanıt

| Alan | Karar | Kapsam |
|---|---|---|
| Windows x64 | PASS | [Paket testi](YAYIN_HAZIRLIK_RAPORU.md) EXE’yi iki kez açtı. Aynı PCK ile giriş, kayıt ve 002’ye devam sınandı. Arşivdeki RC1 ile başlatılan bağımsız kayıt geçişi de geçti. |
| Android debug | PASS | [API 36, 4 KB](YAYIN_HAZIRLIK_RAPORU.md) aynı imza ile 7 → 8 güncelleme, sentetik 162 teslimat, tekrar açma ve iki dilde çevrim dışı gizlilik. Farklı sertifikada beklenen ret gerçekleşti, iki kayıt kopyası da korundu. |
| Android AAB | PASS · TEST ONLY | [Test imzalı release derlemesi](ANDROID_YAYIN.md), `bundletool validate`, `jarsigner`, DEX, SDK 36, üç ABI ve 16 KB kontrolleri geçti. Ayrı 16 KB API 36 emülatöründe evrensel APK ve kayıt açılışı doğrulandı. |
| Üretim anahtarı | BLOCKED | **RELEASE KEY CREATION BLOCKED**. Yükleme sertifikası bilinmiyor. Kalıcı anahtar oluşturulmadı. Geçici anahtar silindi. [Güvenli hazırlık aracı](../tools/create_upload_key.ps1) ile imza betiklerinin 17/17 koruma testi geçti. |
| Play Console ve kapalı test | BLOCKED | [Yedi Android kararı](ANDROID_YAYIN.md). Hesap türü ve tarihi, paket adı, en yüksek kullanılmış kod, kabul ve üretime geçiş şartı NOT VERIFIED. |
| Performans | PARTIAL | [A/B raporu](FAZ8_PERFORMANS_KOK_NEDEN.md). A ve B sırasıyla oyun 2/12 ve 1/12, menü 2/12 ve 2/12, stres 17/84 ve 20/84. Oyun yüklenmeden boş sahne 0/6. Kontrol süreleri düşülmedi. RC1’e özgü neden belirlenemedi. |
| iOS kaynak ve CI | PARTIAL | [İş akışı](../.github/workflows/ios-ci.yml) ve Xcode şema onarımı yerelde denetlendi. 15 yardımcı test ve 190 sentetik Godot kontrolü geçti. Bu kontroller ana toplama dahil değil. [CI EXECUTION BLOCKED · IOS CI NOT TESTED](CI_DOGRULAMA.md). |
| Xcode | BLOCKED | Windows’ta Xcode sürümü ve SDK çalıştırılamadı. [iOS şablonu](IOS_DERLEME_HAZIRLIGI.md) arm64 cihaz ve simülatör metaverisi içeriyor. İş akışı Xcode ve SDK 26+ kontrolü yapacak. |
| Dynamic Island iPhone | NOT TESTED | Simülatörde başlatma, gerçek güvenli alanlar, dokunma, ses ve fiziksel iPhone bekliyor. |
| 13 inç iPad | NOT TESTED | Simülatörde geniş tahta, metin, düğmeler, gerçek pencere boyutu değişimi ve fiziksel iPad bekliyor. |
| iOS imza ve çekim | BLOCKED | **IOS SIGNING BLOCKED · IOS SCREENSHOTS BLOCKED**. IPA, arşiv, iOS görseli ve TestFlight çıktısı yok. |
| Android görselleri | PASS | [20 özgün adaydan](magaza/README.md) sekiz TR ve sekiz EN seçildi. 1080×1920 PNG, 512×512 ikon ve 1024×500 tanıtım grafiği denetlendi. Console önizlemesi yapılmadı. |
| Web ve iletişim | PARTIAL | [Dört statik sayfa](GIZLILIK_VE_IZINLER.md) yerel HTTP, JavaScript kapalı, 3 tarayıcı, 120 görünüm ve her motorda 40 bağlantı kontrolü geçti. **SUPPORT CONTACT BLOCKED · PUBLIC URL BLOCKED**. Gerçek bağlantı eklenmedi. |
| Mağaza ve yaş | PARTIAL | [16 metin alanı](MAGAZA_METINLERI.md) sınır kontrolünden geçti. [IARC ve Apple yanıtları](GIZLILIK_VE_IZINLER.md) taslak. **AGE RATING NOT SUBMITTED · ACCOUNT REQUIREMENTS NOT VERIFIED.** |
| Cihaz ve gönüllü | NOT TESTED | **PHYSICAL ANDROID NOT TESTED · PHYSICAL PERFORMANCE NOT TESTED · HUMAN PLAYTEST NOT TESTED**. [Gözlem fişi](OYUNCU_TEST_FORMU.md) hazır. |

## Güvenlik ve veri

[Statik tarama](../tools/release_audit.py) çalışma ağacını, önceki yedi commit’in erişilebilir 580 farklı dosya içeriğini ve mesajlarını, Windows ve Android paketlerini kapsar. Git yazar kimlikleri rapora alınmaz. Belirli anahtar biçimleri, sabit parola kalıpları, kişisel iletişim işaretleri, proje betiklerindeki ağ erişimleri ve gizli geliştirme dosyaları aranır. Godot’un TLS kitaplığındaki boş sonlandırıcılı PEM biçim dizeleri ile Gradle’ın paket metaverisi incelendi. Anahtar içeriği veya geliştirme dizini saptanmadı. Yalnız sentetik test profilleri kaynak ağacındaki `tests/fixtures/` altında tutuluyor. Dağıtımda oyuncu profili yok.

[Üç Android paketi](ANDROID_YAYIN.md) izin istemiyor. 221 oyun girdisi eşleşti. Windows PCK içeriği ve debug APK’daki 240 içerik girdisi RC1 ile eşleşti. AAB ve evrensel APK’daki 230’ar içerik girdisinde, DEX sürüm kodu ile ilişkili sağlama değerleri normalleştirilince başka fark kalmadı. Bilinen reklam, ödeme veya analitik SDK’sı görülmedi. Godot Android kimliğini yerel bellekte okuyor. Oyunun bu değeri kaydettiği veya aktardığı bir yol saptanmadı. Sonuç statik inceleme ile sınırlı. Canlı ağ trafiği, gerçek kullanıcı kaydı, üretim sertifikalı paket ve iOS uygulaması üzerinde inceleme yapılmadı.

## Yerel teslim

| Dosya | Kullanım |
|---|---|
| [Windows ZIP](../build/KivrimKargo-Windows-x64-0.7.0-rc2.zip) | x64, iki lisans dahil |
| [Windows EXE](../build/windows/KivrimKargo.exe) ve [PCK](../build/windows/KivrimKargo.pck) | Aynı dizinde tutulmalı |
| [Android debug APK](../build/android/KivrimKargo-debug.apk) | Gönüllü testi ve aynı debug imzalı güncelleme |
| [TEST ONLY AAB](../build/android/KivrimKargo-0.7.0-rc2-TEST-ONLY.aab) | Yalnız paket ve imza akışı denemesi |
| [TEST ONLY evrensel APK](../build/android/KivrimKargo-0.7.0-rc2-TEST-ONLY-universal.apk) | Ayrı temiz test ortamı |
| [SHA-256](../build/SHA256-0.7.0-rc2.txt) · [Android doğrulama](../build/android/KivrimKargo-0.7.0-rc2-TEST-ONLY-checks.json) | Altı paket dosyası ile web taslağının yedi özeti ve AAB doğrulamaları |
| [Yerel web önizlemesi](../build/web/KivrimKargo-0.7.0-rc2-PREVIEW-ONLY.zip) | Dört taslak, CSS, simge ve başlık ayarları. Yayımlanmadı. |
| [Play klasörü](../build/play/0.7.0-rc2/) | İki dilin telefon ekranları ve ortak görseller |

Paketler Git dışında yerel `build/` klasöründedir. Eski Windows ve Android kopyaları `build/archive/0.6.0/` ve `build/archive/0.7.0-rc1/` altında korundu. RC1’in altı arşiv öğesi eski listeyle doğrulandı. TEST ONLY imzası sonraki derlemede değişir.

## Yayıncıdan beklenenler

[Mağaza kontrol listesini](MAGAZA_EKSIKLERI.md) izleyin. Android için doğrulanmış yükleme sertifikasını ve anahtar erişimini güvenli ortam üzerinden sağlayın veya yeni anahtar için açık onay verin. Play hesap türünü, tarihini ve üretim erişimini doğrulayın. Apple için Team ID, Bundle ID, yetkili Mac veya CI, dağıtım sertifikası, provisioning profile ve App Store Connect rolü gerekiyor. Yayıncı adı, destek ve gizlilik iletişimi, statik barındırma adresleri ve hedef yaş kararı eksik. Fiziksel cihaz ve gönüllü oturumlarını tamamlayın. İmzalı son paket ve performans yeniden doğrulanmadan yayın kararını kapatmayın.
