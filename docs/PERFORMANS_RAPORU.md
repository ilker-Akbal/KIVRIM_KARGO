# KIVRIM KARGO · Faz 5 · Android performansı

**Sonuç · PARTIAL.** Ana oynanıştaki ortalama 58 FPS ve p95 en fazla 20 ms şartlarını bütün tekrarlarda birlikte sağlayamadık. Emülatörün sonuçları gerçek telefon için başarı ölçütü değildir. 720×1280’de üç soğuk turun ikisi iki eşiği de geçti. Üç sıcak turun tamamı hedefin altında kaldı. Fiziksel Android cihaz **NOT TESTED**.

## Ölçüm ortamı

15 Aralık 2026, Windows ve WHPX, Pixel 8 AVD, Android 16 / API 36 x86_64, 4 vCPU ve 4 GB RAM. Godot 4.7.2 `ed1daf0bf`, Compatibility, OpenGL ES 3.1. Donanım yolu `-gpu host`, Android Emulator OpenGL ES Translator, NVIDIA GeForce RTX 3050 Laptop 6 GB, 617.42. Ana seri 720×1280 / 320 dpi. Yüksek çözünürlükler 480 dpi ve her boyutta birer çift ölçüm. Doğrudan SwiftShader ve ANGLE kullanılmadı.

Raporlanan her sürüm kendi sabit, imzalı test APK’sıyla çalıştırıldı. v0.4.0 ölçümleri arşivlenen Faz 4 paketiyle alındı. v0.3.0 ve v0.4.0 paketlerinin SHA-256 özetleri sırasıyla `03b3383cc569f17512a0e4d0762d49f49376eedee79a36f68855df2602c9c9cb` ve `0fd3d606df05a178cfbc00d8b8a3388b5029341f177a2ebfe3a5942c71a62aa9` idi. v0.5.0 ölçüm paketinin SHA-256 özeti `e56b045523d7907240c05a6e85ce449f82aa6baab60c69c7a96e26c0cff6e274`. Android ilk tam ekran onayı dışarıda tutuldu. Dağıtım APK’sının ana sahnesi ve uygulama kimliği farklıdır.

**Soğuk** uygulama süreci durdurulduktan sonra başlatılan ilk turdur. Dosya ve sürücü önbellekleri temizlenmedi. **Sıcak** aynı süreçte, aynı sahnelerle ikinci turdur. v0.4.0'ın test aracı yalnız ilk turu kaydetti. İlk v0.5.0 denemelerinde J sayacı ikinci turda sıfırlanmadığından sonuçlar ayrıldı. Sayaç düzeltildi, her turdaki 20 yükleme doğrulandı ve aşağıdaki v0.5.0 serisi baştan alındı.

## Ana oyun · B–E

✓ işareti iki eşiğin birlikte geçildiğini gösterir. Her satır tek bir turdaki kareleri kullanır. FPS, kare sayısı / toplam saniye. Süreler ms, medyan ortadaki iki değerin ortalaması veya orta değer. p95 ve p99 sıralı gerçek aralıklarda yukarı yuvarlanan sıralardır. >33 ve >50 sütunları kare sayısıdır. Son sütun iki hedeften en az birini kaçıran oyun senaryolarını gösterir.

| Sürüm ve tur | Kare | FPS | Medyan | p95 | p99 | >33 | >50 | En uzun | Hedefi kaçıran |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---|
| 0.3.0 · tekrar | 449 | 6,54 | 29,33 | 630,96 | 902,10 | 211 | 176 | 1395,04 | B, C, D, E |
| 0.4.0 · 1 soğuk | 720 | 59,71 | 16,57 | 23,61 | 31,21 | 3 | 0 | 39,15 | B, C, D, E |
| 0.4.0 · 2 soğuk | 720 | 59,47 | 16,60 | 20,78 | 25,81 | 4 | 1 | 51,97 | C, D, E |
| 0.4.0 · 3 soğuk | 720 | 59,25 | 16,60 | 22,09 | 29,50 | 4 | 0 | 46,56 | C, D, E |
| 0.5.0 · 1 soğuk ✓ | 720 | 59,72 | 16,68 | 19,37 | 20,64 | 1 | 1 | 75,53 | – |
| 0.5.0 · 1 sıcak | 720 | 57,52 | 16,71 | 21,58 | 44,39 | 11 | 3 | 123,62 | B, C, E |
| 0.5.0 · 2 soğuk ✓ | 720 | 58,94 | 16,68 | 19,24 | 27,71 | 5 | 2 | 90,37 | – |
| 0.5.0 · 2 sıcak | 720 | 56,12 | 16,69 | 26,73 | 49,46 | 18 | 7 | 135,65 | B, C, D, E |
| 0.5.0 · 3 soğuk | 720 | 44,88 | 18,33 | 41,69 | 89,17 | 101 | 20 | 135,69 | B, C, D, E |
| 0.5.0 · 3 sıcak | 720 | 47,26 | 17,67 | 44,11 | 53,29 | 113 | 10 | 76,17 | B, C, D, E |
| 0.5.0 · 1080×1920 soğuk | 720 | 34,91 | 32,52 | 48,29 | 72,04 | 336 | 24 | 158,18 | B, C, D, E |
| 0.5.0 · 1080×1920 sıcak | 720 | 32,35 | 32,76 | 53,07 | 103,28 | 348 | 49 | 202,30 | B, C, D, E |
| 0.5.0 · 1080×2400 soğuk | 720 | 40,44 | 24,08 | 48,61 | 67,28 | 215 | 25 | 103,57 | B, C, D, E |
| 0.5.0 · 1080×2400 sıcak | 720 | 40,92 | 27,09 | 49,04 | 61,89 | 213 | 29 | 82,26 | B, C, D, E |

## Ölçülen darboğazlar

**Yüksek çözünürlük.** 1080×1920 ve 1080×2400'de hiçbir tur iki eşiği geçmedi. Tek piksellik K kontrolünde de p95, 35,38–56,08 ms arasındaydı. Boyut başına tek çift olduğundan iki çözünürlüğü performansa göre sıralamak güvenilir olmaz.

**Eski uç değer.** [v0.3.0'daki 2,18 FPS](olcum-030.json) aynı test APK’sıyla 6,54 FPS olarak tekrar ölçüldü. Mutlak değer tekrarlanmadı. Yavaşlık özellikle dönüş ve önizlemede sürdü. D'de 743 çizim çağrısı ve 419,03 ms medyan hazırlık, E'de 796 çağrı ve 226,11 ms hazırlık görüldü. Karşılaştırma için v0.4.0'ın üç yeni turu esas alındı.

**054 ve çizim.** Tahta ve yön düğmeleri aynı dönüşü iki kez hesaplıyordu. [Tahta](../scripts/ui/board.gd) seçili eklemin iki yönünü aynı değişmez konumdan bir kez hesaplıyor. Hücreler, eklem, bölüm veya ölçü değişince önbellek yenileniyor. Sabit taş konumları ve türleri yerleşimde hesaplanıyor. Eklem numaraları ve [seçim düğmeleri](../scripts/ui/play_view.gd) artık yazı ve şekil dokuları arasında her adımda geçiş yapmıyor. [İpucu satırları](../scripts/ui/ink.gd) metin, kullanılabilir alan ve yazı biçimi aynı kaldıkça yeniden bölünmüyor. 054'te çakışma çarpısı, etiketten ve yön işaretinden ayrıldı. [Yüksek kontrast örneği](ekranlar/v5/preview-054-xl.png)

**Üç tekrar.** Üçüncü soğuk turda C–E'nin çizim çağrıları diğer turlara çok yakınken D'nin p95'i 46,67 ms oldu. Aynı turda K yalnız 38,92 FPS ve 51,38 ms p95 üretti. Bu durum kare zamanlamasını oyun dışında da etkileyen bir sorun olduğunu gösteriyor. K'deki sapma tek başına oyun takılmalarının nedenini açıklamıyor. İlk sıcak turda örneğin K 19,20 ms p95 iken E 28,10 ms p95 ve 123,62 ms en uzun kare verdi.

| Medyan çizim çağrısı | v0.4.0 · soğuk 1 | v0.5.0 · soğuk 1 |
|---|---:|---:|
| C · 054 seçim | 67 | 46 |
| D · 054 dönüş | 61 | 42,5 |
| E · Önizleme | 63 | 41 |
| F · Rotalar | 183,5 | 163,5 |
| G · Kart geçişi | 87,5 | 65,5 |
| J · Bölüm yükleme | 55 | 33 |

İlk soğuk turda D'nin medyan hazırlık süresi 1,63 → 0,74 ms, E'ninki 1,53 → 0,90 ms oldu. Sonraki turlarda aynı kazanç sabit kalmadı. Rota ekranı artık sayfa başına dokuz çizim gösteriyor, albüm on sekiz seçim düğmesi sunuyor. Kart numaralarının toplu çizilmesi doku geçişlerini azalttı. Eski ve yeni menü yükleri bu yüzden bire bir aynı değildir.

**Kaynaklar.** Ölçülen v0.5.0 senaryolarının sonunda sahne ağacı sekiz düğümde kaldı. Art arda 20 bölüm yüklemede oyun sahnesi yeniden kurulmadı. Süreç başlatılırken donanım sürücüsünde önbellek uyarısı ve yeniden derleme görüldü. Bağlama hatası oluşmadı. Derleme maliyeti ve GPU kuyruk süresi ayrı bir zamanlayıcıyla ölçülmedi. Ölçümler emülatörün ve ana bilgisayardaki diğer işlerin zamanlamasından etkilenebilir.

## Açılış, bellek ve geçişler

İlk çizim ve gecikmeler ms. A ve J sütunları Godot statik belleğini MiB cinsinden gösterir. Android PSS birim olarak KiB kullanır ve v5’te yalnız ikinci turun ardından ölçüldü. F ve G girişten çizime p95, J yükleme çağrısının medyanı ve başlangıçtan çizime p95. K yalnız işaret çizen kontrolün p95’i. Çizgi o satırda ölçüm olmadığını gösterir.

| Koşu | İlk çizim | A | J | PSS | F | G | J yükleme | J çizim | K |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| v4 · 1 | 3646,51 | 34,89 | 43,74 | 165723 | 16,78 | 15,77 | 0,62 | 23,59 | – |
| v4 · 2 | 2954,6 | 34,89 | 43,24 | 165929 | 17,17 | 8,03 | 0,43 | 7,41 | – |
| v4 · 3 | 3187,55 | 34,89 | 43,24 | 166742 | 13,56 | 24,73 | 0,43 | 17,41 | – |
| v5 · 1 | 2430,87 | 35,04 | 43,24 | – | 10,92 | 4,86 | 0,28 | 3,71 | 19,58 |
| v5 · 1 sıcak | – | 43,09 | 43,26 | 169683 | 12,13 | 4,53 | 0,39 | 3,70 | 19,20 |
| v5 · 2 | 2977,44 | 35,04 | 43,24 | – | 19,82 | 5,61 | 0,44 | 13,38 | 19,00 |
| v5 · 2 sıcak | – | 43,09 | 43,76 | 169411 | 16,39 | 15,18 | 0,44 | 4,72 | 20,53 |
| v5 · 3 | 3376,09 | 35,04 | 42,74 | – | 20,88 | 23,59 | 0,50 | 25,96 | 51,38 |
| v5 · 3 sıcak | – | 42,59 | 42,76 | 168590 | 24,51 | 46,20 | 0,44 | 18,47 | 53,57 |
| 1080×1920 | 3528,83 | 39,05 | 68,82 | – | 33,07 | 28,09 | 0,45 | 25,59 | 56,08 |
| 1080×1920 sıcak | – | 68,67 | 69,85 | 196849 | 54,29 | 19,16 | 0,40 | 16,92 | 35,38 |
| 1080×2400 | 3122,95 | 39,05 | 69,57 | – | 21,39 | 19,61 | 0,39 | 19,17 | 50,02 |
| 1080×2400 sıcak | – | 69,43 | 69,60 | 196206 | 20,58 | 20,92 | 0,40 | 18,21 | 36,65 |

## Ölçüm yöntemi

[Senaryo bazında tüm ölçümler](olcum-050.tsv) dosyasında her turda kare sayısı, FPS, medyan, p95, p99, en uzun kare, 33 ve 50 ms üstü sayılar, işlem süreleri, çizim çağrıları, olay gecikmeleri, yükleme, bellek ve düğüm sayıları ayrı tutuluyor. Ham dosyalar yerel `build/scratch/phase5/` altında. Faz 4'te [ilk ölçümde](olcum-040.json) 58,51 FPS, p95 24,45 ms ve p99 39,03 ms kaydedildi. [Tekrarında](olcum-040-tekrar.json) 57,50 FPS, p95 25,81 ms ve p99 42,05 ms görüldü. Bu iki sonuç yukarıdaki yeni üç v0.4.0 koşusundan ayrı tutuldu.

- **A–E** ana menü, 001 ve 054'te altı karede bir eklem seçimi, 054'te dönüş ve geri alma, 054'te sabit iki yönlü önizlemeyi her karede yeniden çizme. Sonuncusu bilinçli yük testidir.
- **F–K** rota 7'ye giriş ve dönüş, ilk 12 kart arasında üç karede bir geçiş, tam geliştirilmiş 6. istasyonun her karede çizimi, 009'un ödülü ve kaydı, 089–108'in sırayla yüklenmesi. Ek K kontrolünde oyun arayüzü gizli kalır, yalnız bir piksel çizilir. K, ana ölçüme katılmaz.
- [Ölçüm kodu](../tools/benchmark.gd) ardışık `frame_post_draw` sinyalleri arasındaki mikrosaniyeleri toplar. İlk 6 kare atılır. Ardından 180 örnek, J'de 120 örnek alınır. 18 saniyeyi aşan eski sürüm sahnelerinde asgari 40 örnek sınırı vardır. Bir piksel işareti her karede çizim gönderimini sağlar.
- Ana iş parçacığı için erken `_process` ile `frame_pre_draw` arası kullanılır. Giriş gecikmesi sentetik dokunmanın oyun penceresine iletilmesinden çizim sonu sinyaline kadardır. J'de başlangıç anı bölüm açma çağrısıdır. Fiziksel dokunma, Android olay kuyruğu, paneldeki piksel değişimi ve GPU süresi bağımsız ölçülmedi.
- Açılış süresi motor sayacından ilk çizim sonuna kadardır. Statik bellek farkı sahnenin başı ve sonu arasındaki net değişimdir. Tahsis sayısı veya uzun dönem sızıntı testi olarak yorumlanamaz. PSS Android `dumpsys meminfo` çıktısından süreç sonunda alındı.


## SwiftShader ve ANGLE

Doğrudan SwiftShader 4.0.0.1 / GLES 3.0 yolu **FAIL**. Faz 4'te [çizimsiz boş Control](swiftshader-bos.txt) sahnesinde `SceneShaderGLES3`, [oyunda](swiftshader-oyun.txt) ayrıca `CanvasShaderGLES3` için `GL_MAX_FRAGMENT_UNIFORM_VECTORS (261)` hatası kaydedildi. Bu, sürücü ile motorun gölgelendiricisi arasındaki uyumsuzluğun oyuna özgü çizim olmadan da oluştuğunu gösterir. Güvenli bir proje düzeltmesi saptanmadı. Oyun sürücü tercihlerini değiştirmiyor. Faz 4'te uygulamaya özel geçici ANGLE yolunda oyun açıldı ve ayar geri alındı. Faz 5'te iki yazılım yolu yeniden ölçülmedi.

## Yeniden ölçüm

[Test APK’sı oluşturucu](../tools/lab.ps1) kısa süreyle giriş sahnesini ve paket adını değiştirir, çıkışta geri yükler. Aynı anda başka bir dışa aktarım başlatmayın. Godot 4.7.2, dışa aktarma şablonları, Android SDK, JDK, Python 3 ve PATH içinde ADB gerekir. Yalnızca test için ayrılmış bir emülatör kullanın. Tam ekran onayı varsa ilk denemede kapatın. Her seri için ayrı bir dosya öneki seçin.

```powershell
.\tools\lab.ps1 -Mode benchmark
$serial = 'emulator-5580'
adb -s $serial shell wm size 720x1280
adb -s $serial shell wm density 320
python -B tools/measure.py --serial $serial --prefix replay --runs 3
$files = Get-ChildItem build/scratch/phase5/replay*.json | Select-Object -ExpandProperty FullName
python -B tools/stats.py --tsv $files
```

[Ölçüm yardımcısı](../tools/measure.py) yalnızca `com.kivrimkargo.lab.benchmark` paketini kurar ve yeniden başlatır. [İstatistik betiği](../tools/stats.py) her dosyayı ayrı özetler. 1080×1920 ve 1080×2400 için boyut ve yoğunluğu ayrı ayrı ayarlayın. Geçici AVD kapatıldığında deneme ayarları kaybolur.
