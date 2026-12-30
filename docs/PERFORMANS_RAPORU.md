# Android performansı · Faz 8 · 0.7.0 RC2

**PERFORMANCE PARTIAL · EMULATOR / HOST BOTTLENECK SUSPECTED · PHYSICAL ANDROID NOT TESTED**

[Kaynak farkları, deney yöntemi ve tanı sonuçları](FAZ8_PERFORMANS_KOK_NEDEN.md) · [264 senaryo satırı](olcum-rc2-ab.tsv) · [12 süreç ve sistem sayaçları](olcum-rc2-host.tsv) · [Bağımsız boş ve tek piksel testleri](olcum-rc2-kontrol.tsv)

| Seri | Oyun | Menü | Stres | K ve Q |
|---|---:|---:|---:|---:|
| Faz 6 tarihsel | 18/18 | 18/18 | 119/126 | 36/36 |
| Faz 7 RC1 tarihsel | 10/18 | 1/18 | 52/126 | 23/36 |
| Faz 8 A · 0.6.0 | 2/12 | 2/12 | 17/84 | 7/24 |
| Faz 8 B · 0.7.0 RC1 | 1/12 | 2/12 | 20/84 | 8/24 |

16 ve 30 Aralık 2026’da her çözünürlükte dört ayrı Android süreci A-B-B-A sırasıyla çalıştırıldı. Her süreç bir soğuk ve bir sıcak tur verdi. 720×1280 ile 1080×1920 ilk oturumda, 1080×2400 ikinci oturumda ölçüldü. A ve B aynı blok içinde karşılaştırıldı. Yeni sonuçlar arşiv APK’larının tekrarı. RC2’nin paket testleri [ayrı kayıtta](YAYIN_HAZIRLIK_RAPORU.md).

**Kabul kararı.** 58 FPS ve p95 ≤20 ms birlikte sağlanamadı. Eşlenmiş p95 değişiminin medyanı oyunda −0,421 ms, menüde +1,571 ms. Aynı sürümün iki tekrarı arasındaki mutlak farkın medyanları sırasıyla 4,766 ve 9,002 ms. 21 başarısız oyunun 18’inde ve 20 başarısız menünün 17’sinde tek piksel kontrolü de başarısızdı. RC1’e özgü tekrarlanabilir bir oyun gerilemesi saptanmadı. Önceki performansın korunduğu da kanıtlanmadı. Çizim, animasyon, çözünürlük ve kare sınırı değişmedi.

Fiziksel ARM64 telefon ve daha iyi yalıtılmış bir makinede yeniden ölçüm gerekiyor. K ve Q süreleri hiçbir sonuçtan düşülmedi. Önceki iki rapor aşağıda korunuyor.

---

# Android performansı · Faz 7 · 0.7.0 RC1

**PARTIAL · Performans kabul eşiği her turda sağlanamadı. PHYSICAL PERFORMANCE NOT TESTED.** [Faz 7 tablosu](olcum-070.tsv) 24 turu içerir. Aşağıdaki Faz 6 raporu ve yedi ayrı stres sapması tarihsel kayıt olarak korunmuştur.

## 16 Aralık 2026 karşılaştırması

Faz 6’daki Pixel 8 AVD, API 36 x86_64, 4 KB sayfa, WHPX, NVIDIA RTX 3050 Laptop, 4 vCPU, 4 GB, dikey ekran ve aynı ölçüm betiği kullanıldı. Kapatılıp açılan Android süreci soğuk turu, aynı sürecin devamı sıcak turu veriyor. Her senaryo için ortalama FPS en az 58 ve en yakın sıra yöntemiyle p95 en çok 20 ms olmalı. [Özet aracı](../tools/stats.py) `--tsv --targets` ile yuvarlamadan karar verir. Ekran çözünürlüğü, sahne, görsel kalite ve oyun çizim sistemi korunmuştur.

Her sütun ayrı bir süreç serisidir. Soldan sağa gerçek ölçüm sırası veriliyor. Her hücre normal oyun senaryosunun ortalama FPS / p95 ms değerini gösterir. RC1 için her çözünürlükte üç soğuk ve üç sıcak tur var. Aynı oturumda arşivdeki 0.6.0 ayrıca bir soğuk ve bir sıcak turla ölçüldü. Hiçbir tur dışlanmadı.

| Ekran ve tur | RC1 ilk | 0.6.0 kontrol | RC1 ikinci | RC1 üçüncü |
|---|---:|---:|---:|---:|
| 720×1280 soğuk | 57,26 / 30,87 | 59,88 / 19,20 | 60,01 / 19,57 | 56,60 / 22,79 |
| 720×1280 sıcak | 54,24 / 26,79 | 59,98 / 19,89 | 59,85 / 19,33 | 55,95 / 23,73 |
| 1080×1920 soğuk | 58,76 / 22,98 | 26,78 / 29,59 | 59,71 / 19,51 | 59,52 / 19,51 |
| 1080×1920 sıcak | 55,47 / 23,07 | 51,80 / 39,08 | 59,97 / 19,67 | 59,72 / 19,80 |
| 1080×2400 soğuk | 57,18 / 27,99 | 46,68 / 47,81 | 59,70 / 19,70 | 59,52 / 19,56 |
| 1080×2400 sıcak | 58,77 / 20,29 | 60,01 / 19,64 | 59,84 / 19,63 | 59,69 / 19,53 |

| Seri | Normal oyun N | Menü M | Stres B, C, D, E, F, G, J | Tek piksel K ve Q |
|---|---:|---:|---:|---:|
| RC1 ilk | 0/6 | 0/6 | 5/42 | 1/12 |
| 0.6.0 kontrol | 3/6 | 0/6 | 13/42 | 6/12 |
| RC1 ikinci | 6/6 | 0/6 | 27/42 | 12/12 |
| RC1 üçüncü | 4/6 | 1/6 | 20/42 | 10/12 |
| **RC1 toplam** | **10/18** | **1/18** | **52/126** | **23/36** |

**Yorum.** RC1’in sekiz başarısız normal oyun turunun yedisinde K veya Q kontrolü de hedefi kaçırdı. Stres senaryolarında 18’er turdan B’de 11, C’de 10, D’de 8, E’de 6, F’de 3, G’de 7 ve J’de 7 tur geçti. Menü ölçümü en tutarsız alanlardan biri. Kontrol sürümü 1080×1920 soğuk turunda tek bir karede 7.099,71 ms bekledi. Bu uç değer karşılaştırmadan çıkarılmadı. Emülatör paylaşılan Windows ana bilgisayarında çalıştı. Diğer süreçlerin yükü sabitlenmedi. Bu sonuçlar ana bilgisayar, sürücü, emülatör ve oyun maliyetini kesin olarak ayırmaya yetmiyor.

N’de medyan çizim çağrısı tüm serilerde 31. Oyun kaynakları ve motor kütüphaneleri [statik karşılaştırmada](../tools/release_audit.py) aynıydı. Koddan kaynaklanan bir gerileme belirlenemedi. **Performansın korunduğu da kesinleştirilemedi.** Çizim koduna müdahale edilmedi. Mağaza kararı öncesinde aynı koşulları yalıtılmış bir makinede ve hedef ARM donanımında tekrar ölçmek gerekiyor.

**Yeniden üretim.** Ölçüm uygulaması `com.kivrimkargo.lab.benchmark` kimliğini kullanıyor. RC1 test APK’sı SHA-256 `56c64f6ccbf520ce25db5447d71cd558ee0db5e4d533bd3769ffb071c5640878`. Eski kontrol APK’sı aşağıda kayıtlı Faz 6 özetiyle doğrulandı. Yerel ham dosyalar `build/scratch/phase7/` içinde `rc1`, `base`, `repeat` ve `third` önekleriyle ayrıldı. Her kayıt için kurulu APK özeti, sürüm, boyut, işlem durumu ve senaryo olayları denetlendi. Aynı önekle mevcut ham veriyi ezmeden yeni bir önek seçin.

---

# Android performansı · Faz 6 · 0.6.0

**Ana oynanış · PASS (Pixel 8 emülatörü), stres alt testleri · PARTIAL.** Her çözünürlükte üç bağımsız soğuk ve üç sıcak tur yapıldı. Gerçekçi oyunun 18/18 turu ayrı ayrı ortalama ≥ 58 FPS ve p95 ≤ 20 ms verdi. Menü gezinmesi, yoğun B–E ve birleşik stres serileri de 18/18. Stresin ayrı parçalarında 126 ölçümün yedisi hedefi kaçırdı. Bu sonuçlar yalnız test edilen emülatör koşullarını kapsar.

**Ham tablodan okumak için** [olcum-060.tsv](olcum-060.tsv) her senaryo ve tur için kare sayısı, FPS, medyan, p95, p99, 33/50 ms üstü kare sayısı, en uzun kare, ana iş parçacığı hazırlığı, çizim çağrıları, olay ve yükleme süreleri, motor belleği, düğüm sayısı, açılış, Android PSS, sürücü ve renderer içerir. Ham mikrosaniye dizileri yerel `build/scratch/phase6/` altında. [Faz 5 ölçümleri](olcum-050.tsv) ayrı tutuldu.

## Test düzeni

15 Aralık 2026, Windows WHPX, Pixel 8 AVD, Android 16 / API 36 x86_64, 4 vCPU, 4 GB, `-no-window -no-snapshot -no-audio -gpu host`. Godot 4.7.2 Compatibility, OpenGL ES 3.1, Android Emulator OpenGL ES Translator, NVIDIA RTX 3050 Laptop 6 GB / 617.42. 720×1280 için 320 dpi, 1080×1920 ve 1080×2400 için 480 dpi. Çözünürlük ve FPS sınırı tur içinde değiştirilmedi. Fiziksel telefon **NOT TESTED**.

Her boyutta aynı yeni ölçüm betiğiyle v0.5.0 için bir, v0.6.0 için üç bağımsız açılış yapıldı. Her açılışta ayrı soğuk ve sıcak tur var. İlkinde Android süreci yeniden başlatıldı, ikincisi aynı sürecin devamı. Dosya ve sürücü önbellekleri temizlenmedi. İki imzalı ölçüm APK'sı normal oyundan ayrı, kimlikleri `com.kivrimkargo.lab.benchmark`. SHA-256 özetleri aşağıda.

- v0.5.0 · `ea6721a31bc79347f5c247a93b85fb38407b82592795f93541607bb58cbf2a4f`
- v0.6.0 · `cffd3c37071e56b4af64590aee350b42fe508f89ba36e1ed44d96993b6732ca9`

İlk tam ekran onay penceresinin bulunduğu pilot dışarıda bırakıldı. Başlangıç serisinde ADB yeniden bağlanırken 720×1280 toplama işlemi kesildi. Çalışma uygulaması kapanmadı. İki tur da bitiş sinyalinden sonra aynı süreçten geri okundu. Bu ilk ölçüm sırasında diğer testlerin bitişi ve derleme işlemleriyle zaman çakışması var. Karşılaştırmada özellikle çizim çağrıları esas alındı.

## Ana oyun, menü, stres ve kontrol

- **N** gerçekçi oyun. 054'te eklem seçimi, iki yönün önizlemesi, sola dönüş ve geri alma, farklı eklem, liste, 053 ve tekrar 054. 11 sentetik dokunuş en az 570 ms aralıklı. Dönüş ve geri alma sonrası hamle sayısı, son ekran ve bölüm doğrulanıyor.
- **M** gerçekçi gezinme. Ana menüden rota ve bölüm listesine, albüme, yatay kaydırmadan istasyona. Aynı aralıkla dokuz işlem. Son kart ve istasyon denetleniyor.
- **B–E** önceki sürümle karşılaştırılabilir yoğun oyun. 001 ve 054'te altı karede bir seçim, 054'te aralıksız dönüş ve geri alma, sabit önizlemenin her kare çizimi. Senaryo başına 180 kare. **Stres** aynı turun B–E karelerine F'deki 10 rota geçişini, G'deki 20 hızlı kart seçimini ve J'deki 20 bölüm yüklemesini ekler. F ve G 60'ar, J 120 kare. Kurulum araları dahil edilmedi. Bu iki sütun örtüşür, birbirine eklenmez.
- **K, Q** her turun başında ve sonunda ayrı 60'ar kare. Arayüz gizli ve yalnız bir piksel işareti çiziliyor. Kontrol süresi oyun sürelerinden çıkarılmadı. Aynı turda farklı zaman aralıklarını ölçtükleri için aynı kareyi paylaştıkları varsayılmadı.

Hücreler **FPS / p95 ms / p99 ms**. × aynı satır ve senaryoda en az bir eşiğin kaçtığını gösterir. Sıra sütununda v5 önceki sürümü, 1–3 yeni sürümü gösterir. Ortalama FPS kare sayısının toplam saniyeye bölümü, p95 ve p99 yukarı yuvarlanan sıra istatistikleri. Kararlar yuvarlanmamış değerlere göre verildi.

| Boyut | Sıra | N | M | B–E | Stres | K | Q |
|---|---|---|---|---|---|---|---|
| 720×1280 | v5 soğuk | 59,82/20,82/26,96 × | 55,36/30,72/61,37 × | 60,02/21,15/25,82 × | 60,00/20,43/25,82 × | 59,98/19,67/20,75 | 59,96/17,45/20,16 |
| 720×1280 | v5 sıcak | 60,00/19,69/23,32 | 59,87/20,90/23,97 × | 59,49/24,94/33,02 × | 59,62/24,27/32,99 × | 60,00/18,16/20,00 | 59,51/22,45/23,58 × |
| 720×1280 | 1 soğuk | 60,03/19,38/22,18 | 59,99/18,05/19,52 | 60,00/17,81/18,44 | 59,86/17,93/19,95 | 59,87/18,65/19,94 | 59,94/18,14/18,68 |
| 720×1280 | 1 sıcak | 60,00/18,13/20,37 | 60,00/18,08/20,76 | 59,99/17,91/18,66 | 59,99/17,91/18,61 | 60,01/17,84/19,07 | 59,95/17,67/18,20 |
| 720×1280 | 2 soğuk | 60,01/17,94/19,98 | 59,97/18,24/20,24 | 59,99/18,37/19,61 | 59,99/18,41/19,61 | 60,01/17,62/20,48 | 60,06/18,11/18,96 |
| 720×1280 | 2 sıcak | 60,00/18,29/19,02 | 60,00/18,32/20,80 | 60,01/18,30/18,84 | 60,01/18,29/18,96 | 60,17/18,37/22,57 | 59,10/18,84/32,45 |
| 720×1280 | 3 soğuk | 59,99/18,23/22,98 | 59,98/18,13/19,25 | 59,93/18,15/19,86 | 59,94/18,33/19,85 | 59,96/18,02/18,43 | 59,99/18,28/18,61 |
| 720×1280 | 3 sıcak | 60,00/18,07/19,14 | 59,98/18,20/18,95 | 60,00/18,27/18,90 | 59,80/18,34/19,32 | 59,92/18,39/22,44 | 59,99/17,90/18,77 |
| 1080×1920 | v5 soğuk | 59,78/18,94/20,60 | 59,58/20,66/27,35 × | 59,91/19,44/21,24 | 59,89/19,90/22,20 | 60,13/18,43/21,91 | 60,09/18,64/21,93 |
| 1080×1920 | v5 sıcak | 60,00/19,32/21,57 | 59,97/19,65/20,88 | 59,59/23,68/30,52 × | 59,32/23,54/32,38 × | 60,07/18,71/19,17 | 59,83/20,55/24,52 × |
| 1080×1920 | 1 soğuk | 60,00/18,10/19,80 | 59,99/18,72/23,02 | 59,98/18,21/19,25 | 59,99/18,38/19,66 | 60,20/18,13/19,15 | 60,04/18,12/24,16 |
| 1080×1920 | 1 sıcak | 60,01/18,11/18,95 | 60,00/17,98/18,70 | 60,00/18,24/19,46 | 59,94/18,25/19,47 | 60,01/18,09/18,87 | 59,72/17,82/18,75 |
| 1080×1920 | 2 soğuk | 59,70/18,38/22,69 | 59,97/18,75/22,95 | 59,83/18,32/19,56 | 59,86/18,50/19,99 | 59,92/17,81/18,51 | 59,99/18,21/19,24 |
| 1080×1920 | 2 sıcak | 60,00/18,45/19,33 | 59,96/18,24/18,86 | 59,99/18,39/19,80 | 59,98/18,49/19,80 | 59,03/18,13/31,55 | 60,03/18,11/19,04 |
| 1080×1920 | 3 soğuk | 59,37/18,66/27,17 | 59,78/18,58/26,52 | 59,92/18,44/19,57 | 59,95/18,67/21,08 | 60,23/18,34/19,80 | 59,98/18,26/20,69 |
| 1080×1920 | 3 sıcak | 60,01/18,32/18,98 | 59,99/18,38/20,27 | 59,91/18,18/19,55 | 59,92/18,25/19,86 | 58,98/19,75/28,58 | 60,01/17,72/18,08 |
| 1080×2400 | v5 soğuk | 59,53/18,88/23,34 | 59,67/18,57/26,29 | 59,81/18,69/20,16 | 59,86/18,88/21,25 | 60,00/17,89/22,72 | 60,01/18,22/19,37 |
| 1080×2400 | v5 sıcak | 60,01/19,02/21,09 | 59,36/23,76/28,31 × | 59,94/20,31/26,34 × | 59,93/20,66/26,34 × | 59,97/18,90/20,20 | 59,92/20,71/23,32 × |
| 1080×2400 | 1 soğuk | 59,82/17,88/19,85 | 59,62/18,72/22,86 | 59,65/18,40/23,14 | 59,74/18,70/22,39 | 59,97/17,50/17,93 | 60,00/17,80/18,54 |
| 1080×2400 | 1 sıcak | 60,00/18,17/19,33 | 59,98/17,86/18,77 | 59,92/18,03/18,96 | 59,94/18,07/19,46 | 60,00/17,53/18,17 | 59,90/17,95/18,78 |
| 1080×2400 | 2 soğuk | 59,67/18,63/21,37 | 59,78/18,43/24,03 | 59,99/18,41/19,13 | 59,97/18,61/19,89 | 59,89/18,57/18,87 | 60,01/17,97/18,66 |
| 1080×2400 | 2 sıcak | 60,00/18,38/20,70 | 59,98/18,42/19,02 | 59,97/18,29/19,11 | 59,97/18,43/19,25 | 59,94/18,01/18,35 | 60,02/18,00/18,52 |
| 1080×2400 | 3 soğuk | 59,86/18,25/20,71 | 59,82/18,38/22,02 | 60,00/18,21/18,90 | 59,82/18,73/21,59 | 59,93/17,92/19,53 | 60,00/18,08/18,39 |
| 1080×2400 | 3 sıcak | 59,85/18,36/20,08 | 60,00/18,35/19,45 | 60,00/18,33/19,00 | 60,00/18,35/19,15 | 59,07/18,18/29,52 | 60,11/17,89/18,33 |

## Açılış ve kaynaklar

İlk çizim, yeni motor sürecinin ilk `frame_post_draw` anı. Sıcak turda ikinci açılış yok. GPU değerleri soğuk ve sıcak turu kapsayan aynı süreç boyunca saniyede bir alınan NVIDIA toplam kullanım yüzdeleri ve azami sıcaklık. Başlangıçtaki kesinti nedeniyle ilk v5 GPU kaydı son birkaç saniyeyi içermiyor. N belleği Godot statik belleği, PSS iki turun ardından `dumpsys meminfo` ile alınan toplam süreç belleği.

| Boyut | Sıra | İlk çizim ms | GPU örnek | GPU medyan % | GPU tepe % | °C | N soğuk MiB | N sıcak MiB | Son PSS KiB |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 720×1280 | v5 | 1474,79 | 67 | 4 | 6 | 54 | 39,87 | 42,62 | 168780 |
| 720×1280 | 1 | 1232,17 | 72 | 4,0 | 9 | 54 | 39,89 | 42,63 | 169457 |
| 720×1280 | 2 | 1013,77 | 72 | 4,0 | 5 | 53 | 39,89 | 42,63 | 168876 |
| 720×1280 | 3 | 1058,30 | 72 | 4,0 | 8 | 52 | 39,89 | 42,63 | 169255 |
| 1080×1920 | v5 | 1716,80 | 72 | 5,0 | 6 | 54 | 56,91 | 64,2 | 191205 |
| 1080×1920 | 1 | 1005,92 | 72 | 5,0 | 11 | 54 | 56,93 | 64,21 | 191782 |
| 1080×1920 | 2 | 1204,22 | 72 | 5,0 | 6 | 57 | 56,93 | 64,21 | 191298 |
| 1080×1920 | 3 | 3181,14 | 73 | 5 | 8 | 58 | 56,93 | 64,21 | 191811 |
| 1080×2400 | v5 | 2698,74 | 72 | 6,0 | 9 | 55 | 58,04 | 63,07 | 189473 |
| 1080×2400 | 1 | 1508,39 | 72 | 6,0 | 9 | 59 | 58,06 | 63,08 | 190081 |
| 1080×2400 | 2 | 1480,96 | 73 | 6 | 15 | 59 | 58,06 | 63,08 | 190388 |
| 1080×2400 | 3 | 1789,06 | 73 | 6 | 9 | 60 | 58,06 | 63,08 | 190213 |

## Bulgular ve sınırlar

**Çizim.** [Metin çizimi](../scripts/ui/ink.gd) artık kesişmeyen düğmelerde font ve ikon dokuları arasında her etikette geçiş yapmak yerine bir tamponu tekrar kullanıyor. [Oyun](../scripts/ui/play_view.gd) üst bilgileri ve alt kontrolleri kendi katmanları içinde, [rota listesi](../scripts/ui/menus.gd) etiketlerini kutulardan sonra çiziyor. Kilit çizgisi ortak dokuya taşındı. [Önizleme](../scripts/ui/board.gd) çarpı ve yön simgelerini yoğun hücrelerde eklemden uzaklaştırıyor. İlk 720×1280 soğuk turda E'nin medyan çizim çağrısı 41 → 31, N 42 → 31, F 163,5 → 146, J 33 → 21. E'nin medyan hazırlığı 0,58 → 0,50 ms. M'de medyan 155 kaldı. Sayıların tamamı aynı sürücüdedir.

**Değişkenlik.** Faz 5'teki üçüncü 720×1280 soğuk turda B–E 44,88 FPS / 41,69 ms, tek piksel K 38,92 FPS / 51,38 ms idi. Bu sefer v5'in kendisi de 1080×1920 ve 1080×2400'de eski seriden daha hızlı. Kod değişikliğinin eski düşüşün tamamını açıkladığı sonucuna varılamaz. Yeni seride 1080×1920 üçüncü soğuk N'de p95 18,66 ms olsa da en uzun kare 67,68 ms. Dokunuştan çizim sonuna p95 aynı bölümde 51,16 ms. Özellikle ilk açılış gecikmeleri hâlâ önemli.

**Stresin başarısız alt testleri.** 720×1280 üçüncü sıcak turda G (kartlar) 56,99 FPS / 22,44 ms. 1080×1920 üçüncü soğuk turda J (bölüm yükleme) 60,06 / 21,08. 1080×2400 ilk soğuk turda D (kıvrılma) 58,62 / 20,80 ve J 59,98 / 20,63. İkinci soğuk J 59,95 / 20,13. Üçüncü soğuk F (rota geçişleri) 57,07 / 23,26 ve J 59,98 / 20,59. Aynı turdaki K ve Q kontrolleri eşikleri geçti. v5'te üç sıcak turun son kontrolünde de p95 hedefi kaçtı. Kontrol yavaşlaması her sapmayı açıklamıyor.

**Bağımsız sistem gözlemi.** [Android tanı betiği](../tools/android_probe.py) ile 1080×2400'de ayrı bir süreçte 18,61 saniye arayla 29 iş parçacığının Android çekirdeği `schedstat` sayaçlarını eşleştirdik. GLThread 2.373,21 ms CPU kullandı ve çalışmaya hazırken 45,57 ms sıra bekledi. AudioTrack için bu değerler 79,86 ve 137,64 ms. Geri kalan sürenin GPU'da geçtiği çıkarılamaz. SurfaceFlinger bir SurfaceView bildirdi ancak üç sorguda da kullanılabilir sunum zaman damgası döndürmedi. Logcat, önbellekteki shader'ın yeniden derlendiğini gösterdi. Bu tanı çalışması kabul serisine dahil edilmedi. Ana bilgisayarda GPU örnekleri genel olarak düşük, v6 tepe %15. Saniyelik örnekler kısa yük artışlarını kaçırabilir.

**Ölçüm sınırı.** Ardışık `frame_post_draw` aralıkları ilk altı kare atılarak ölçüldü. Oyunun durağan karelerde uyuyabilmesine karşılık ölçümde gönderim sürdürüldü. Bu yöntem pil ömrünü veya fiziksel ekranın taramasını ölçmez. Erken `_process` ile `frame_pre_draw` aralığı hazırlık göstergesidir. İşletim sistemi beklemelerini içerebilir. GPU kuyruk süresi, emülatör çeviri maliyeti, shader derleme süresi ve Windows süreçlerinin tek tek katkısı ayrıştırılamadı. GPU yüzdesi tüm makineye aittir.

**Sürücü riski.** Doğrudan SwiftShader GLES yolundaki `GL_MAX_FRAGMENT_UNIFORM_VECTORS (261)` hatasının [boş sahne](swiftshader-bos.txt) ve [oyun](swiftshader-oyun.txt) kayıtları korunuyor. Bu seri donanım yolu ile alındı. SwiftShader ve geçici ANGLE yolu bu fazda tekrar ölçülmedi.

## Tek sürüm için tekrar çalıştırma

Yalnız teste ayrılmış API 36 emülatöründe, JDK 17, Android SDK, Godot 4.7.2, şablonlar ve PATH içinde ADB ile çalıştırın. [Laboratuvar](../tools/lab.ps1) dışa aktarma sırasında projeyi geçici olarak değiştirir. Diğer paketlemeleri aynı anda çalıştırmayın. İlk Android tam ekran onayını ölçüm dışında kapatın. [Ölçüm](../tools/measure.py) ve [özet](../tools/stats.py) için yeni bir önek seçin.

```powershell
.\tools\lab.ps1 -Mode benchmark
$serial = 'emulator-5580'
python -B tools/measure.py --serial $serial --prefix deneme --runs 3
$files = Get-ChildItem build/scratch/phase8/deneme*.json | Select-Object -ExpandProperty FullName
python -B tools/stats.py --tsv --targets $files
python -B tools/android_probe.py --serial $serial
```
