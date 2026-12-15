# KIVRIM KARGO

Godot 4.7.2 · Faz 1 · v0.1.0

Windows'ta [ZIP'i](build/KivrimKargo-Windows-x64-0.1.0.zip) bir klasöre çıkarın ve `KivrimKargo.exe` dosyasını çalıştırın. `KivrimKargo.pck` aynı klasörde kalmalı. Android için [debug APK](build/android/KivrimKargo-debug.apk) hazır. Paketler yerel `build/` klasöründedir ve Git'e eklenmez.

Sarı eklemi seçin, ardından dönüş yönüne dokunun. Kilitli paket sabit kalır. Sonraki paketlerin hepsi birlikte yükselip döner. Yalnızca iniş hücreleri sayılır. Bütün paketleri yeşil çerçeveye yerleştirin. Yıldız varsa son paket o yuvada olmalı.

Windows'ta fareye ek olarak **1–5** eklem seçer, **← / →** döndürür, **Z** geri alır, **R** baştan başlatır. **Esc** önceki ekrana döner.

## Geliştirme ve doğrulama

Bu klasördeki `project.godot` dosyasını Godot 4.7.2 ile açıp F5'e basın. PowerShell ile kurulum ve test için proje kökünde şu komutları çalıştırabilirsiniz.

```powershell
$gd = 'Godot_v4.7.2-stable_win64_console.exe'
& $gd --headless --path . --import
& $gd --headless --path . -s res://tests/core_tests.gd
& $gd --headless --path . -s res://tests/profile_tests.gd
& $gd --headless --path . -s res://tests/ui_tests.gd
.\tools\package.ps1
```

Paketleme için motorun aynı sürümdeki dışa aktarma şablonları gerekiyor. Android için Godot'ta Android SDK, JDK ve debug imza anahtarı tanımlanmalı. Tek hedef seçmek için `-Target Windows` veya `-Target Android` kullanılabilir.

- [Geliştirme raporu](docs/GELISTIRME_RAPORU.md)
- [Bölüm çözümleri ve arama sonuçları](docs/COZUM_RAPORU.md)
- [Nunito yazı tipi lisansı](assets/OFL-Nunito.txt) ve [Godot lisansları](assets/LICENSE-Godot.txt)
