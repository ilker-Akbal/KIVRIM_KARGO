# KIVRIM KARGO · Yayın hazırlığı · 0.7.0 RC2 · Android 8

**30 Aralık 2026 · RELEASE CANDIDATE PARTIAL.** [Aday raporu](RELEASE_CANDIDATE_RAPORU.md) dosyaları ve [yayın engelleri](YAYIN_ENGEL_KAPATMA_PLANI.md) kalan hesap kararlarını içerir. Bu sürüm yerel sınama için hazırlandı. Herhangi bir mağazaya veya dış sisteme gönderilmedi.

## Kayıt ve kurulum kanıtı

### Windows x64 · PASS

[ZIP](../build/KivrimKargo-Windows-x64-0.7.0-rc2.zip) ayrı bir klasöre açıldı. EXE, PCK ve iki lisans kaynaklarıyla eşleşti. [Windows kontrolü](../tools/windows_smoke.ps1) kullanıcı verilerini geçici APPDATA ve LOCALAPPDATA altında tutarak, gizli pencerede NVIDIA OpenGL ile çalıştı. Gerçek EXE’de [ilk açılış](ekranlar/v8/exe-solve00000003.png) sıfır teslimat ve [ikinci açılış](ekranlar/v8/exe-reload00000003.png) bir teslimat, bir pul gösterdi. Dağıtım EXE’si harici betik çalıştırmadığı için giriş olayları aynı çıkarılmış PCK’ye Godot 4.7.2 Windows üzerinden gönderildi. [001 sonucu](ekranlar/v8/result-001.png) ve [002’ye devam](ekranlar/v8/resume-002.png) kontrol edildi.

İkinci koşuda arşivdeki v0.7.0-rc1 EXE ve PCK ile başlanıp v0.7.0-rc2 paketine geçildi. Aynı test profili ve yedek SHA-256 özetleri değişmedi. Her aşama ayrı süreçte çalıştı. El ile oynama ve ses dinleme **NOT TESTED**.

```powershell
.\tools\windows_smoke.ps1 -Version 0.7.0 -ReferenceDirectory .\build\windows
.\tools\windows_smoke.ps1 -Version 0.7.0 -PreviousVersion 0.7.0-rc1 -ReferenceDirectory .\build\windows
```

### Android · İmza ve kayıt

[Android teknik raporu](ANDROID_YAYIN.md) derleme ve imzaları, [paket denetimi](../build/android/KivrimKargo-0.7.0-rc2-TEST-ONLY-checks.json) AAB ile evrensel APK’nın doğrulamasını içerir. Dokunmalar ADB ile 720×1280, 320 dpi, x86_64 test emülatörlerine gönderildi.

| İşlem | Gözlenen sonuç |
|---|---|
| API 36, 4 KB · Debug 7 → 8 | Arşivdeki 0.7.0-rc1 debug APK temiz test ortamına kuruldu. [162 teslimatlı sentetik kayıt](../tests/fixtures/profile-v5-162.json) uygulama açılarak doğrulandı. Aynı v2/v3 debug sertifikası ile `adb install -r` geçti. 30 Aralık’taki ilk kurulum zamanı 16.43.11 UTC olarak kaldı, güncelleme 16.43.35 UTC’de kaydedildi. Kurulu APK yerel SHA-256 değeriyle eşleşti. [Güncellemeden sonra](ekranlar/v8/upgrade.png) JSON alanları kaynakla eşleşti. |
| İçerik ve yeniden açma | [18. rotadan](ekranlar/v8/grid18.png) birinciye kadar 18 liste açıldı. [001 ipucu ve tekrar çözüm](ekranlar/v8/replayWin.png), albümde kaydırma ve [plakalar](ekranlar/v8/plates6.png) denendi. Yeniden açıldığında yalnızca son rota ve sağlama toplamı değişmişti. Altı tam istasyon, altı plaka, 18 kart ve sıfır pul korundu. [TR](ekranlar/v8/privacyTR.png) ve [EN](ekranlar/v8/privacyEN.png) gizlilik açıklaması Ayarlar’dan açıldı. |
| API 36 · Farklı sertifika | İngilizceye geçişten sonra kod 8 debug kurulumunun üzerine kod 8 TEST ONLY evrensel APK denendi. Android `INSTALL_FAILED_UPDATE_INCOMPATIBLE` ve imza uyuşmazlığı bildirdi. [Yeniden açılış](ekranlar/v8/rejected.png) öncesi ve sonrasında yüklü APK özeti, kurulum zamanları, ana kayıt ve yedek bayt bayt aynı kaldı. Uygulama kaldırılmadı, veri sıfırlanmadı. **Beklenen ret PASS**. |
| API 36, 16 KB · Temiz kurulum | Ayrı emülatöre test AAB’sinden çıkan evrensel APK kuruldu. Yüklü dosyanın SHA-256 özeti yerel APK’yla aynıydı. `getconf PAGE_SIZE` 16384 ve `pageSizeCompat=0`. 001 [ipucu](ekranlar/v8/ps16-hint.png) ve [tek hamlede teslimat](ekranlar/v8/ps16-win1.png), 002’de [bir hamle](ekranlar/v8/ps16-first.png) ve [geri alma](ekranlar/v8/ps16-undo.png) geçti. Geri alma karesi, 002’nin ilk karesiyle bayt düzeyinde aynıydı. [Yeniden açılınca](ekranlar/v8/ps16-restart.png) 002 ve bir pul göründü. |
| Gerçek yükleme ve Play imzası | **BLOCKED**. TEST ONLY ile yapılan deneme gerçek Play dağıtımını veya mağaza üzerinden yükseltmeyi doğrulamaz. Debug ve mağaza imzaları uyumsuz olabilir. |

Godot, bazı açılışlarda önbellekteki shader’ı yeniden derlediğine ilişkin uyarı verdi. Kontrol edilen uygulama günlüklerinde GDScript hatası görülmedi. Kullanıcıya ait gerçek kayıtlar veya fiziksel cihaz üzerinde işlem yapılmadı.

## Cihaz ve oyuncu kontrolü

ADB ilk denetimde bağlı cihaz göstermedi. Sonraki denetimler yalnızca emülatörleri içerdi. **PHYSICAL ANDROID NOT TESTED · PHYSICAL PERFORMANCE NOT TESTED.** iPhone ve iPad fiziksel donanımı da **NOT TESTED**.

Fiziksel cihaz oturumunda modeli, işletim sistemi/API, ekran, GPU, renderer ve belleği kaydedin. Önce uygulama kimliği ve imzayı denetleyin. Ayrı bir test cihazında temiz kurulum ve açılıştan sonra 001, 054 ve 153’te eklem, iki önizleme, kıvrılma, ipucu ve geri almayı deneyin. Dikey ekranı, cihazı çevirip geri dönmeyi, sesleri, ayarları, kayıt ve kapatıp açmayı sınayın. Ortalama FPS, p95, soğuk açılış ve ısınma gözlemlerini [emülatör verisinden](PERFORMANS_RAPORU.md) ayrı tutun. İmza hatasında kullanıcı uygulamasını kaldırmayın.

**HUMAN PLAYTEST NOT TESTED.** [İki oturumluk plan](OYUNCU_TEST_PLANI.md), [kısa form](OYUNCU_TEST_FORMU.md) ve [test APK’sı](../build/android/KivrimKargo-debug.apk) hazır. Otomatik dokunmalar gönüllü katılımı olarak sayılmadı.

**RC2 koruma testi.** [Hazırlık betiği](../tools/playtest.py) kurulu debug oyununun bulunduğu 4 KB test cihazında yeni profil oluşturmayı reddetti. Ana dosya ve yedek özetleri değişmedi. Gözlem formundaki 006, 014, 037, 054, 090, 108, 153 ve 162 henüz gönüllüyle sınanmadı.

**Önceki RC1 provası.** [Hazırlık betiği](../tools/playtest.py) denemesinde Android, uygulama klasöründe sabit bağlantıyı reddetti. Betik şimdi geçici dosyanın SHA-256 değerini doğrulayıp mevcut dosyayı ezmeden yeniden adlandırıyor. İlk test ortamında düzeltilen adımla 161 teslimat ve 162’ye devam görüldü. İkinci boş emülatörde güncel araç baştan sona çalıştı, 107 teslimat ve 108’e devam doğrulandı. Her iki ortamda da ikinci kurulum denemesi reddedildi ve profil özeti değişmedi.
