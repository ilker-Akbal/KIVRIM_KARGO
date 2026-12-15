# KIVRIM KARGO · v0.2.0 · Çözüm ve karar analizi

Godot 4.7.2-stable (official) ile 54/54 bölüm doğrulandı. BFS toplam 7302 ayrı durum inceledi.
En kısa yollar gerçek oyun kodunda 357 hamlede yeniden oynandı. Başlangıçtan
erişilen tüm durumlarda 91820 yön ve eklem seçiminin önizlemesi, hamle sonucu
ve geri alma davranışı denetlendi. Dönüş ve yansımalar hesaba katıldığında
aynı düzeni tekrarlayan bölüm bulunmadı. İlk 16 bölümün en kısa yol uzunluğu,
durum sayısı, en kısa yol sayısı ve son düzen sayısı v0.1.0 değerleriyle aynı.
İpuçları başlangıçta, her geçerli ilk hamleden sonra ve örnek yolların
devamında sınandı. Önerilen 488 hamlenin her biri kalan en az hamle sayısını
bir azalttı.

| Bölüm | En az hamle | Durum | En kısa yol sayısı | En az hamlede son düzen | Tüm son düzenler | Şekil | Örnek çözüm |
|---|---:|---:|---:|---:|---:|---:|---|
| 01 · İlk kıvrım | 1 | 10 | 1 | 1 | 2 | 2 | 2↻ |
| 02 · Sağ mı, sol mu? | 2 | 10 | 2 | 1 | 1 | 1 | 1↺ 2↻ |
| 03 · Uzun kol | 2 | 27 | 2 | 1 | 4 | 2 | 1↻ 2↺ |
| 04 · Basamaklar | 3 | 33 | 4 | 1 | 1 | 1 | 2↺ 3↻ 4↺ |
| 05 · Dar köşe | 3 | 51 | 2 | 1 | 4 | 3 | 4↺ 1↻ 3↺ |
| 06 · Havadan geçiş | 3 | 47 | 1 | 1 | 4 | 3 | 2↻ 2↻ 1↺ |
| 07 · Aynı adres | 4 | 47 | 2 | 1 | 4 | 3 | 4↻ 4↻ 1↺ 3↻ |
| 08 · Tek yön | 3 | 30 | 4 | 1 | 2 | 1 | 2↺ 1↻ 4↻ |
| 09 · Yıldızlı yuva | 4 | 34 | 1 | 1 | 2 | 2 | 2↻ 4↺ 2↻ 1↺ |
| 10 · Dar koridor | 5 | 13 | 2 | 1 | 1 | 1 | 2↻ 4↻ 3↻ 3↻ 2↺ |
| 11 · Halka | 4 | 106 | 5 | 2 | 2 | 2 | 1↺ 4↻ 4↻ 5↻ |
| 12 · Özel teslimat | 5 | 62 | 2 | 1 | 3 | 3 | 3↺ 1↻ 4↻ 2↺ 5↻ |
| 13 · Küçük hazırlık | 6 | 23 | 1 | 1 | 4 | 4 | 5↻ 1↻ 4↺ 2↺ 2↺ 1↻ |
| 14 · Bir adım geri | 7 | 49 | 1 | 1 | 1 | 1 | 2↺ 5↺ 4↺ 2↻ 2↻ 5↻ 5↻ |
| 15 · Kemer | 7 | 50 | 6 | 1 | 3 | 3 | 2↺ 4↻ 5↻ 1↺ 3↻ 5↺ 3↻ |
| 16 · Son teslimat | 8 | 38 | 3 | 1 | 1 | 1 | 5↺ 1↺ 3↻ 4↺ 3↻ 2↻ 1↺ 2↻ |
| 17 · Çatı katı | 5 | 78 | 2 | 1 | 4 | 2 | 5↻ 2↻ 1↺ 3↻ 2↻ |
| 18 · İki sapak | 5 | 86 | 3 | 1 | 2 | 2 | 3↺ 4↻ 5↻ 3↻ 5↻ |
| 19 · Alt geçit | 6 | 130 | 3 | 2 | 3 | 1 | 4↺ 3↻ 1↻ 2↺ 4↻ 5↻ |
| 20 · İç avlu | 6 | 67 | 1 | 1 | 2 | 2 | 2↺ 4↻ 3↺ 1↻ 4↺ 5↻ |
| 21 · Köşe dönüşü | 6 | 98 | 2 | 1 | 1 | 1 | 4↺ 3↻ 2↺ 5↺ 4↻ 1↻ |
| 22 · Yedinci paket | 5 | 225 | 1 | 1 | 5 | 3 | 4↺ 5↻ 1↻ 2↺ 3↻ |
| 23 · Çift rota | 6 | 49 | 3 | 2 | 2 | 2 | 1↺ 6↺ 5↻ 1↻ 3↺ 6↻ |
| 24 · Kuzey kapısı | 7 | 174 | 5 | 1 | 4 | 4 | 6↻ 4↺ 1↻ 2↺ 3↺ 6↻ 2↺ |
| 25 · Uzun cep | 6 | 156 | 6 | 2 | 5 | 4 | 2↻ 2↻ 1↺ 3↻ 4↺ 2↺ |
| 26 · Girinti | 7 | 117 | 3 | 2 | 4 | 3 | 5↺ 4↺ 3↻ 1↻ 2↺ 4↻ 1↺ |
| 27 · Çapraz hat | 7 | 105 | 6 | 1 | 1 | 1 | 4↺ 6↻ 5↻ 3↺ 2↻ 5↻ 4↻ |
| 28 · İki işaret | 7 | 34 | 1 | 1 | 1 | 1 | 4↻ 5↺ 2↺ 3↻ 6↻ 4↺ 1↻ |
| 29 · Sekizli | 6 | 47 | 1 | 1 | 1 | 1 | 6↺ 5↻ 4↺ 7↺ 6↻ 1↻ |
| 30 · Üç duvar | 8 | 335 | 4 | 1 | 1 | 1 | 5↺ 7↻ 1↻ 6↺ 6↺ 7↺ 1↺ 2↻ |
| 31 · Kanca | 7 | 47 | 4 | 1 | 1 | 1 | 2↻ 1↺ 4↺ 3↻ 5↺ 6↺ 6↺ |
| 32 · Tam kapasite | 8 | 95 | 7 | 1 | 1 | 1 | 4↻ 2↺ 7↺ 5↻ 6↺ 2↻ 6↺ 1↺ |
| 33 · Çift sıra | 8 | 308 | 8 | 1 | 1 | 1 | 1↻ 4↻ 6↺ 2↺ 1↻ 5↻ 4↺ 7↺ |
| 34 · Karşı kıyı | 8 | 181 | 3 | 1 | 2 | 2 | 5↺ 7↺ 4↺ 2↻ 5↻ 7↺ 5↻ 6↻ |
| 35 · Geniş basamak | 9 | 297 | 6 | 1 | 2 | 2 | 4↺ 5↻ 6↻ 4↺ 7↻ 2↻ 1↺ 6↺ 7↺ |
| 36 · Düğüm | 9 | 152 | 3 | 1 | 4 | 4 | 7↺ 2↺ 1↻ 3↺ 3↺ 1↻ 4↺ 6↻ 5↺ |
| 37 · Yönlü teslimat | 4 | 96 | 1 | 1 | 1 | 1 | 1↺ 5↺ 3↻ 5↺ |
| 38 · Yan giriş | 6 | 168 | 4 | 2 | 3 | 3 | 4↺ 1↻ 5↺ 6↻ 4↻ 1↺ |
| 39 · Yol ayrımı | 6 | 129 | 4 | 2 | 4 | 4 | 3↺ 4↻ 6↺ 3↻ 1↺ 5↺ |
| 40 · Ters bağlantı | 6 | 225 | 2 | 1 | 1 | 1 | 1↺ 2↻ 5↺ 6↺ 5↺ 2↻ |
| 41 · Beşik | 8 | 363 | 2 | 2 | 7 | 3 | 5↻ 3↺ 6↻ 2↻ 1↺ 4↺ 3↻ 1↺ |
| 42 · Alt kapı | 8 | 242 | 3 | 1 | 2 | 2 | 1↺ 4↻ 2↺ 1↻ 6↺ 4↻ 6↺ 5↺ |
| 43 · Yıldız meydanı | 9 | 225 | 13 | 3 | 6 | 6 | 6↻ 3↺ 2↻ 5↻ 6↺ 1↺ 3↻ 4↻ 4↻ |
| 44 · Pusula | 8 | 254 | 1 | 1 | 1 | 1 | 7↻ 6↺ 4↻ 7↺ 2↺ 2↺ 1↻ 7↻ |
| 45 · İç liman | 9 | 395 | 8 | 2 | 2 | 2 | 1↻ 3↺ 3↺ 1↻ 4↺ 7↺ 7↺ 6↺ 3↻ |
| 46 · Kıyıdan içeri | 10 | 113 | 3 | 1 | 2 | 2 | 3↻ 6↺ 7↺ 1↻ 2↺ 5↺ 4↻ 7↻ 5↺ 7↻ |
| 47 · Uzun askı | 8 | 170 | 1 | 1 | 2 | 2 | 4↻ 3↺ 5↻ 7↺ 5↻ 6↻ 7↻ 1↺ |
| 48 · Dar kuyu | 10 | 224 | 7 | 1 | 2 | 2 | 2↺ 7↺ 6↻ 3↺ 1↻ 3↺ 4↺ 1↻ 7↺ 6↺ |
| 49 · Ara durak | 10 | 175 | 3 | 1 | 6 | 4 | 4↺ 1↻ 6↻ 5↺ 7↻ 1↻ 5↺ 6↺ 7↺ 7↺ |
| 50 · Güney hattı | 11 | 217 | 4 | 1 | 2 | 2 | 2↺ 6↺ 3↻ 5↺ 6↻ 4↺ 5↻ 1↺ 2↻ 1↺ 7↺ |
| 51 · Basamak taşı | 10 | 354 | 2 | 1 | 4 | 4 | 1↺ 7↺ 3↻ 5↺ 2↺ 1↻ 4↻ 3↺ 5↻ 6↻ |
| 52 · Köşe cebi | 8 | 75 | 3 | 1 | 3 | 3 | 7↺ 6↺ 6↺ 5↻ 3↺ 6↻ 7↻ 1↻ |
| 53 · İki kanat | 11 | 149 | 2 | 1 | 2 | 2 | 5↺ 3↻ 1↺ 2↻ 3↺ 7↻ 7↻ 3↻ 2↺ 4↻ 4↻ |
| 54 · Büyük teslimat | 12 | 317 | 7 | 1 | 2 | 2 | 6↺ 7↺ 2↺ 1↻ 5↺ 4↻ 3↺ 3↺ 1↻ 7↻ 5↺ 1↺ |

Örneklerin her biri en az hamlede kazanır. Eklemler sabit paketten başlayarak
oyunda ve bu tabloda 1'den, kodda 0'dan sayılır. ↻ sağa, ↺ sola 90° dönüşü gösterir.

Aynı son düzene farklı yollardan ulaşılabilir. Tabloda en az hamlede ulaşılan
düzen sayısı ile hamle sınırı olmadan ulaşılan toplam düzen sayısı ayrı verildi.
**Şekil** sütunu paket sırasını göz ardı ederek farklı dolu hücre kümelerini sayar.
Çözücü hedefe ulaştığı dalda yeni hamle aramaz. Kazanılan durumlardan geriye doğru
yapılan taramada geri alma ya da yeniden başlatma gerektiren çıkmaz bulunmadı.

## Kararlar ve karşıt hamleler

| Örnek çözümlerde sınanan karar | Bölüm sayısı |
|---|---:|
| Farklı bir eklemdeki geçerli hamle çözümü uzatıyor | 38 / 38 |
| Aynı fark ilk hamlede de var | 38 / 38 |
| Uzun yola girdikten sonra önceki konumlara dönmeden o seçimin en kısa devamı oynanabiliyor | 37 / 38 |
| Bir eklemi çevirmek başka bir eklemdeki sonraki hamleye yer açıyor | 38 / 38 |

23 yeni bölümde bir ilk hamle, en kısa yolların tüm başlangıçlarından daha çok
paketi çerçeveye yerleştirdiği hâlde çözümü uzatıyor. 35. bölümde 2↺ ile 7 paket içeride ve toplam 11 hamle gerekiyor. 4↺ ile 5 paket içeride kalıyor ve çözüm 9 hamle sürüyor.
Bu durum 18, 19, 21, 22, 24, 25, 28, 29, 30, 32, 35, 37, 38, 39, 40, 43, 44, 46, 47, 49, 50, 52, 54 numaralı bölümlerde görülüyor.

İlk sürümde farklı eklem seçimleri 16 bölümde çözüm uzunluğunu değiştiriyordu.
Yön oku kullanılmayan 19 yeni bulmacada birden çok son şekil mümkün.
Tek yeni kural olan yönlü teslimat 10 bölümde kullanılıyor. Son bağlantı
koşulu 10 bölümde yıldızdaki en az bir yerleşimi eliyor. Yıldız korunup
ok kaldırılınca 10 bölüm daha az hamleyle çözülebiliyor.

Her kazanma durumundan ters yönde yapılan BFS, **geçerli** hamlelerden sonra
kalan kesin uzaklığı verir. İlk hamle sütununda dönüşün yanındaki sayı o seçimle
başlayan en kısa **toplam** hamle sayısıdır. Örnek yoldaki karşılaştırma aynı
başlangıç adımlarından sonra yapılır. ✓ işareti, daha pahalı seçimden sonra
önceki durumlardan geçmeyen bir en kısa devam yolu bulunduğunu gösterir.

İleri seçenekte yeni duruma başlangıçtan ulaşmak için gereken en az hamle
sayısı bir artar. Böylece önceki hamleyi tersine çevirmek elenir.
**Tek / tekrar**, örnek çözümde yalnız bir ileri seçenek kalan adım sayısını
ve aynı eklemin art arda kullanıldığı geçiş sayısını verir. ⇒ işareti, sağdaki
hamlenin soldaki uygulanmadan hemen önce geçersiz olduğunu gösterir.
Son sütun ok kaldırılıp yıldız korunduğunda gereken en az hamle sayısıdır.
Çizgi, ilgili gözlemin bulunmadığını veya o bölümde ok olmadığını gösterir.

| No | Seçenek | İlk hamle → toplam | Başka eklem seçilirse | Açılan hamle | Tek / tekrar | Oksuz |
|---|---:|---|---|---|---:|---:|
| 01 | 3 | 1↻→2, 2↺→2, 2↻→1 | 1. adım 2↻ yerine 1↻ (+1) ✓ | – | 0 / 0 | – |
| 02 | 3 | 1↺→2, 2↺→4, 2↻→2 | 1. adım 1↺ yerine 2↺ (+2) ✓ | – | 0 / 0 | – |
| 03 | 3 | 1↻→2, 2↺→2, 2↻→3 | 1. adım 1↻ yerine 2↻ (+1) ✓ | – | 0 / 0 | – |
| 04 | 4 | 2↺→3, 3↺→5, 4↺→3, 4↻→5 | 1. adım 2↺ yerine 3↺ (+2) ✓ | 1. 2↺ ⇒ 3↻ | 0 / 0 | – |
| 05 | 3 | 3↻→4, 4↺→3, 4↻→4 | 1. adım 4↺ yerine 3↻ (+1) ✓ | 1. 4↺ ⇒ 1↻ | 0 / 0 | – |
| 06 | 3 | 1↻→5, 2↻→3, 3↺→5 | 2. adım 2↻ yerine 4↻ (+1) ✓ | 2. 2↻ ⇒ 1↺ | 0 / 1 | – |
| 07 | 4 | 1↺→5, 1↻→6, 3↻→5, 4↻→4 | 1. adım 4↻ yerine 1↺ (+1) ✓ | 2. 4↻ ⇒ 1↺ | 0 / 1 | – |
| 08 | 3 | 2↺→3, 4↺→4, 4↻→3 | 1. adım 2↺ yerine 4↺ (+1) ✓ | 1. 2↺ ⇒ 1↻ | 0 / 0 | – |
| 09 | 2 | 1↻→5, 2↻→4 | 1. adım 2↻ yerine 1↻ (+1) ✓ | 1. 2↻ ⇒ 4↺ | 0 / 0 | – |
| 10 | 4 | 1↺→7, 1↻→7, 2↻→5, 4↻→5 | 1. adım 2↻ yerine 1↻ (+2) ✓ | 2. 4↻ ⇒ 3↻ | 3 / 1 | – |
| 11 | 4 | 1↺→4, 2↺→4, 3↻→6, 5↻→4 | 1. adım 1↺ yerine 3↻ (+2) ✓ | 1. 1↺ ⇒ 4↻ | 1 / 1 | – |
| 12 | 4 | 2↺→7, 2↻→7, 3↺→5, 5↺→7 | 5. adım 5↻ yerine 4↻ (+1) ✓ | 1. 3↺ ⇒ 1↻ | 1 / 0 | – |
| 13 | 2 | 3↻→8, 5↻→6 | 1. adım 5↻ yerine 3↻ (+2) ✓ | 1. 5↻ ⇒ 1↻ | 2 / 1 | – |
| 14 | 3 | 1↻→9, 2↺→7, 3↺→9 | 1. adım 2↺ yerine 3↺ (+2) ✓ | 1. 2↺ ⇒ 5↺ | 1 / 2 | – |
| 15 | 2 | 2↺→7, 5↺→9 | 1. adım 2↺ yerine 5↺ (+2) ✓ | 1. 2↺ ⇒ 4↻ | 0 / 0 | – |
| 16 | 3 | 1↻→10, 5↺→8, 5↻→10 | 1. adım 5↺ yerine 1↻ (+2) ✓ | 1. 5↺ ⇒ 1↺ | 4 / 0 | – |
| 17 | 3 | 1↻→7, 5↺→7, 5↻→5 | 1. adım 5↻ yerine 1↻ (+2) ✓ | 1. 5↻ ⇒ 2↻ | 1 / 0 | – |
| 18 | 4 | 1↻→7, 3↺→5, 3↻→5, 4↺→7 | 1. adım 3↺ yerine 1↻ (+2) ✓ | 1. 3↺ ⇒ 4↻ | 1 / 0 | – |
| 19 | 2 | 4↺→6, 5↻→7 | 1. adım 4↺ yerine 5↻ (+1) ✓ | 1. 4↺ ⇒ 3↻ | 0 / 0 | – |
| 20 | 2 | 2↺→6, 3↺→8 | 3. adım 3↺ yerine 4↻ (+2) ✓ | 1. 2↺ ⇒ 4↻ | 1 / 0 | – |
| 21 | 5 | 1↺→8, 1↻→8, 3↺→8, 4↺→6, 5↺→8 | 1. adım 4↺ yerine 1↻ (+2) ✓ | 1. 4↺ ⇒ 3↻ | 1 / 0 | – |
| 22 | 4 | 1↻→6, 4↺→5, 5↺→6, 6↺→6 | 1. adım 4↺ yerine 1↻ (+1) ✓ | 1. 4↺ ⇒ 5↻ | 0 / 0 | – |
| 23 | 3 | 1↺→6, 4↺→6, 5↺→8 | 1. adım 1↺ yerine 5↺ (+2) ✓ | 1. 1↺ ⇒ 6↺ | 2 / 0 | – |
| 24 | 5 | 1↺→9, 1↻→9, 3↺→9, 5↻→9, 6↻→7 | 2. adım 4↺ yerine 6↻ (+2) ✓ | 1. 6↻ ⇒ 4↺ | 2 / 0 | – |
| 25 | 4 | 1↺→8, 1↻→8, 2↻→6, 3↻→6 | 1. adım 2↻ yerine 1↻ (+2) ✓ | 2. 2↻ ⇒ 1↺ | 0 / 1 | – |
| 26 | 3 | 5↺→7, 5↻→9, 6↻→9 | 1. adım 5↺ yerine 6↻ (+2) ✓ | 1. 5↺ ⇒ 4↺ | 2 / 0 | – |
| 27 | 3 | 3↺→9, 4↺→7, 6↺→9 | 1. adım 4↺ yerine 3↺ (+2) ✓ | 1. 4↺ ⇒ 6↻ | 0 / 0 | – |
| 28 | 3 | 1↺→9, 4↻→7, 6↻→9 | 1. adım 4↻ yerine 6↻ (+2) ✓ | 1. 4↻ ⇒ 5↺ | 0 / 0 | – |
| 29 | 4 | 1↺→8, 5↺→8, 6↺→6, 7↺→8 | 2. adım 5↻ yerine 6↺ (+2) ✓ | 1. 6↺ ⇒ 5↻ | 2 / 0 | – |
| 30 | 5 | 1↺→10, 1↻→10, 3↻→10, 5↺→8, 7↺→10 | 1. adım 5↺ yerine 3↻ (+2) ✓ | 1. 5↺ ⇒ 7↻ | 1 / 1 | – |
| 31 | 3 | 2↻→7, 3↺→9, 5↺→9 | 1. adım 2↻ yerine 5↺ (+2) ✓ | 1. 2↻ ⇒ 1↺ | 2 / 1 | – |
| 32 | 3 | 4↻→8, 5↺→10, 7↺→10 | 1. adım 4↻ yerine 5↺ (+2) | 1. 4↻ ⇒ 2↺ | 4 / 0 | – |
| 33 | 2 | 1↻→8, 2↻→10 | 1. adım 1↻ yerine 2↻ (+2) ✓ | 1. 1↻ ⇒ 4↻ | 0 / 0 | – |
| 34 | 4 | 1↻→10, 2↺→10, 5↺→8, 6↻→8 | 1. adım 5↺ yerine 1↻ (+2) ✓ | 1. 5↺ ⇒ 7↺ | 2 / 0 | – |
| 35 | 3 | 2↺→11, 4↺→9, 6↺→11 | 1. adım 4↺ yerine 6↺ (+2) ✓ | 1. 4↺ ⇒ 5↻ | 2 / 0 | – |
| 36 | 3 | 5↺→13, 7↺→9, 7↻→11 | 1. adım 7↺ yerine 5↺ (+4) ✓ | 1. 7↺ ⇒ 2↺ | 1 / 1 | – |
| 37 | 3 | 1↺→4, 2↺→6, 3↺→6 | 1. adım 1↺ yerine 2↺ (+2) ✓ | 1. 1↺ ⇒ 5↺ | 0 / 0 | 1 |
| 38 | 4 | 2↻→8, 3↻→8, 4↺→6, 6↺→8 | 1. adım 4↺ yerine 6↺ (+2) ✓ | 1. 4↺ ⇒ 1↻ | 0 / 0 | 1 |
| 39 | 4 | 1↺→8, 3↺→6, 3↻→6, 6↻→8 | 1. adım 3↺ yerine 1↺ (+2) ✓ | 1. 3↺ ⇒ 4↻ | 1 / 0 | – |
| 40 | 5 | 1↺→6, 3↺→8, 4↺→8, 6↺→8, 6↻→8 | 1. adım 1↺ yerine 6↺ (+2) ✓ | 1. 1↺ ⇒ 2↻ | 0 / 0 | 1 |
| 41 | 3 | 5↻→8, 6↺→9, 6↻→10 | 1. adım 5↻ yerine 6↺ (+1) ✓ | 1. 5↻ ⇒ 3↺ | 2 / 0 | – |
| 42 | 4 | 1↺→8, 1↻→10, 5↺→10, 6↺→10 | 1. adım 1↺ yerine 5↺ (+2) ✓ | 1. 1↺ ⇒ 4↻ | 1 / 0 | 5 |
| 43 | 3 | 3↻→11, 6↻→9, 7↻→9 | 1. adım 6↻ yerine 3↻ (+2) ✓ | 1. 6↻ ⇒ 3↺ | 2 / 1 | – |
| 44 | 3 | 2↺→10, 7↺→10, 7↻→8 | 3. adım 4↻ yerine 2↺ (+2) ✓ | 1. 7↻ ⇒ 6↺ | 3 / 1 | 5 |
| 45 | 3 | 1↻→9, 2↻→9, 7↺→11 | 1. adım 1↻ yerine 7↺ (+2) ✓ | 1. 1↻ ⇒ 3↺ | 0 / 2 | – |
| 46 | 4 | 1↻→12, 3↻→10, 6↻→12, 7↻→10 | 2. adım 6↺ yerine 1↺ (+2) ✓ | 1. 3↻ ⇒ 6↺ | 2 / 0 | 5 |
| 47 | 4 | 1↻→9, 4↻→8, 6↻→9, 7↻→10 | 1. adım 4↻ yerine 1↻ (+1) ✓ | 1. 4↻ ⇒ 3↺ | 1 / 0 | – |
| 48 | 3 | 2↺→10, 3↺→10, 5↺→12 | 1. adım 2↺ yerine 5↺ (+2) ✓ | 1. 2↺ ⇒ 7↺ | 3 / 0 | 9 |
| 49 | 4 | 4↺→10, 6↺→12, 7↺→12, 7↻→12 | 1. adım 4↺ yerine 6↺ (+2) ✓ | 1. 4↺ ⇒ 1↻ | 1 / 1 | – |
| 50 | 4 | 1↺→13, 2↺→11, 5↺→13, 7↺→13 | 1. adım 2↺ yerine 7↺ (+2) ✓ | 1. 2↺ ⇒ 6↺ | 2 / 0 | 6 |
| 51 | 4 | 1↺→10, 6↻→12, 7↺→10, 7↻→12 | 1. adım 1↺ yerine 6↻ (+2) ✓ | 2. 7↺ ⇒ 3↻ | 1 / 0 | – |
| 52 | 5 | 1↺→10, 1↻→10, 3↺→10, 7↺→8, 7↻→8 | 1. adım 7↺ yerine 1↺ (+2) ✓ | 1. 7↺ ⇒ 6↺ | 5 / 1 | 5 |
| 53 | 3 | 5↺→11, 6↺→13, 7↻→13 | 1. adım 5↺ yerine 7↻ (+2) ✓ | 1. 5↺ ⇒ 3↻ | 2 / 2 | – |
| 54 | 4 | 3↺→14, 6↺→12, 7↺→12, 7↻→14 | 1. adım 6↺ yerine 3↺ (+2) ✓ | 2. 7↺ ⇒ 2↺ | 1 / 1 | 2 |

## Benzerlik ve tekrar

Her karşılaştırma ayna simetrisini hesaba katar. Geometri karşılaştırması dört
dönüşü de içerir. Renkler, metinler ve bölüm numaraları karşılaştırmaya girmez.

- Alan ve hedefler yok sayıldığında bile başlangıç zincirinin kıvrımları aynı olanlar · 01/02.
- Başlangıç zinciri, çalışma alanı ve hedef çerçevesi aynı olanlar · eşleşme yok.
- Engel hücreleri de aynı olanlar · eşleşme yok.
- İlk seçimler ve en kısa toplam maliyetler aynı olanlar · eşleşme yok.
- Tüm en kısa eklem ve yön dizileri aynı olanlar · 02/03.
- Başlangıçtan erişilen tüm yasal geçişler ve kazanan durumlar aynı olanlar · eşleşme yok.

Her eklemin numarası korunur, yansımada sağ ve sol birlikte değiştirilir.
Son iki kontrol için en kısa hamle dizilerinin ve tüm geçişlerin sabit BFS
sırasındaki SHA-256 özetleri karşılaştırılır. 02 ve 03'te en kısa yollar
aynalandığında eşleşir. Buna rağmen 02'de 10, 03'te 27 duruma erişilir.
Üçüncü bölümde zincir bir paket daha uzundur.

Örnekler en kısa yol olduğundan hiçbirinde aynı duruma dönüş ya da çıkarılabilir
bir hamle dizisi yoktur. 06, 07, 10, 13, 14, 31, 36, 43, 44, 49, 52, 53, 54 numaralı bölümlerde aynı eklemi art arda
çevirmeden en kısa uzunluğa ulaşmak mümkün değildir. Bu kontrol, en kısa
yollar üzerinde bir önceki eklemin tekrar seçilmesi yasaklanarak yapıldı.

## İlk sürümden izlenen üç risk

**06 · Havadan geçiş.** En kısa yolun ilk dönüşü 2↻. Son paketin ızgaradaki dönüş yayı (4, 1) engelinin merkezinden geçer. İniş (4, 3) hücresinde olduğundan hamle geçerli. Oyuncunun kaldırma efektinden bu ayrımı çıkarıp çıkarmadığı sınanmalı.

**14 · Bir adım geri.** Başlangıçta altı paket çerçevede, yıldız boş. 3 olası ilk hamlenin her biri en az 2 paketi dışarı çıkarıyor. 2↺ hamlesi 5↺ için yer açar. İlk bakışta tamamlanmış görünen düzenden vazgeçmenin anlaşılabilirliği sınanmalı.

**16 · Son teslimat.** İlk hamlelerin toplam maliyeti 1↻→10, 5↺→8, 5↻→10. 15. bölüm yedi hamlede altı yoldan çözülebiliyor. Burada en az 8 hamle gerekiyor ve bu uzunlukta 3 yol var. Örnek yolda 4 adımda tek ileri seçenek kalıyor. Çıkmaz yok. Ucu ters yönde çevirmenin bedelinin öngörülebilirliği oyuncuyla sınanmalı.

Otomatik doğrulama çözülebilirliği gösterir. İnsanlar için zorluk dengesi,
ipuçları ve dokunmatik kullanım ayrıca oyun testinde değerlendirilmelidir.

Raporu yeniden üretmek için proje kökünde şu komutu çalıştırın.

```powershell
Godot_v4.7.2-stable_win64_console.exe --headless --path . -s res://tests/core_tests.gd
```
