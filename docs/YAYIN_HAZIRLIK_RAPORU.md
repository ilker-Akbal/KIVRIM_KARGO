# KIVRIM KARGO · Yayın hazırlığı · v0.6.0

**Karar · PARTIAL.** 15 Aralık 2026. Uygulama yerel test için paketlendi. Üretim imzası, iOS derlemesi, mağaza iletişim adresleri, resmî derecelendirme ve cihaz testleri bekliyor. Mağaza hesabı veya uzaktan dağıtım işlemi yapılmadı.

PASS doğrulanan kapsamı, PARTIAL kalan eksikleri, BLOCKED karşılanmayan önkoşulu ve NOT TESTED çalıştırılmayan testi gösterir.

## Teknik kontrol listesi

| Başlık | Durum | Kanıt ve sınır |
|---|---|---|
| Godot projesi | PASS | 4.7.2 stable, Compatibility. Başlangıç commit'i `2a2ef08`. [Regresyon](GELISTIRME_RAPORU.md) hatasız. |
| 162 bölüm ve ipuçları | PASS | [Çözüm raporu](COZUM_RAPORU.md) tüm JSON özetlerini, durumları, kazanma koşullarını, yolları ve 1.829 ipucu örneğini koruyor. |
| Kayıt ve ekonomi | PASS | v1–v5 uyumu, v5 yeniden açma, bozuk kayıt ve yedek, ödeme tekrarı, 162 pul. v6 kayıt şeması oluşturulmadı. |
| Türkçe ve İngilizce | PASS | İki dilde arayüz regresyonu ve [gerçek menü ve oyun kareleri](magaza/README.md). |
| Görsel erişilebilirlik | PASS | 1.680 yerleşim. 360×640, 720×1280, 1080×1920 ve 1080×2400. Üç metin boyutu, yüksek kontrast, hareket kapatma ve yapay güvenli alanlar. |
| İnsan oyuncu testi | NOT TESTED | [Mevcut plan](OYUNCU_TEST_PLANI.md) korunuyor. [054](ekranlar/v6/en-xl-054.png) ve [153](ekranlar/v6/tr-xl-153.png) yoğun hücrelerde gerçek dokunma ve işaretlerin anlaşılması bekliyor. |
| Performans | PARTIAL | [Seriler](PERFORMANS_RAPORU.md) ana oynanışta 18/18 PASS. Stresin 126 alt ölçümünden 7'si eşiği kaçırdı. SwiftShader GLES uyumsuzluğu açık. |
| Windows x64 | PASS | ZIP temiz çıkarıldı. İki EXE açılışı ve aynı PCK üzerinde otomatik girişle kayıt doğrulandı. |
| Android debug APK | PASS | İmza v2 ve v3. API 34 temiz kurulum, API 36 güncelleme, ipucu, geri alma, kapanış ve dönüş. |
| Android hedefi | PASS | `com.kivrimkargo.game`, sürüm 0.6.0, kod 6. Minimum 24, derleme ve hedef 36. Üç mimari. [Manifest ve araç sürümleri](ANDROID_YAYIN.md). |
| Android AAB | PARTIAL | Gradle release yapısı, bundletool, TEST ONLY imzası ve evrensel APK doğrulandı. Play Console kontrolü yapılmadı. |
| Üretim imzası | BLOCKED | **RELEASE SIGNING BLOCKED**. Yetkili yükleme anahtarı yok. Geçici anahtar silindi. |
| 16 KB | PASS | arm64-v8a ve x86_64 ELF ve ZIP hizalaması geçti. 16 KB x86_64 emülatörde kurulum ve oyun testi geçti. ARM donanım testi bekliyor. |
| Fiziksel Android | NOT TESTED | Bağlı fiziksel telefon yoktu. |
| iOS kaynakları | PARTIAL | [Ön ayar ve yerel denetim](IOS_DERLEME_HAZIRLIGI.md) geçti. Apple kimlikleri boş. |
| iOS Xcode build | BLOCKED | **iOS BUILD BLOCKED**. macOS ve Xcode yok. Takım ve Bundle ID doğrulanmadı. |
| iPhone ve iPad simülatörleri | NOT TESTED | macOS betiği çalıştırılmadı. |
| iOS fiziksel cihaz | NOT TESTED | Gerçek yükleme, güvenli alan, saklama ve ses kontrolü bekliyor. |
| İkonlar | PARTIAL | Boyut, opaklık, 32/48/64 piksel ve uyarlanabilir güvenli alan sınandı. Xcode ve mağaza önizlemesi bekliyor. |
| Ekran görüntüleri | PARTIAL | [Android](magaza/README.md) 10 TR ve 10 EN kare ile tanıtım grafiği denetlendi. iOS çekimi yok. |
| Mağaza metinleri | PARTIAL | [16 alan](MAGAZA_METINLERI.md) uzunluk ve biçim kontrolünden geçti. Mağaza formları bekliyor. |
| Gizlilik ve izinler | PARTIAL | [Politika ve beyan taslağı](GIZLILIK_VE_IZINLER.md), [TR](ekranlar/v6/privacy6.png) ve [EN](ekranlar/v6/en-privacy.png) çevrim dışı ekran var. Yayımlanmış politika bağlantısı **BLOCKED**. |
| Destek | BLOCKED | Yayıncı kimliği, destek adresi ve URL doğrulanmadı. |
| Yaş derecelendirmesi | BLOCKED | İçerik incelemesi ve yanıt taslağı var. Hedef yaş kararı, IARC ve Apple beyanı bekliyor. |
| Güvenlik | PARTIAL | Kaynak ve paket taraması geçti. Gerçek imzalı dağıtım, ağ trafiği kaydı ve iOS paket incelemesi yapılmadı. |

## Kurulum ve oynanış kanıtı

**Windows.** [ZIP](../build/KivrimKargo-Windows-x64-0.6.0.zip) içindeki EXE, PCK ve iki lisansın özetleri karşılaştırıldı. [Test betiği](../tools/windows_smoke.ps1) temiz klasörler ve geçici APPDATA ile gerçek Windows penceresini gizli bir üst pencere içinde NVIDIA OpenGL üzerinde çizdirdi. [İlk açılışta](ekranlar/v6/exe-solve00000003.png) 0 teslimat ve 0 pul, [ikinci açılışta](ekranlar/v6/exe-reload00000003.png) 1 teslimat ve 1 pul görüldü. Dağıtım EXE’si dış betik kabul etmediği için fare ve dokunma olayları aynı çıkarılmış PCK üzerinde Godot 4.7.2 ile gönderildi. [İpucuyla kazanılan 001](ekranlar/v6/result-001.png) ve [yeniden açılan 002](ekranlar/v6/resume-002.png) doğrulandı. Elle pencere kullanımı **NOT TESTED**.

**Android.** Üç ayrı test emülatöründe ADB dokunma olayları kullanıldı. İlk tam ekran sistem bildirimi kapatıldıktan sonra adımlar doğrulandı. Kullanıcı profillerine test verisi yazılmadı.

1. API 34 / 4096 bayt. Yeni debug kurulumunda 001, [ücretsiz ipucu](ekranlar/v6/api34-hint.png), [ilk teslimat](ekranlar/v6/api34-win1.png), 002'de hamle ve [geri alma](ekranlar/v6/api34-undo.png) sınandı. Zorla kapatıp açınca 002 ve bir pul korundu.
2. API 36 / 4096 bayt. Arşivdeki v0.5.0 debug APK ve [162 teslimatlık profil](../tests/fixtures/profile-v5-162.json) üzerine aynı imzayla `install -r` yapıldı. İlk kurulum zamanı değişmedi. [Güncelleme](ekranlar/v6/upgrade.png) sonrası içerik tüm alanlarda eşleşti. 18 rota listesi 18'den 1'e gezildi. [Tam rota](ekranlar/v6/grid18.png), [albümde kaydırma](ekranlar/v6/album17.png), [plakalar](ekranlar/v6/plates6.png) ve ayarlara girildi. 001 tekrarı ve yeniden açılış sonrası yalnız son rota ile sağlama toplamı değişti.
3. API 36 / 16384 bayt. Son TEST ONLY AAB'den türetilen evrensel APK'nın cihazdaki SHA-256 özeti yerel dosyayla eşleşti. `getconf PAGE_SIZE` 16384, birincil ABI x86_64, `pageSizeCompat=0`. [001'de ipucu ve kazanma](ekranlar/v6/ps16-win1.png), 002'de geri alma, kapatma ve [yeniden açılış](ekranlar/v6/ps16-restart.png) geçti.

**Dosyalar.** [SHA-256 listesi](../build/SHA256-0.6.0.txt) altı çıktıyı kapsar. Önceki debug APK ve Windows dosyaları `build/archive/0.5.0/` içinde korundu. Dağıtım dosyaları, imza malzemesi, emülatörler ve ham ölçümler Git'e eklenmedi. Sadece otomatik testlerin kullandığı sentetik profiller `tests/fixtures` altında. DEX ve oyun kaynaklarında reklam, analitik, ödeme SDK'sı, gizli anahtar veya kullanıcı profili bulunmadı. Uygulamanın yerel Android kimliği davranışı [gizlilik incelemesinde](GIZLILIK_VE_IZINLER.md) açıklanıyor.
