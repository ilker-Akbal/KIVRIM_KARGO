# KIVRIM KARGO · Android performansı · v0.4.0

**Ana oyun hedefi karşılanmadı.** Donanım hızlandırmalı emülatörde B–E kareleri birlikte ele alındı. 58 FPS eşiği v0.4.0'ın ilk ölçümünde geçildi, tekrarda geçilemedi. p95 her iki koşuda da 20 ms üzerinde kaldı.

| Ölçüm | Kare | FPS | p95 (ms) | p99 (ms) |
|---|---:|---:|---:|---:|
| [v0.3.0](olcum-030.json) | 258 | 2,18 | 1.547,81 | 1.923,53 |
| [İlk iyileştirme](olcum-ara.json) | 720 | 50,56 | 34,03 | 51,66 |
| [v0.4.0](olcum-040.json) | 720 | 58,51 | 24,45 | 39,03 |
| [Aynı APK yeniden başlatıldığında](olcum-040-tekrar.json) | 720 | 57,50 | 25,81 | 42,05 |

## Yöntem

Windows, WHPX, Pixel 8 AVD, Android 16 / API 36 x86_64, 4 sanal çekirdek, 4 GB RAM, 720×1280 ve 320 dpi. Godot 4.7.2 `ed1daf0bf`, Compatibility, OpenGL ES 3.1, `-gpu host`, NVIDIA GeForce RTX 3050 Laptop 6 GB, Android Emulator OpenGL ES Translator, sürücü 617.42. İki sürümde de aynı [ölçüm kodu](../tools/benchmark.gd) ve ayrı Android debug test paketi kullanıldı. v0.3.0 kaynağı `9cf73c0`. İlk açılıştaki Android tam ekran onay penceresinin bulunduğu ön deneme hariç tutuldu.

Süreler ardışık `RenderingServer.frame_post_draw` sinyalleri arasındaki ölçülen mikrosaniye değerlerinden hesaplandı. Her sahnede ilk altı kare atlandı. Hedef 180 örnek. 18 saniyeyi geçen sahnelerde en az 40 örnek tutuldu. J için sabit 120 kare kullanıldı. Bir piksellik işaret bekleme anlarında da kare gönderimini sağladı. FPS = kare sayısı / toplam saniye. Medyan orta değer, p95 ve p99 sıralı örneklerde yukarı yuvarlanan yüzde sıralarıdır.

B ve C'de altı karede bir eklem seçildi. D'de geçerli dönüş ve geri alma tekrarlandı. E ve H her karede yeniden çizilen yük testleridir. Oyunda bu ekranlar durağanken sürekli çizilmez. F rota listesi ile bölüm sayfası arasında, G üç karede bir kartlar arasında geçiş yapar. I dokuzuncu teslimatı kayıt ve kartla yeniden oynatır. J altı kare arayla 089–108'i yükler.


## Senaryolar

Oklar v0.3.0'dan v0.4.0'ın ilk ölçümüne geçişi gösterir. Süreler ms cinsindendir. Son üç sütun yalnızca v0.4.0'a aittir. Çizgi ölçüm yapılmadığını gösterir.

| Senaryo | Kareler | FPS | Medyan | p95 | p99 | Giriş p95 | Ana iş parçacığı¹ | >50 ms kare |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| A · Ana menü | 40 → 180 | 1,39 → 49,17 | 630,42 → 17,10 | 1377,94 → 40,96 | 1598,50 → 47,87 | – | 0,07 | 1 |
| B · 001 · kısa zincir | 117 → 180 | 6,49 → 58,63 | 36,38 → 16,70 | 661,13 → 20,07 | 1570,15 → 45,41 | 3,42 | 0,07 | 0 |
| C · 054 · uzun zincir | 61 → 180 | 3,26 → 57,69 | 72,58 → 16,96 | 1667,63 → 25,38 | 2004,71 → 44,80 | 15,74 | 0,07 | 0 |
| D · 054 · kıvrılma | 40 → 180 | 0,99 → 58,26 | 961,14 → 16,88 | 1563,80 → 20,09 | 1796,31 → 44,37 | – | 1,29 | 1 |
| E · 054 · iki önizleme | 40 → 180 | 0,97 → 59,49 | 904,85 → 16,59 | 1593,97 → 25,07 | 2813,06 → 30,69 | – | 1,43 | 0 |
| F · Rota geçişi | 43 → 180 | 2,34 → 58,80 | 109,16 → 16,36 | 2804,37 → 26,45 | 3457,65 → 38,21 | 16,08 | 0,06 | 0 |
| G · Albüm geçişi | 55 → 180 | 2,89 → 59,02 | 63,58 → 16,59 | 1365,46 → 24,19 | 1874,56 → 34,16 | 11,22 | 1,01 | 0 |
| H · İstasyon 6 · tam | 40 → 180 | 0,88 → 58,82 | 1058,31 → 16,70 | 1883,50 → 26,53 | 2256,60 → 39,09 | – | 1,41 | 0 |
| I · 009 · ödül | 40 → 180 | 0,90 → 60,00 | 1001,62 → 16,70 | 2108,24 → 19,28 | 2482,56 → 31,78 | – | 1,02 | 0 |
| J · 20 bölüm | 120 → 120 | 3,63 → 56,87 | 73,69 → 17,03 | 1334,86 → 31,05 | 1627,40 → 37,75 | 14,90 | 0,07 | 1 |
| B–E · Ana oyun | 258 → 720 | 2,18 → 58,51 | 94,31 → 16,77 | 1547,81 → 24,45 | 1923,53 → 39,03 | – | – | 1 |

¹ Medyan süre, erken `_process` çağrısı ile `frame_pre_draw` arasını kapsar. Betik, güncelleme ve çizime hazırlığı içerir. Tüm CPU ve GPU yükü bu değerden çıkarılamaz. Giriş süresi, sentetik dokunmanın oyun penceresine iletilmesinden ilk `frame_post_draw` sinyaline kadardır. J satırında başlangıç olayı bölüm yükleme çağrısıdır. Android olay kuyruğu, gerçek parmak teması ve panelde pikselin görünmesi ölçülmedi.

## Darboğaz ve sonuç

- **Çizim.** v0.3.0'da D'nin medyan çizim hazırlığı 903,38 ms, çizim çağrısı 749,5 idi. Her çizimde yinelenen daire, yuvarlak kutu ve çizgi geometrisini ortak şekil atlası ve basit üçgenlerle değiştirdik. Yazı ölçüleri ve tahta sınırlarını önbelleğe aldık. İlk turda D 3,47 ms ve 138 çağrıya indi. Önizlemeler hâlâ 41,66 FPS verdi. İkinci turda küçük etiket, dikiş, şerit ve barkod çizimlerini birleştirip gereksiz yenilemeleri azalttık. D 1,29 ms ve 61 çağrı, E 63 çağrı oldu. Küçük okların kenarları için atlasın küçültülmüş çözünürlükleri kullanıldı.
- **Kıvrılma ve takılmalar.** D tekrarda 58,97 FPS ve 20,48 ms p95 verdi. İki ölçümde de kıvrılma FPS hedefini geçti, p95 hedefini kaçırdı. B–E'de 50 ms'yi aşan 1 ve 6 kare görüldü. En uzunları 62,14 ve 76,43 ms. Tekrarda özellikle C ve E zorlandı. 1.440 kare birleştirildiğinde 57,999 FPS ve 25,026 ms p95 elde edildi. Yuvarlama ile başarı sayılmadı.
- **Geçişler.** Son ölçümlerde rota açma ve dönüş için giriş p95'i 16,08 ve 22,06 ms, kart geçişi için 11,22 ve 4,97 ms. J'de 20 bölümün eşzamanlı yükleme medyanı 0,44 ms'den 0,38 ms'ye indi. Hızlı girişte çift hamle regresyon testi geçti. Menünün algılanan gecikmesi ve görünür takılmalar için insan değerlendirmesi **NOT TESTED**.
- **Açılış.** Motor zaman sayacından ilk çizim sonuna 5.685,69 → 3.910,95 ms, tekrarda 2.942,71 ms. İşletim sisteminin süreci başlatması hariçtir. Sesleri açılışta sentezlemek yerine hazır bankaya aldık. Ayrı Windows headless testinde ses hizmetinin yükleme ve kurulum medyanı 117,75 → 21,84 ms oldu. Android'de donanım sürücüsü bazı açılışlarda önbellekteki gölgelendiriciyi yeniden derledi. Oyun açıldı.
- **Bellek.** A'dan J'ye Godot statik belleği eski sürümde 34,85 → 43,33 MiB, son sürümde 34,89 → 42,74 MiB, tekrarda 34,89 → 43,24 MiB. Koşu sonundaki Android `dumpsys meminfo` toplam PSS değerleri 175.344 → 173.984 KiB. Uzun süreli sızıntı testi yapılmadı.

Başlangıç ölçümündeki ağır yavaşlama, özellikle yeniden çizim isteyen karelerde görüldü. Bazı sahneler az sayıda örnekle bitti. Emülatörün yükü, diğer işlemler ve önbelleğin durumu değişebildiğinden farkın tümünü tek bir optimizasyona bağlayamayız. Bu ölçümler telefon performansını göstermez.
## SwiftShader · ayrı uyumluluk testi

Doğrudan GLES 3.0, SwiftShader 4.0.0.1 yolunda `GL_MAX_FRAGMENT_UNIFORM_VECTORS (261)` tekrarlandı. [Boş Control](swiftshader-bos.txt) sahnesi, oyun kodu veya oyun çizimi olmadan da `SceneShaderGLES3` bağlama hatası verdi. [Ara sürümdeki oyunlu test](swiftshader-oyun.txt) ayrıca `CanvasShaderGLES3` hatası verdi. Bu bulgu sorunu Godot'un dahili [GLES sahne gölgelendiricisi](https://github.com/godotengine/godot/blob/4.7-stable/drivers/gles3/shaders/scene.glsl) ile sürücü arasındaki etkileşime kadar daraltıyor. Motor ve sürücü arasında tek başına hangisinin sorumlu olduğunu kanıtlamıyor. Güvenli bir proje ayarı bulunmadı.

Doğrudan yol **FAIL**. Geçici emülatörde yalnız test paketine ANGLE seçilince Godot, GLES 3.1 ve Vulkan SwiftShader aygıtıyla açıldı. Sistem arayüzünde bekleme pencereleri de görüldü. Ayarlar geri alındı. Bu deneme FPS tablosuna katılmadı. Fiziksel telefon **NOT TESTED**.

## Yeniden ölçüm

`tools/lab.ps1 -Mode benchmark` test sahnesiyle APK üretir. Sahne ve paket adını derleme sırasında değiştirip çıkışta özgün ayarları geri yükler. Aynı anda başka bir dışa aktarım başlatmayın. `-Mode empty` yalnız bir boş Control açar, `-Mode gallery` ise oyun ekranlarını test paketinin `files/shots` klasörüne kaydeder. Üçü de dağıtım paketinden ayrıdır.

```powershell
.\tools\lab.ps1 -Mode benchmark
$serial = 'emulator-5580'  # Kendi test emülatörünüzün seri numarası
$pkg = 'com.kivrimkargo.lab.benchmark'
adb -s $serial install -r -t --no-streaming build/scratch/phase4/benchmark-0.4.0.apk
adb -s $serial shell am start -W -n "$pkg/com.godot.game.GodotAppLauncher"
# Logcat'te KKLAB DONE görüldüğünde
adb -s $serial shell run-as $pkg cat files/performance.json | Set-Content -Encoding utf8 build/scratch/phase4/olcum.json
python tools/stats.py build/scratch/phase4/olcum.json
python tools/stats.py docs/olcum-030.json docs/olcum-040.json
```
