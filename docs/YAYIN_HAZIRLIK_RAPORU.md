# KIVRIM KARGO · Yayın hazırlığı · 0.7.0 (7)

**16 Aralık 2026 · RELEASE CANDIDATE PARTIAL.** [Aday raporu](RELEASE_CANDIDATE_RAPORU.md) dosyaları ve [yayın öncesi kontrol listesi](MAGAZA_EKSIKLERI.md) kalan hesap kararlarını içerir. Bu sürüm yerel sınama için hazırlandı. Herhangi bir mağazaya veya dış sisteme gönderilmedi.

## Kayıt ve kurulum kanıtı

### Windows x64 · PASS

[ZIP](../build/KivrimKargo-Windows-x64-0.7.0-rc1.zip) ayrı bir klasöre açıldı. EXE, PCK ve iki lisans kaynaklarıyla eşleşti. [Windows kontrolü](../tools/windows_smoke.ps1) kullanıcı verilerini geçici APPDATA ve LOCALAPPDATA altında tutarak, gizli pencerede NVIDIA OpenGL ile çalıştı. Gerçek EXE’de [ilk açılış](ekranlar/v7/exe-solve00000003.png) sıfır teslimat ve [ikinci açılış](ekranlar/v7/exe-reload00000003.png) bir teslimat, bir pul gösterdi. Dağıtım EXE’si harici betik çalıştırmadığı için giriş olayları aynı çıkarılmış PCK’ye Godot 4.7.2 Windows üzerinden gönderildi. [001 sonucu](ekranlar/v7/result-001.png) ve [002’ye devam](ekranlar/v7/resume-002.png) kontrol edildi.

İkinci koşuda arşivdeki v0.6.0 EXE ve PCK ile başlanıp v0.7.0 paketine geçildi. Aynı test profili ve yedek SHA-256 özetleri değişmedi. Her aşama ayrı süreçte çalıştı. El ile oynama ve ses dinleme **NOT TESTED**.

```powershell
.\tools\windows_smoke.ps1 -Version 0.7.0 -ReferenceDirectory .\build\windows
.\tools\windows_smoke.ps1 -Version 0.7.0 -PreviousVersion 0.6.0 -ReferenceDirectory .\build\windows
```

### Android · İmza ve kayıt

[Android teknik raporu](ANDROID_YAYIN.md) derleme ve imzaları, [paket denetimi](../build/android/KivrimKargo-0.7.0-TEST-ONLY-checks.json) AAB ile evrensel APK’nın doğrulamasını içerir. Dokunmalar ADB ile 720×1280, 320 dpi, x86_64 test emülatörlerine gönderildi.

| İşlem | Gözlenen sonuç |
|---|---|
| API 34, 4 KB · Debug 6 → 7 | Arşivdeki 0.6.0 debug APK temiz test ortamına kuruldu. [162 teslimatlı sentetik kayıt](../tests/fixtures/profile-v5-162.json) uygulama açılarak doğrulandı. Aynı v2/v3 debug sertifikası ile `adb install -r` geçti. İlk kurulum zamanı korundu. [Güncellemeden sonra](ekranlar/v7/upgrade.png) JSON alanları kaynakla eşleşti. |
| İçerik ve yeniden açma | [18. rotadan](ekranlar/v7/grid18.png) birinciye kadar 18 liste açıldı. 001 ipucu ve tekrar çözüm, albümde kaydırma ve plakalar denendi. Yeniden açıldığında yalnızca son rota ve sağlama toplamı değişmişti. Altı tam istasyon, altı plaka, 18 kart ve sıfır pul korundu. [TR](ekranlar/v7/privacy7.png) ve [EN](ekranlar/v7/privacy7en.png) gizlilik açıklaması Ayarlar’dan açıldı. |
| API 34 · Farklı sertifika | İngilizceye geçişten sonra v7 debug kurulumunun üzerine v7 TEST ONLY evrensel APK denendi. Android `INSTALL_FAILED_UPDATE_INCOMPATIBLE` ve imza uyuşmazlığı bildirdi. [Yeniden açılış](ekranlar/v7/rejected.png) öncesi ve sonrasında yüklü APK özeti, kurulum zamanları, ana kayıt ve yedek bayt bayt aynı kaldı. Uygulama kaldırılmadı, veri sıfırlanmadı. **Beklenen ret PASS**. |
| API 36, 16 KB · Temiz kurulum | Ayrı emülatöre test AAB’sinden çıkan evrensel APK kuruldu. Yüklü dosyanın SHA-256 özeti yerel APK’yla aynıydı. `getconf PAGE_SIZE` 16384 ve `pageSizeCompat=0`. [001 ipucu ve teslimat](ekranlar/v7/ps16-win1.png), 002’de bir hamle ve [geri alma](ekranlar/v7/ps16-undo.png) geçti. [Yeniden açılınca](ekranlar/v7/ps16-restart.png) 002 ve bir pul göründü. |
| Gerçek yükleme ve Play imzası | **BLOCKED**. TEST ONLY ile yapılan deneme gerçek Play dağıtımını veya mağaza üzerinden yükseltmeyi doğrulamaz. Debug ve mağaza imzaları uyumsuz olabilir. |

Godot, bazı açılışlarda önbellekteki shader’ı yeniden derlediğine ilişkin uyarı verdi. Kontrol edilen uygulama günlüklerinde GDScript hatası görülmedi. Kullanıcıya ait gerçek kayıtlar veya fiziksel cihaz üzerinde işlem yapılmadı.

## Cihaz ve oyuncu kontrolü

ADB ilk denetimde bağlı cihaz göstermedi. Sonraki denetimler yalnızca emülatörleri içerdi. **PHYSICAL ANDROID NOT TESTED · PHYSICAL PERFORMANCE NOT TESTED.** iPhone ve iPad fiziksel donanımı da **NOT TESTED**.

Fiziksel cihaz oturumunda modeli, işletim sistemi/API, ekran, GPU, renderer ve belleği kaydedin. Önce uygulama kimliği ve imzayı denetleyin. Ayrı bir test cihazında temiz kurulum ve açılıştan sonra 001, 054 ve 153’te eklem, iki önizleme, kıvrılma, ipucu ve geri almayı deneyin. Dikey ekranı, cihazı çevirip geri dönmeyi, sesleri, ayarları, kayıt ve kapatıp açmayı sınayın. Ortalama FPS, p95, soğuk açılış ve ısınma gözlemlerini [emülatör verisinden](PERFORMANS_RAPORU.md) ayrı tutun. İmza hatasında kullanıcı uygulamasını kaldırmayın.

**HUMAN PLAYTEST NOT TESTED.** [İki oturumluk plan](OYUNCU_TEST_PLANI.md), [kısa form](OYUNCU_TEST_FORMU.md) ve [test APK’sı](../build/android/KivrimKargo-debug.apk) hazır. Otomatik dokunmalar gönüllü katılımı olarak sayılmadı.

[Hazırlık betiği](../tools/playtest.py) denemesinde Android, uygulama klasöründe sabit bağlantıyı reddetti. Betik şimdi geçici dosyanın SHA-256 değerini doğrulayıp mevcut dosyayı ezmeden yeniden adlandırıyor. İlk test ortamında düzeltilen adımla 161 teslimat ve 162’ye devam görüldü. İkinci boş emülatörde güncel araç baştan sona çalıştı, 107 teslimat ve 108’e devam doğrulandı. Her iki ortamda da ikinci kurulum denemesi reddedildi ve profil özeti değişmedi.
