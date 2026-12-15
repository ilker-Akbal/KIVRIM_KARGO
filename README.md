# KIVRIM KARGO

Godot 4.7.2 · Faz 2 · v0.2.0 · 54 bölüm · Türkçe ve İngilizce

Windows'ta [ZIP'i](build/KivrimKargo-Windows-x64-0.2.0.zip) bir klasöre çıkarın ve `KivrimKargo.exe` dosyasını çalıştırın. `KivrimKargo.pck` aynı klasörde kalmalı. Android için [debug APK](build/android/KivrimKargo-debug.apk) hazır. Paketler yerel `build/` klasöründedir ve Git'e eklenmez.

Sarı eklemi seçin, ardından dönüş yönüne dokunun. Kilitli paket sabit kalır. Sonraki paketlerin hepsi birlikte yükselip döner. Yalnızca iniş hücreleri sayılır. Bütün paketleri yeşil çerçeveye yerleştirin. Yıldız varsa son paket o yuvada olmalı.

**37. bölümden itibaren** bazı yıldızların yanında düz bir ok var. Sondan bir önceki paketi okun bulunduğu hücreye, son paketi yıldıza yerleştirin. Ok, son bağlantının yönünü gösterir. Yıldızlı paketin hareket ederken izlediği yol serbesttir.

Uzun zincirlerde tahtanın altındaki numaralardan da eklem seçebilirsiniz. Mavi önizleme solu, mercan rengi sağı gösterir. Ücretsiz **İpucu** mevcut düzende çözüme giden bir hamleyi vurgular. Hamleyi yapmak için yön düğmesine basın.

Windows'ta **1–7** eklem seçer, **← / →** döndürür, **H** ipucu gösterir, **Z** geri alır, **R** baştan başlatır. **Esc** önceki ekrana döner.

## Eski kayıtlar

v0.1.0 ilerlemesi aynı `user://profile.json` dosyasından okunur. 16. bölümü tamamladıysanız 17 açılır. Tercihler ve rekorlar korunur. Kayıt biçimi sonraki kaydetmede v2 olur. Android'de mevcut kaydı tutmak için aynı imza anahtarıyla üretilmiş APK'yı mevcut kurulumun üzerine yükleyin.

## Geliştirme ve doğrulama

Bu klasördeki `project.godot` dosyasını Godot 4.7.2 ile açıp F5'e basın. PowerShell ile kurulum ve test için proje kökünde şu komutları çalıştırabilirsiniz.

```powershell
$gd = 'Godot_v4.7.2-stable_win64_console.exe'
& $gd --headless --path . --import
& $gd --headless --path . -s res://tests/core_tests.gd -- --legacy
& $gd --headless --path . -s res://tests/core_tests.gd
& $gd --headless --path . -s res://tests/profile_tests.gd
& $gd --headless --path . -s res://tests/ui_tests.gd
.\tools\package.ps1
```

Paketleme için motorun aynı sürümdeki dışa aktarma şablonları gerekiyor. Android için Godot'ta Android SDK, JDK ve debug imza anahtarı tanımlanmalı. Tek hedef seçmek için `-Target Windows` veya `-Target Android` kullanılabilir.

Tam çekirdek testi çözüm raporunu yeniden üretir. `--legacy` ilk 16 bölümün ölçümlerini eski sürümle karşılaştırır. Arayüz ve kayıt testleri geçici profiller kullanır. Bölüm JSON dosyalarında isteğe bağlı `entry` alanı yıldızdan sondan bir önceki pakete giden birim vektördür. Örneğin `[0,-1]` için yıldızın üst hücresi gerekir ve ekrandaki ok aşağı bakar.

Android emülatöründe donanım hızlandırma tercih edilir. Eski SwiftShader GLES sürücüsünde gölgelendirici bağlama hatası görülürse, geçici test emülatöründe yalnızca `com.kivrimkargo.game` için [ANGLE sürücüsünü seçme](https://chromium.googlesource.com/angle/angle/+/HEAD/doc/DevSetupAndroid.md#angle-for-a-single-opengl-es-app) yöntemi kullanıldı. Oyun cihazın sürücü ayarını değiştirmez.

- [Geliştirme raporu](docs/GELISTIRME_RAPORU.md)
- [Bölüm çözümleri ve arama sonuçları](docs/COZUM_RAPORU.md)
- [Nunito yazı tipi lisansı](assets/OFL-Nunito.txt) ve [Godot lisansları](assets/LICENSE-Godot.txt)
