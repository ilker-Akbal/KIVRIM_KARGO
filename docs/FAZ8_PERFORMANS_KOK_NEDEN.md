# Faz 8 · Android kare süresi incelemesi

**16 ve 30 Aralık 2026 · v0.7.0-rc2** · Fiziksel Android telefon bağlı değildi. **PHYSICAL ANDROID NOT TESTED**.

## Ne değişti?

| Karşılaştırma | Faz 6 · A | Faz 7 · B |
|---|---|---|
| Kaynak | `1d96730` · 0.6.0 (6) | `6d3b49b` · 0.7.0 (7) |
| [Eski kabul serileri](PERFORMANS_RAPORU.md) | Oyun 18/18, menü 18/18, stres 119/126 | Oyun 10/18, menü 1/18, stres 52/126 |
| Ölçüm APK’sı | `build/scratch/phase6/benchmark-0.6.0.apk` | `build/scratch/phase7/benchmark-0.7.0.apk` |
| SHA-256 | `cffd3c37071e56b4af64590aee350b42fe508f89ba36e1ed44d96993b6732ca9` | `56c64f6ccbf520ce25db5447d71cd558ee0db5e4d533bd3769ffb071c5640878` |

Her iki APK da arşivden alındı. [Rapor aracının](../tools/paired_report.py) `--history` seçeneği önceki 36 turun 396 senaryosunu ham aralıklardan tekrar hesapladı. Her bir satır tarihsel tabloyla eşleşti. K/Q kontrolü Faz 6’da 36/36, Faz 7’de 23/36. Eski emülatör günlüklerinde de aynı 37.1.11.0 sürümü, WHPX, gfxstream ve Play Store API 36 x86_64 görüntü yolu görülüyor. RC2 paketindeki Android kodu 8. Bu tablolar 8 kodlu son kullanıcı APK’sının kare ölçümü olarak yorumlanmamalı.

- `git diff 1d96730 6d3b49b` ile oyun betikleri, veriler, varlıklar, sahneler, referans kayıtlar ve [ölçüm sahnesi](../tools/benchmark.gd) aynı. İki commit’te de sahne betiği için Git nesnesi `93d0e7f1aeb48d3de29287143f58ec8873ab43c0`. Proje ayarlarında yalnız sürüm değişti. Dışa aktarım ayarları sürüm numaralarını güncelledi, `public/*` ve `.github/*` dosyalarını hariç tuttu. ABI, çözünürlük, çizim ve kare sınırı ayarlarında fark yok.
- İki Android laboratuvar APK’sı da Godot 4.7.2 debug şablonundan çıktı. Bu ön ayarda Gradle kapalı. Ayrı AAB yolunda her iki sürüm de Gradle 8.11.1 ve geçici AGP 8.10.1 kullanıyor. Şablonun AGP 8.6.1 değeri paketlemeden sonra geri yükleniyor. Release AAB ile bu debug ölçümlerinin maliyetleri eşit varsayılmıyor.
- [PCK karşılaştırması](../tools/payload_compare.py) dizini ve her girdinin bütünlüğünü okuyor. Windows’ta 219 girdinin 218’i aynı, `project.binary` içindeki sürüm değişiyor. Android laboratuvarında 223 girdinin 221’i aynı. Sürüm dışında yalnız geçici Lab sahnesinde 631. bayttan başlayan dört baytlık `node_ids` değeri farklı. Düğüm, betik ve özelliklerde başka fark yok. 13 DEX dosyası ve 6 yerel kütüphane iki APK’da bayt bayt eşleşti. Ortak derlenmiş betik SHA-256 değeri `17e9be75503894e0f710ebf23486d7b2e782e737e1e9ca892de366832fd94735`.
- Faz 6 → 7 arasında `lab.ps1` çalışma klasörünü, `measure.py` klasör ve sürüm varsayılanlarını değiştirmiş. `stats.py` sonradan eşik değerlendirme seçeneği eklemiş. Ölçüm döngüsü, sahne sırası ve süre hesabı aynı. RC2’de dış düzeneğe bağlantı kurtarma, kurulu APK kontrolü, süreç sonu tanı sayaçları ve [sıra denetimi](../tools/paired_benchmark.py) eklendi. Faz 6 ve 7’deki Windows arka plan yükünün aynısını yeniden kurmak mümkün olmadı.

## Deney düzeni ve sınırları

İki oturumda da aynı Pixel 8 AVD yapılandırması, Android 16 API 36 x86_64, `BE2A.250530.026.D1/13818094`, 4096 bayt sayfa, dört sanal CPU ve 4096 MiB RAM. Android Emulator 37.1.11.0, WHPX etkin, gfxstream, `-gpu host`, OpenGL ES 3.1 çeviricisi, GeForce RTX 3050 6GB Laptop, NVIDIA 617.42, `gl_compatibility`. Ekran 60 Hz. Penceresiz, anlık görüntüsüz, salt okunur oturum kullandım. Ses tercihi ve animasyonlar oyunda açık, emülatörün fiziksel ses çıktısı kapalıydı.

1. Sırayla 720×1280 / 320 dpi, 1080×1920 / 480 dpi ve 1080×2400 / 480 dpi. Her boyutta A₁ → B₂ → B₃ → A₄. Her adımda yalnız `com.kivrimkargo.lab.benchmark` durduruldu ve APK yeniden kuruldu. Tek seferde bir ölçüm çalıştı. Derlemeler ve ek tanılar bu serinin dışındaydı. Yeniden kurulumdan sonra üç saniye beklendi.
2. Her süreç kendi soğuk ve sıcak turunu üretti. Soğuk, yeni süreç demek. Disk, Android ve sürücü önbellekleri temizlenmedi. Sıcak tur aynı etkinlikte başladı. Her süreçte aynı test profiliyle 054’te dönüş, geri alma, bölüm geçişi dahil 11 oyun girdisi ve 9 menü girdisi doğrulandı. Aralık en az 570 ms. Hız düştüğünde N ve M aynı işlemler için daha az kare içerebiliyor.
3. Her tur `K N M B C D E F G J Q` sırasıyla çalıştı. K ve Q’da oyun gizli, yalnız bir piksel çiziliyor. B/C eklem değiştirme, D yoğun kıvrılma ve geri alma, E önizleme, F rota, G albüm ve J bölüm açılışı. B–E için 180’er, J için 120, K/F/G/Q için 60’ar kare. İlk altı kare atılıyor. Her senaryoda kabul sonucu ayrı. K ve Q süreleri oyun sürelerinden çıkarılmadı.
4. [Hesaplama](../tools/stats.py) ardışık `frame_post_draw` aralıklarını kullanıyor. FPS = 1.000.000 / ortalama µs. p95 ve p99 sıralı dizide yukarı yuvarlanan sırayı kullanıyor. PASS için yuvarlanmamış ortalama ≥58 FPS ve p95 ≤20 ms birlikte gerekli. >33 ve >50 ms sayıları iç içe. Ölçülen değer motor döngüsüne ait. Ekranın taraması ve GPU kuyruk süresi ölçülmedi.
5. [Kare tablosunda](olcum-rc2-ab.tsv) her satır tek senaryo ve tur. `process_ms` erken `_process` ile `frame_pre_draw` arası duvar süresi. `event_ms` girişten çizim sonuna kadar. `static_MiB` Godot sayacı. `startup_ms` ilk çizimdeki motor saati. [Süreç tablosundaki](olcum-rc2-host.tsv) `launch_ms` Android `am start -W` TotalTime değeridir. Biri diğerine eklenmez. `PSS_end_KiB` sıcak tur sonundaki Android bellek payı. İki TSV `run` sütunuyla eşleşir.
6. `schedstat` örneği turun sonunda hâlâ yaşayan iş parçacıklarını kapsıyor. CPU ve çalışmaya hazır bekleme milisaniye toplamları süreç ömrüne aittir. Aynı önekli adlarda en çok CPU kullanan gösterilir. Windows'ta psutil ile tüm çekirdeklerin ortalaması, emülatör süreç CPU sürelerinin mantıksal işlemci sayısına oranı ve yaklaşık kalan yük izlendi. Bu fark, hipervizörü ve tek tek uygulamaları kesin ayırmaz. Süreç adları kaydedilmedi. NVIDIA örnekleri makine genelinde yaklaşık saniyelik. Kısa zirveleri kaçırabilir. CPU sıcaklığı ölçülmedi.
7. Ölçümün kendisi yük oluşturuyor. APK özeti için süreç başladıktan 65 saniye sonra cihazda dosya okunuyor. Uzayan sıcak turlarda bu işlem ve günlük sorguları son sahnelerle örtüşebilir. Her iki dalda da aynı yöntem kullanıldı. Farkları okurken yükün zamana göre değiştiğini ve aynı süreçteki iki turun bağımsız olmadığını hesaba katmak gerekiyor.

### Oturumlar ve kesintiler

720 serisi bittikten sonra ADB bağlantısını yeniden kurmak gerekti. İlk 1080×1920 A denemesinde bağlantı bir kez daha koptu. İki kare dosyası kurtarıldı ama süreç sonu bellek, odak ve iş parçacığı doğrulaması yapılamadı. Bu yüzden o bağımsız deneme yerel `build/scratch/phase8/interrupted/` altında korundu. ADB sunucusu ayrı bağlantı noktasına taşındı. Aynı emülatör ve ekran özellikleri doğrulandı, 1080×1920 bloğu ilk A’dan tamamen tekrarlandı.

| Kesintili A · FPS / p95 ms | K | N | M | D | E | Q |
|---|---|---|---|---|---|---|
| Soğuk | 38,35 / 52,03 | 39,72 / 52,38 | 34,73 / 54,86 | 39,89 / 56,90 | 32,82 / 59,49 | 34,39 / 59,20 |
| Sıcak | 39,00 / 49,55 | 36,77 / 54,25 | 28,71 / 71,82 | 37,13 / 50,52 | 32,21 / 54,78 | 55,34 / 36,15 |

Bu yavaş iki tur eşlenmiş karşılaştırmaya girmedi. Aynı APK ve boyutta bağımsız bir yavaşlama örneği olarak dikkate alındı.

İlk iki blok 16 Aralık’ta tamamlandı. Aynı gün başlayan 1080×2400 A denemesi oturum kapanınca kesildi. Yalnız kısmi CPU/GPU örnekleri kaldı, hiçbir kare sonucu yok. 30 Aralık’ta Pixel 8 yeniden başlatıldı. Tam ekran onayı ve ilk kurulum dışarıda bırakıldı. Son boyutta dört sürecin tamamı aynı oturumda yeniden başlatıldı. İki oturumdaki sistem görüntüsü, çekirdek sayısı, sayfa boyutu, EGL, ekran hızı, GPU ve API alanları eşleştirildi. İkinci oturumda test dosyaları için çakışmayan yedek adları ve eski çıktıları ayıran ek kontrol kullanıldı. Bu ayrım çözünürlük ve tarih etkilerini birbirinden ayırmayı engeller. Bu yüzden A ile B yalnız **aynı ekran, tarih ve tur türü** içinde eşleştirildi.

## A/B sonucu

**PERFORMANCE PARTIAL · EMULATOR / HOST BOTTLENECK SUSPECTED.** 12 yeni süreç, 24 tur, 264 ayrı senaryo satırı ve 40.597 kare aralığı doğrulandı. Her sürüm altı bağımsız süreçle temsil ediliyor. Önceki 18 turluk kabul serisiyle bu karşılaştırmanın paydaları farklı.

| Geçen / toplam | A · Faz 6 | B · RC1 | A · medyan FPS / p95 ms | B · medyan FPS / p95 ms | p95 farkı B−A | B daha yavaş | Aynı sürümde mutlak fark |
|---|---:|---:|---:|---:|---:|---:|---:|
| N · oyun | 2/12 | 1/12 | 56,80 / 28,703 | 57,15 / 26,869 | −0,421 ms | 4/12 | 4,766 ms |
| M · menü | 2/12 | 2/12 | 54,08 / 31,766 | 54,96 / 31,529 | +1,571 ms | 8/12 | 9,002 ms |
| K · ilk piksel | 2/12 | 3/12 | 57,01 / 25,676 | 57,98 / 22,551 | −1,178 ms | 4/12 | 2,823 ms |
| Q · son piksel | 5/12 | 5/12 | 58,89 / 22,916 | 59,45 / 22,151 | −1,393 ms | 1/12 | 4,069 ms |
| D · kıvrılma | 1/12 | 3/12 | 56,83 / 29,633 | 57,11 / 30,044 | +1,052 ms | 7/12 | 7,745 ms |
| E · önizleme | 1/12 | 3/12 | 57,93 / 27,017 | 57,27 / 29,002 | −0,295 ms | 6/12 | 5,140 ms |
| B/C/D/E/F/G/J · alt testler | 17/84 | 20/84 | 57,70 / 26,056 | 57,31 / 27,704 | — | — | — |

Önce her senaryonun kendi FPS ve p95 değeri bulundu, sonra sütun medyanı alındı. B−A sütunu A₁ ile B₂, A₄ ile B₃ için ayrı ayrı hesaplanan farkların medyanı. Son sütun A₁–A₄ ve B₂–B₃ farklarının mutlak değerlerinin medyanı. Büyük ölçüde aynı sürecin soğuk ve sıcak sonuçlarına dayanan bu küçük örneklemle istatistiksel eşdeğerlik ileri sürülemez. Stres satırı yedi alt testin ayrı eşik kararlarını sayar. Tek bir birleştirilmiş kare dizisi kullanılmadı.

| Blok · sürüm | N /4 | M /4 | K+Q /8 | D /4 | E /4 | Stres /28 |
|---|---:|---:|---:|---:|---:|---:|
| 720×1280 · A | 0 | 0 | 1 | 0 | 0 | 1 |
| 720×1280 · B | 0 | 0 | 1 | 0 | 0 | 0 |
| 1080×1920 · A | 2 | 2 | 6 | 1 | 1 | 16 |
| 1080×1920 · B | 1 | 2 | 7 | 3 | 3 | 20 |
| 1080×2400 · A | 0 | 0 | 0 | 0 | 0 | 0 |
| 1080×2400 · B | 0 | 0 | 0 | 0 | 0 | 0 |

**Yük ve süreler.** Her satır aynı boyuttaki dört süreçte ölçülen en düşük ve yüksek değerleri gösterir. CPU ve diğer süreç yüzdeleri örnek süreleriyle ağırlıklandırılmış süreç ortalamalarıdır. GPU yüzdesi anlık örneklerin tepesidir. PSS, KiB’den MiB’ye çevrildi.

| Boyut | GLThread CPU sn | GLThread hazır bekleme sn | Windows CPU % | Diğer yük % | GPU tepe % | GPU en sıcak °C | PSS MiB | Android başlatma ms |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 720×1280 | 19,11–21,69 | 14,31–23,36 | 54,07–61,84 | 23,54–30,74 | 25 | 61 | 164,5–165,1 | 1392–2083 |
| 1080×1920 | 12,64–15,61 | 0,42–0,93 | 35,19–44,40 | 9,83–18,71 | 19 | 56 | 187,2–188,6 | 979–1348 |
| 1080×2400 | 27,61–31,16 | 16,42–57,07 | 21,79–27,65 | 7,93–10,85 | 15 | 56 | 184,9–185,4 | 2762–3681 |

Süreç sonlarında Android termal durumu 0, NVIDIA örneklerinde grafik frekansı 1492 MHz idi. 12 sürecin her birinde de shader önbelleği önce ve sonra 732 KiB ve bir yeniden derleme uyarısı görüldü. İlk motor çizimi 1843–6478 ms. Tepe çekirdek yükü son blokta %100’e ulaştı. Toplam Windows CPU yüzdesi düşükken de Android tarafında bekleme görüldü. Dolayısıyla başka bir uygulama, ısı, shader veya tek bir sürücü sorunu kesin neden olarak gösterilemez.

N’de tur medyanlarının medyanı iki sürümde de 31 çizim çağrısı, M’de 155, K/Q’da 1. N’de 50 ms’yi aşan kareler A’da 96, B’de 47. En uzun oyun karesi buna rağmen B’de 318,02 ms, A’da 257,28 ms. Bu kareler raporda kaldı. 21 başarısız oyun turunun 18’inde ve 20 başarısız menü turunun 17’sinde en az bir piksel kontrolü de başarısız. 1080×1920 üçüncü süreçte sıcak M’nin p95’i 22,22 ms iken K ve Q 17,43 ve 17,73 ms idi. Bu nedenle kontroller her sapmayı açıklamıyor.

## Bağımsız çizim kontrolü

30 Aralık’ta üç boyutta ayrı `com.kivrimkargo.lab.control` uygulamasıyla [boş Control testi](../tools/control.gd) yapıldı. Oyun sahnesi hiç oluşturulmadı. Her süreçte boş → piksel → piksel → boş sırası uygulandı. Her dilimde altı kare atıldı ve 180 aralık ölçüldü. Yeniden çizim isteği iki durumda da sürdü. Toplam 2.160 kare, [ayrı tablo](olcum-rc2-kontrol.tsv). APK özeti `2f39895a4b1d3d95dc94beb9f944cf8c8135222224277d6f8cbbe503f338d609`.

| Kontrol | Medyan çizim çağrısı | FPS aralığı | p95 aralığı | Geçen |
|---|---:|---:|---:|---:|
| Boş | 0 | 34,95–50,08 | 43,71–63,55 ms | 0/6 |
| Tek piksel | 1 | 34,15–49,35 | 43,19–69,77 ms | 0/6 |

Bu deney oyun kodu olmadan da yavaşlamayı yeniden üretti. Boş sahne Godot döngüsünü, sanal cihazı, sürücüyü ve Windows zamanlamasını hâlâ içeriyor. Hangi bileşenin ne kadar payı olduğu belli değil.

## Perfetto ile zamanlayıcı incelemesi

30 Aralık’ta 1080×1920, 480 dpi ile A ve B için ayrı 32 saniyelik [Perfetto oturumları](../tools/perfetto_lab.py) alındı. Bunlar A/B serisine katılmadı. [CPU çizelgeleme verisi](https://perfetto.dev/docs/data-sources/cpu-scheduling) ile [SQL tablolarından](https://perfetto.dev/docs/analysis/sql-tables) en yoğun GLThread için `Running` ve çalışmaya hazır `R/R+` süreleri çıkarıldı. İzlerde `android_logs` boş geldi. Bu yüzden APK’nın kendi PID’sine ait K, N ve M bitişleri ADB logcat’ten mikrosaniye çözünürlüğünde alındı. [Sorgu](../tools/lab_trace.sql) en yakın REALTIME saat örneğiyle bunları iz zamanına taşıdı. Sahne başı için kaydedilmiş `duration_us` kullanıldı. Mesaj, JSON yazımının ardından çıktığı için sahne sınırları yaklaşık. Pencereler iz içine sığıyor ve her iki izde de `stats` tablosunda pozitif veri kaybı sayacı yok.

| Pencere | A CPU ms | A hazır bekleme ms | A en uzun bekleme ms | B CPU ms | B hazır bekleme ms | B en uzun bekleme ms |
|---|---:|---:|---:|---:|---:|---:|
| K | 442,574 | 1097,037 | 44,307 | 337,007 | 1056,894 | 50,149 |
| N | 2247,181 | 1954,176 | 61,838 | 1696,317 | 3254,732 | 77,779 |
| M | 2405,072 | 1818,384 | 36,631 | 1920,525 | 2703,807 | 125,567 |
| Tüm iz | 9257,890 | 10753,414 | 129,476 | 10405,681 | 11475,259 | 125,567 |

İki tek piksel penceresinde de GLThread çalışmaya hazır olduğu halde bir saniyeden uzun süre CPU alamadı. B tanısında oyun ve menü beklemeleri A’dan yüksek. Tanı her APK için yalnız bir kez ve arka arkaya çalıştı. Bu farkı RC1’e bağlayacak tekrar yok. [FrameTimeline](https://perfetto.dev/docs/data-sources/frametimeline) uygulama süreci için sırasıyla 17 ve 16 dilim döndürdü. Uygulama ve SurfaceFlinger zaman aşımı etiketleri var. Bu örnekler yüzlerce Godot karesini temsil etmiyor. Sunum hızı veya GPU bekleme süresi çıkarılmadı.

Ham izler diğer sistem süreçleri hakkında da bilgi içerdiğinden yalnız yerel `build/scratch/phase8/trace/` altında. SHA-256 A için `f101561efc84ad8e8af64f9abdbd2a7082420b7666f6e581f7b64008080aefbf`, B için `0c1612f734d09d65ca1edfecccc996254de70471ea11dd4bfd849f05e621dee9`. [Çözümleyici](../tools/trace_report.py), [Perfetto’nun yayımladığı](https://get.perfetto.dev/trace_processor) v59.1 Windows ikili dosya özetini doğrular. Yerel tekrar için `python -B tools/trace_report.py build/scratch/phase8/trace build/scratch/phase8/trace_processor_shell.exe` kullanılır.

## Sonuç ve sonraki doğrulama

**Ölçülen darboğaz Android’de çalışmaya hazır grafik iş parçacığının CPU beklemesi.** Ortam etkisi güçlü bir olasılık. Faz 7’deki tüm kaybın kaynağı kesinleşmedi. Aynı APK’nın kendi içindeki değişkenlik, boş sahne sonuçları ve paket eşliği birlikte değerlendirildiğinde RC1 oyun koduna özgü tekrarlanabilir bir bozulma izole edilemedi. Oyun kaynaklarına, animasyonlara, çözünürlüğe veya kare sınırına müdahale edilmedi.

Sonraki adım aynı A/B bloklarını yalıtılmış bir makinede ters sırayla da tekrarlamak. Ardından fiziksel ARM64 cihazda 001, 054, 153, menü, ipucu, uzun zincir ve ısınma sonrası ölçüm yapılmalı. Menüde tekrarlanabilir ek maliyet görülürse metin ve doku geçişlerini sahne düzeyinde profillemek gerekir. [Açık koşullar](YAYIN_ENGEL_KAPATMA_PLANI.md) karşılanmadan performans kabulü kapanmıyor.

## Yeniden üretim

Kaynak denetimi için Git, Python 3.10+, psutil, SDK platform araçları, ADB ve iki **özgün** ölçüm APK’sı gerekiyor. Betik başka APK özetini kabul etmez. Arşiv ve ham dosyalar çalışma makinesinde Git dışındaki `build/` altında. Emülatörün adını, seri numarasını ve kullanıcı verisi içermeyen test kopyasında olduğunuzu doğrulayın. `-read-only -no-snapshot -gpu host -cores 4 -memory 4096` ile çalıştırın. Tüm işlemleri sırayla yürütün. Her yeniden çalıştırmada boş çıktı dizinleri seçin.

```powershell
python -B tools/payload_compare.py
$serial = "emulator-5580"
python -B tools/paired_benchmark.py --serial $serial --out build/scratch/phase8/new-abba
python -B tools/paired_report.py build/scratch/phase8/new-abba --history
python -B tools/perfetto_lab.py --mode trace --serial $serial --out build/scratch/phase8/new-trace
.\tools\lab.ps1 -Mode control
python -B tools/perfetto_lab.py --mode control --serial $serial --out build/scratch/phase8/new-control
```

İlk iki blok ile son bloğu ayrı dizinden okuyarak bu raporu yeniden hesaplamak için aşağıdaki komutu proje kökünde çalıştırın. İlk iki blok aynı gün, son blok farklı gün alındığı için `--last-block` son çözünürlüğün dört sürecini birden seçiyor. Herhangi bir eksik çift, farklı sistem görüntüsü, GPU, olay sayısı veya özet, raporun üretilmesini durdurur.

```powershell
python -B tools/paired_report.py build/scratch/phase8/abba --last-block build/scratch/phase8/abba30 --history --controls build/scratch/phase8/control
```

Makinede ayrı ADB sunucusu gerektiğinde bu oturum için `$env:ANDROID_ADB_SERVER_PORT='5048'` kullanıldı. Emülatörün yerel ADB portuna `adb connect 127.0.0.1:5581` ile bağlanılıp seri numarası ayrıca belirtildi. Ölçüm komutları cihazın sanal olduğunu, adının Pixel_8 ve API düzeyinin 36 olduğunu denetliyor. İşlem sonunda önceki ekran ve yoğunluk ayarlarını geri yüklüyor.
