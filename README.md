# KIVRIM KARGO

Godot 4.7.2 · Faz 4 · v0.4.0 · 108 bölüm · 12 posta rotası · Türkçe ve İngilizce

Windows'ta [ZIP'i](build/KivrimKargo-Windows-x64-0.4.0.zip) bir klasöre çıkarın ve `KivrimKargo.exe` dosyasını çalıştırın. `KivrimKargo.pck` aynı klasörde kalmalı. Android için [debug APK](build/android/KivrimKargo-debug.apk) hazır. Paketler yerel `build/` klasöründedir ve Git'e eklenmez.

**Devam Et** ile sıradaki teslimatı açın. Önceki bir bulmacaya dönmek için **Posta Rotaları** ekranından rotayı ve bölüm numarasını seçin. Her rota art arda gelen dokuz bölümden oluşur. Rota içindeki sayıların altındaki değerler en iyi hamle sayılarınızı gösterir.

Sarı eklemi seçin, ardından dönüş yönüne dokunun. Kilitli paket sabit kalır. Sonraki paketlerin hepsi birlikte yükselip döner. Yalnızca iniş hücreleri sayılır. Bütün paketleri yeşil çerçeveye yerleştirin. Yıldız varsa son paket o yuvada olmalı.

**37. bölümden itibaren** bazı yıldızların yanında düz bir ok var. Sondan bir önceki paketi okun bulunduğu hücreye, son paketi yıldıza yerleştirin. Ok, son bağlantının yönünü gösterir. Yıldızlı paketin hareket ederken izlediği yol serbesttir.

Uzun zincirlerde tahtanın altındaki numaralardan da eklem seçebilirsiniz. Hareket edecek zincir kalın çerçeveyle vurgulanır. Sola kıvrılan oklar kare, sağa kıvrılan oklar yuvarlak işaretin içindedir. Çarpı geçersiz inişi gösterir. Taşmada sınır çizgisine bakın. Ücretsiz **İpucu** mevcut düzende çözüme giden bir hamleyi vurgular. Hamleyi yapmak için yön düğmesine basın.

Windows'ta **1–7** eklem seçer, **← / →** döndürür, **H** ipucu gösterir, **Z** geri alır, **R** baştan başlatır. **Esc** önceki ekrana döner. **Tab / Shift+Tab** veya **↑ / ↓** odağı taşır. **Enter** veya **Boşluk** seçer ve teslimat animasyonunu atlar. Bölüm listesi, istasyonlar ve albümde **← / →** sayfayı değiştirir.

## Ayarlar

Türkçe veya İngilizceyi seçebilirsiniz. Normal, büyük ve çok büyük metin seçenekleri var. Uzun satırlar kullanılabilir alana sığdırılır. Yüksek kontrast çerçeveleri ve yön işaretlerini belirginleştirir. Animasyonları kapatınca paketler doğrudan iniş konumuna geçer. İpucu, önizleme ve hata açıklamaları ses kapalıyken de çalışır.

Ana ses ve efekt düzeylerini ayrı ayrı değiştirebilirsiniz. Ses anahtarı iki değeri de koruyarak oyunu sessize alır. [12 özgün efektin üreticisi](tools/generate_audio.gd) tonları ve kâğıt sesini matematiksel olarak üretir. [Ses kaynağı](assets/postal_sounds.res) oyunla birlikte gelir. Harici ses örneği veya müzik kullanılmadı. Sesler ve [arayüz simgeleri](assets/stencils.svg) bu oyun için hazırlandı. Harici lisanslar sayfanın sonunda.

## Teslimat, pul ve kartlar

Bir bölümü ilk kez tamamladığınızda bir posta pulu kazanırsınız. Tekrar oynayarak rekorunuzu iyileştirebilirsiniz. Dokuzuncu teslimatla rota kartınız otomatik olarak **Teslimat Albümü**'ne eklenir ve sıradaki rota açılır. Sonuç animasyonunu **Atla** ile geçebilirsiniz. Ödüller kazandıran hamlede kaydedilir.

Her rota çifti bir istasyon açar. **İstasyonlar** ekranında sonraki aşamayı önizleyebilirsiniz. Posta kutusu ve çiçekler 3 pul, tente ve paket standı 6 pul, flamalar ve aydınlatma 9 pul tutar. Altı istasyonun tüm aşamaları için gereken 108 pulu 108 teslimatla kazanabilirsiniz. Dekorasyonlar oyun kurallarını etkilemez. Oyun çevrim dışı çalışır, reklam ve gerçek parayla satın alma içermez.

Albümde kart numarasına dokunabilir, oklarla veya yatay kaydırmayla ilerleyebilirsiniz. Kaydırma, istasyon ve bölüm sayfalarında da çalışır.

## Eski kayıtlar

v0.1.0, v0.2.0 ve v0.3.0 ilerlemesi aynı `user://profile.json` dosyasından okunur. Eski rekorlar ve tercihler korunur. 16 bölüm bitirdiyseniz 17. bölüm, 16 pul ve bir kart hazırdır. 54 bölüm bitirdiyseniz 55. bölüm, toplam 54 kazanılmış pul ve altı kart hazırdır. v0.3.0 istasyonları ve harcamaları korunur. Açılışta ödül dağıtımı tekrarlanmaz. Android'de mevcut kaydı tutmak için aynı imza anahtarıyla üretilmiş APK'yı eski kurulumun üzerine yükleyin.

[Kayıt kodu](scripts/services/profile.gd) dosyanın özgün sürümüne ait alanları, bölüm sırasını ve SHA-256 özetini doğrular. v4 biçimi bir sonraki başarılı kaydetmede yazılır. Kazanılan pul ve kartlar tamamlanan bölümlerden, harcamalar ise istasyon aşamalarından hesaplanır. Kayıt önce geçici dosyaya yazılır ve okunarak denetlenir. Ana dosya değiştirildikten sonra `.bak` kopyası yenilenir. Ana dosya okunamazsa yedek denenir. İki kopya da geçersizse oyun boş profille açılır. Yazma hatasında yeni teslimat bellekte tutulur, başarısız istasyon harcaması ise işlenmez.

## Geliştirme ve doğrulama

Bu klasördeki `project.godot` dosyasını Godot 4.7.2 ile açıp F5'e basın. PowerShell ile kurulum ve test için proje kökünde şu komutları çalıştırabilirsiniz.

```powershell
$gd = 'Godot_v4.7.2-stable_win64_console.exe'
& $gd --headless --path . --import
& $gd --headless --path . -s res://tests/core_tests.gd -- --legacy
& $gd --headless --path . -s res://tests/core_tests.gd -- --v2
& $gd --headless --path . -s res://tests/core_tests.gd
& $gd --headless --path . -s res://tests/profile_tests.gd
& $gd --headless --path . -s res://tests/art_tests.gd
& $gd --headless --path . -s res://tests/motion_tests.gd
& $gd --headless --fixed-fps 60 --path . -s res://tests/accessibility_tests.gd
& $gd --headless --fixed-fps 60 --path . -s res://tests/ui_tests.gd
.\tools\package.ps1
```

Paketleme için motorun aynı sürümdeki dışa aktarma şablonları gerekiyor. Android için Godot'ta Android SDK, JDK ve debug imza anahtarı tanımlanmalı. Tek hedef seçmek için `-Target Windows` veya `-Target Android` kullanılabilir.

Tam çekirdek testi 108 bölümün verilerini, en kısa yolları, tüm durum geçişlerini ve örnek ipuçlarını [ilk 54 bölüm](tests/fixtures/levels_v2.tsv) ve [sonraki 54 bölüm](tests/fixtures/levels_v3.tsv) için saklanan referanslarla karşılaştırır ve çözüm raporunu yeniden üretir. `--legacy` ilk 16 bölümü, `--v2` ilk 54 bölümü çalıştırır. Tam test bu regresyon kontrollerini de içerir. Çizim testi, istasyon aşamaları ve kartlardaki şekillerin renklerden bağımsız geometrisini denetler. Arayüz ve kayıt testleri geçici profiller kullanır. Bölüm JSON dosyalarında isteğe bağlı `entry` alanı yıldızdan sondan bir önceki pakete giden birim vektördür. Örneğin `[0,-1]` için yıldızın üst hücresi gerekir ve ekrandaki ok aşağı bakar.

Android emülatöründe donanım hızlandırma tercih edilir. Doğrudan SwiftShader GLES 3.0 sürücüsünde boş sahnede de `GL_MAX_FRAGMENT_UNIFORM_VECTORS (261)` hatası görüldü. Geçici emülatörde [ANGLE sürücüsü](https://chromium.googlesource.com/angle/angle/+/HEAD/doc/DevSetupAndroid.md#angle-for-a-single-opengl-es-app) yalnızca test paketi için seçildi. Denemeden sonra ayar geri alındı. Oyun cihazın sürücü ayarını değiştirmez.

- [Performans raporu ve yeniden ölçüm](docs/PERFORMANS_RAPORU.md)
- [Oyuncu test planı](docs/OYUNCU_TEST_PLANI.md)
- [Geliştirme raporu](docs/GELISTIRME_RAPORU.md)
- [Bölüm çözümleri ve arama sonuçları](docs/COZUM_RAPORU.md)
- [Nunito yazı tipi lisansı](assets/OFL-Nunito.txt) ve [Godot lisansları](assets/LICENSE-Godot.txt)
