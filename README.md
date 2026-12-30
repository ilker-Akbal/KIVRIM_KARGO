# KIVRIM KARGO

Godot 4.7.2 · Faz 8 · v0.7.0-rc2 · 162 bölüm · 18 posta rotası · Türkçe ve İngilizce

Windows'ta [ZIP'i](build/KivrimKargo-Windows-x64-0.7.0-rc2.zip) bir klasöre çıkarın ve `KivrimKargo.exe` dosyasını çalıştırın. `KivrimKargo.pck` aynı klasörde kalmalı. Android için [debug APK](build/android/KivrimKargo-debug.apk) hazır. Paketler yerel `build/` klasöründedir ve Git'e eklenmez.

**RELEASE CANDIDATE PARTIAL.** [RC2 raporu](docs/RELEASE_CANDIDATE_RAPORU.md) test sonuçlarını, [yayın engelleri](docs/YAYIN_ENGEL_KAPATMA_PLANI.md) kalan işlemleri ve gereken onayları gösterir. Android sürümü 0.7.0 (8), hedef API 36. [Kare süresi incelemesi](docs/FAZ8_PERFORMANS_KOK_NEDEN.md) iki sürümün aynı koşullarda ölçümlerini içerir. [AAB](build/android/KivrimKargo-0.7.0-rc2-TEST-ONLY.aab) ve [bundan üretilen APK](build/android/KivrimKargo-0.7.0-rc2-TEST-ONLY-universal.apk) yalnızca geçici test imzası taşır. Önceki debug kurulumunu güncellemek için aynı sertifika ile imzalanmış debug APK kullanın. İmza uyuşmazlığında uygulamayı kaldırmak yerel kayıtları silebilir. [iOS CI](docs/CI_DOGRULAMA.md) hazır, gerçek macOS derlemesi bekliyor. Mağazaya gönderim yapılmadı.

**Devam Et** ile sıradaki teslimatı açın. Önceki bir bulmacaya dönmek için **Posta Rotaları** ekranından rotayı ve bölüm numarasını seçin. Her rota art arda gelen dokuz bölümden oluşur. İki sayfa arasında kaydırın ya da okları kullanın. **Son rota** en son oynadığınız rotayı açar. **Sıradaki** ilerlemenizi izler. Her iki sayfadan da albüme ulaşabilirsiniz. Rota içindeki sayıların altındaki değerler en iyi hamle sayılarınızı gösterir.

Sarı eklemi seçin, ardından dönüş yönüne dokunun. Kilitli paket sabit kalır. Sonraki paketlerin hepsi birlikte yükselip döner. Yalnızca iniş hücreleri sayılır. Bütün paketleri yeşil çerçeveye yerleştirin. Yıldız varsa son paket o yuvada olmalı.

**37. bölümden itibaren** bazı yıldızların yanında düz bir ok var. Sondan bir önceki paketi okun bulunduğu hücreye, son paketi yıldıza yerleştirin. Ok, son bağlantının yönünü gösterir. Yıldızlı paketin hareket ederken izlediği yol serbesttir.

Uzun zincirlerde tahtanın altındaki numaralardan da eklem seçebilirsiniz. Hareket edecek zincir kalın çerçeveyle vurgulanır. Sola kıvrılan oklar kare, sağa kıvrılan oklar yuvarlak işaretin içindedir. Çarpı geçersiz inişi gösterir. Taşmada sınır çizgisine bakın. Ücretsiz **İpucu** mevcut düzende çözüme giden bir hamleyi vurgular. Hamleyi yapmak için yön düğmesine basın.

Windows'ta **1–7** eklem seçer, **← / →** döndürür, **H** ipucu gösterir, **Z** geri alır, **R** baştan başlatır. **Esc** önceki ekrana döner. **Tab / Shift+Tab** veya **↑ / ↓** odağı taşır. **Enter** veya **Boşluk** seçer ve teslimat animasyonunu atlar. Posta rotaları, bölüm listesi, istasyonlar ve albümde **← / →** sayfayı değiştirir.

## Ayarlar

Türkçe veya İngilizceyi seçebilirsiniz. Normal, büyük ve çok büyük metin seçenekleri var. Uzun satırlar kullanılabilir alana sığdırılır. Yüksek kontrast çerçeveleri ve yön işaretlerini belirginleştirir. Animasyonları kapatınca paketler doğrudan iniş konumuna geçer. İpucu, önizleme ve hata açıklamaları ses kapalıyken de çalışır.

Ana ses ve efekt düzeylerini ayrı ayrı değiştirebilirsiniz. Ses anahtarı iki değeri de koruyarak oyunu sessize alır. [12 özgün efektin üreticisi](tools/generate_audio.gd) tonları ve kâğıt sesini matematiksel olarak üretir. [Ses kaynağı](assets/postal_sounds.res) oyunla birlikte gelir. Harici ses örneği veya müzik kullanılmadı. Sesler ve [arayüz simgeleri](assets/stencils.svg) bu oyun için hazırlandı. Harici lisanslar sayfanın sonunda.

## Teslimat, pul, kart ve plakalar

Bir bölümü ilk kez tamamladığınızda bir posta pulu kazanırsınız. Tekrar oynayarak rekorunuzu iyileştirebilirsiniz. Dokuzuncu teslimatla rota kartınız otomatik olarak **Teslimat Albümü**'ne eklenir ve sıradaki rota açılır. Sonuç animasyonunu **Atla** ile geçebilirsiniz. Ödüller kazandıran hamlede kaydedilir.

İlk 12 rotada her iki rotanın tamamlanması bir istasyon açar. **İstasyonlar** ekranında sonraki aşamayı önizleyebilirsiniz. Posta kutusu ve çiçekler 3 pul, tente ve paket standı 6 pul, flamalar ve aydınlatma 9 pul tutar. Altı istasyonun 18 aşaması toplam 108 pul tutar. Dekorasyonlar oyun kurallarını etkilemez. Oyun çevrim dışı çalışır, reklam ve gerçek parayla satın alma içermez.

Albümde kart numarasına dokunabilir, oklarla veya yatay kaydırmayla ilerleyebilirsiniz. 18 koleksiyon kartının her biri ilgili rota bittiğinde otomatik açılır. Bir kartı tekrar kazanamazsınız.

**Teslimat Albümü → Altın plakalar** yoluyla vitrine girin. Çan Avlusu, Taş Kanyon, Turna Gölü, Yol Ayrımı, Teleferik ve Kutup Işıkları rotalarından her biri tamamlandığında o rotanın plakası alınabilir. Önce plaka seçin, sonra **Plakayı al** düğmesine dokunun. Sadece seçmek pul harcamaz. Sahibi olduğunuz plakanın kartında bir yıldız görünür.

| Hedef | Pul |
|---|---:|
| 162 bölümün ilk teslimatları | +162 |
| 6 istasyon × (3 + 6 + 9) | −108 |
| 6 plaka × 9 | −54 |
| Hepsi tamamlandığında kalan | 0 |

## Eski kayıtlar

v0.7.0 kayıt şeması v5 olarak kaldı. v0.1.0 ile v0.6.0 arasındaki ilerleme aynı `user://profile.json` dosyasından okunur. Eski rekorlar ve tercihler korunur. 16 bölüm bitirdiyseniz 17. bölüm, 16 pul ve bir kart hazırdır. 54 bölüm bitirdiyseniz 55. bölüm, toplam 54 kazanılmış pul ve altı kart hazırdır. 108 bölümü tamamladıysanız 109. bölüm, 12 kart ve eski harcamalardan kalan bakiye hazırdır. 107 teslimatınız varsa 108. bölüm açık kalır. Eski dosyalarda son rota bilgisi yoksa başlangıçta son tamamlanan bölümün rotası kullanılır. Açılışta ödül dağıtımı tekrarlanmaz. Android'de mevcut kaydı tutmak için aynı imza anahtarıyla üretilmiş APK'yı eski kurulumun üzerine yükleyin.

[Kayıt kodu](scripts/services/profile.gd) dosyanın özgün sürümüne ait alanları, bölüm sırasını ve SHA-256 özetini doğrular. v5 biçimi bir sonraki başarılı kaydetmede yazılır. Kazanılan pul ve kartlar tamamlanan bölümlerden, harcamalar ise istasyon aşamalarından ve alınan plakalardan hesaplanır. Kayıt önce geçici dosyaya yazılır ve okunarak denetlenir. Ana dosya değiştirildikten sonra `.bak` kopyası yenilenir. Ana dosya okunamazsa yedek denenir. İki kopya da geçersizse oyun boş profille açılır. Yazma hatasında yeni teslimat bellekte tutulur, başarısız istasyon ve plaka harcamaları işlenmez. **Ayarlar → Gizlilik** üzerinden yerel kayıt ve Android kimliğiyle ilgili açıklamayı açabilirsiniz.

## Geliştirme ve doğrulama

Bu klasördeki `project.godot` dosyasını Godot 4.7.2 ile açıp F5'e basın. PowerShell ile kurulum ve test için proje kökünde şu komutları çalıştırabilirsiniz.

```powershell
$gd = 'Godot_v4.7.2-stable_win64_console.exe'
& $gd --headless --path . --import
& $gd --headless --path . -s res://tests/core_tests.gd -- --legacy
& $gd --headless --path . -s res://tests/core_tests.gd -- --v2
& $gd --headless --path . -s res://tests/core_tests.gd -- --v4
& $gd --headless --path . -s res://tests/core_tests.gd
& $gd --headless --path . -s res://tests/profile_tests.gd
& $gd --headless --path . -s res://tests/art_tests.gd
& $gd --headless --path . -s res://tests/motion_tests.gd
& $gd --headless --fixed-fps 60 --path . -s res://tests/accessibility_tests.gd
& $gd --headless --fixed-fps 60 --path . -s res://tests/ui_tests.gd
.\tools\package.ps1
```

Paketleme için motorun aynı sürümdeki dışa aktarma şablonları gerekiyor. Android için Godot'ta Android SDK, JDK ve debug imza anahtarı tanımlanmalı. Tek hedef seçmek için `-Target Windows` veya `-Target Android` kullanılabilir.

Tam çekirdek testi 162 bölümü çözer. Tüm JSON özetlerini, en kısa yolları, durum geçişlerini, kazanma durumlarını ve 1.829 örnek ipucunu v0.5.0 referanslarıyla karşılaştırıp [çözüm raporunu](docs/COZUM_RAPORU.md) üretir. Referanslar [001–054](tests/fixtures/levels_v2.tsv), [055–108](tests/fixtures/levels_v3.tsv) ve [109–162](tests/fixtures/levels_v5.tsv) olarak ayrılmıştır. `--legacy` ilk 16 bölümü, `--v2` ilk 54 bölümü, `--v4` ilk 108 bölümü çalıştırır. Tam test bu regresyon kontrollerini de içerir. Çizim testi, istasyon aşamaları ve kartlardaki şekillerin renklerden bağımsız geometrisini denetler. Arayüz ve kayıt testleri geçici profiller kullanır. Bölüm JSON dosyalarında isteğe bağlı `entry` alanı yıldızdan sondan bir önceki pakete giden birim vektördür. Örneğin `[0,-1]` için yıldızın üst hücresi gerekir ve ekrandaki ok aşağı bakar.

Windows'ta `.\tools\windows_smoke.ps1 -Version 0.7.0 -ReferenceDirectory .\build\windows` sıkıştırılmış paketi ayrı kullanıcı klasörleriyle test eder. Önceki sürüm arşivi varsa `-PreviousVersion 0.7.0-rc1` ekleyerek sürümler arası kayıt geçişini sınayın. Android test demeti için `python -B tools/android_aab.py --test-only` çalıştırılabilir. Test imzası her çalıştırmada değişir. Dağıtım anahtarı gerekmez. `python -B tools/ios_project.py` yalnızca ön ayarı ve ikonun biçimini denetler.

[Paket ve web önizleme özetleri](build/SHA256-0.7.0-rc2.txt) için `python -B tools/release_audit.py` çalıştırın. Denetim yerel `build/archive/0.7.0-rc1/` kopyaları ve `python -B tools/check_public.py --preview` ile hazırlanan yerel web arşivini kullanır. [İmzalama yönergesi](docs/ANDROID_YAYIN.md) test ve yükleme anahtarlarını ayırır.

[Çevrim dışı açıklama](docs/GIZLILIK_VE_IZINLER.md) ve dört yerel sayfa hazır. [Gizlilik](public/tr/privacy/index.html) · [Destek](public/tr/support/index.html) · [Privacy](public/en/privacy/index.html) · [Support](public/en/support/index.html). Playwright ve tarayıcıları olan Python ile `python -B tools/check_public.py --all` sayfaları yalnızca yerel HTTP üzerinden sınar. Pillow ile `python -B tools/check_store.py --stage` Play için sekizer telefon görüntüsünü hazırlar. `python -B tools/check_copy.py` metin alanlarını denetler.

Android ölçümü için `tools/lab.ps1 -Mode benchmark` ile ayrı test APK’sı oluşturun. Ardından `python -B tools/measure.py --serial emulator-5580 --runs 3` komutunda test emülatörünüzün seri numarasını kullanın. Soğuk ve sıcak sonuçlar ayrı yazılır. Senaryoları ve komutları [performans raporunda](docs/PERFORMANS_RAPORU.md) bulabilirsiniz.

Android emülatöründe donanım hızlandırma tercih edilir. Doğrudan SwiftShader GLES 3.0 sürücüsünde boş sahnede de `GL_MAX_FRAGMENT_UNIFORM_VECTORS (261)` hatası görüldü. Faz 4’te geçici emülatörde [ANGLE sürücüsü](https://chromium.googlesource.com/angle/angle/+/HEAD/doc/DevSetupAndroid.md#angle-for-a-single-opengl-es-app) yalnızca test paketi için seçildi. Denemeden sonra ayar geri alındı. Oyun cihazın sürücü ayarını değiştirmez.

- [Android paket denetimleri](docs/ANDROID_YAYIN.md) ve [iOS hazırlığı](docs/IOS_DERLEME_HAZIRLIGI.md)
- [TR/EN metinler](docs/MAGAZA_METINLERI.md) ve [Android görselleri](docs/magaza/README.md)
- [Gizlilik, izinler ve yaş derecelendirmesi](docs/GIZLILIK_VE_IZINLER.md)
- [Performans raporu ve yeniden ölçüm](docs/PERFORMANS_RAPORU.md)
- [Gönüllü gözlem fişi](docs/OYUNCU_TEST_FORMU.md) ve [oyuncu test planı](docs/OYUNCU_TEST_PLANI.md)
- [Gelir modeli kararı](docs/GELIR_MODELI_KARARI.md)
- [Geliştirme raporu](docs/GELISTIRME_RAPORU.md)
- [Bölüm çözümleri ve arama sonuçları](docs/COZUM_RAPORU.md)
- [Nunito yazı tipi lisansı](assets/OFL-Nunito.txt) ve [Godot lisansları](assets/LICENSE-Godot.txt)
