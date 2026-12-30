# KIVRIM KARGO · v0.7.0-rc2 · Çözüm ve karar analizi

Godot 4.7.2-stable (official) ile 162/162 bölüm doğrulandı. BFS toplam 34204 ayrı durum inceledi.
Her bölümden bir en kısa çözüm seçildi ve bu çözümler gerçek oyun kodunda
toplam 1440 hamlede yeniden oynandı. Başlangıçtan
erişilen tüm durumlarda 458644 yön ve eklem seçiminin önizlemesi, hamle sonucu
ve geri alma davranışı denetlendi. Dönüş ve yansımalar hesaba katıldığında
aynı düzeni tekrarlayan bölüm bulunmadı.

**162 bölümün tamamı korundu.** Her bölüm için v0.5.0 (`2a2ef08`) ile
karşılaştırılan JSON özeti, altı BFS ölçümü, örnek çözüm, tüm erişilebilir
konumlar, geçerli hamleler ve kazanma durumları aynı kaldı. JSON özetinde
satır sonları eşitlendi. v0.5.0 kaynaklarından yeniden hesaplanan ilk
108 satır önceki referanslarla bire bir eşleşti. 001–054 için
[`levels_v2.tsv`](../tests/fixtures/levels_v2.tsv), 055–108 için
[`levels_v3.tsv`](../tests/fixtures/levels_v3.tsv), 109–162 için
[`levels_v5.tsv`](../tests/fixtures/levels_v5.tsv) kullanıldı.

İpuçları başlangıçta, her geçerli ilk hamleden sonra ve örnek yolların
devamında sınandı. Önerilen 1829 hamlenin her biri kalan en az hamle sayısını
bir azalttı. Her örnekte eklem ve dönüş yönü v0.5.0 ile aynı kaldı.

Eklemler sabit paketten başlayarak oyunda ve bu raporda 1'den, kodda 0'dan
sayılır. ↻ sağa, ↺ sola 90° dönüşü gösterir.

## 109–162 · Son altı rotanın v0.5.0 ile karşılaştırması

Bu bölümlerde 12761 ayrı duruma erişildi. Birer en kısa çözümün toplam 532 hamlesi
oyun kodunda yeniden oynandı. İnsan oyuncu testi **NOT TESTED**.

| Ölçüt | En az | Doğrulanan bölüm |
|---|---:|---:|
| Farklı eklemle daha pahalı, önceki konuma dönmeden tamamlanabilen seçenek | 30 | 54 |
| Tüm en kısa açılışlardan daha çok paketi içeri alan pahalı açılış | 15 | 32 |
| Birden fazla son şekil | 12 | 36 |

**Sıra ve maliyet.** Örnek yollarda 54 bölümde başka bir eklem seçmek
çözümü uzatıyor. Fark 54 bölümde ilk hamlede görülüyor. 54 bölümde bir
eklemi çevirmek sonraki hamleye yer açıyor. En kısa çözümlerin hepsinde
ilk olarak uçtaki eklemi gerektiren bölümler 110, 114, 119, 123, 125, 129, 138, 147, 152, 155, 157–158. Yalnızca ortadaki eklemle
(çift sayıda eklem varsa ortadaki ikisinden biriyle) başlanabilenler 109, 118, 128, 137, 142, 146, 159.

**Yanıltıcı açılış.** 144. bölümde 4↺ ile 5 paket içeride ve toplam 14 hamle gerekiyor. 3↺ ile 4 paket içeride kalıyor ve çözüm 12 hamle sürüyor. Bu ölçütü karşılayan bölümler 110, 112–114, 117–118, 123–124, 126–127, 129–131, 134–136, 138–141, 143–146, 148–149, 151–153, 156–157, 160.

**Alternatifler.** 112–118, 120, 123, 126–138, 140–142, 147–152, 154–156, 160–161 numaralı bölümlerde paketler birden fazla hücre
kümesini doldurarak kazanabiliyor. Her farklı son şekle giden bir yol
oyun koduyla doğrulandı.

**Çerçeve.** 055–108'in tamamında içerideki paket sayısı bir noktada
azalmak zorundaydı. Son altı rotada bu durum 37 bölümde sürüyor (110, 112, 114, 116–117, 119–120, 122–124, 126, 128–129, 131, 133–135, 137–139, 141–142, 144, 146–148, 150–153, 155–157, 159–162).
Kalan 17 bölümde sayı hiç azalmadan kazanılabiliyor (109, 111, 113, 115, 118, 121, 125, 127, 130, 132, 136, 140, 143, 145, 149, 154, 158).
11 bölümde (109, 111, 113, 118, 121, 127, 132, 136, 145, 149, 158) içeri giren hiçbir paketi dışarı çıkarmadan kazanmak da mümkün.
109. bölümde 3↺ 5↺ 2↻ 4↺ 6↺ 2↻ 6↺ dizisi bu koşulu sağlıyor.

**108 · Son yıldız.** İlk hamlelerin toplam maliyeti 2↺→12, 6↺→14, 7↺→14, 7↻→12. Tablodaki 2↺ açılışına ek olarak 7↻ 6↻ 2↺ 4↻ 5↺ 2↺ 1↻ 7↺ 6↺ 7↺ 1↺ 2↻ dizisi de 12 hamlede kazanıyor. İki yol da oyun kodunda oynatıldı. Yön koşulu kaldırılırsa 7 hamle yeterli.

**162 · Kutup postası.** İlk hamlelerin toplam maliyeti 1↻→16, 4↺→14, 6↺→18, 7↺→16, 7↻→14. Tablodaki 4↺ açılışına ek olarak 7↻ 4↺ 5↻ 5↻ 4↻ 1↺ 7↺ 3↻ 7↺ 6↺ 5↺ 3↻ 2↻ 1↻ dizisi de 14 hamlede kazanıyor. İki yol da oyun kodunda oynatıldı. Yön koşulu kaldırılırsa 6 hamle yeterli.

## Rotalara göre dağılım

Hamle sütunu en kısa çözümlerin aralığını, durum sütunu taranan toplam konum
sayısını verir. Diğer sütunlar bölüm sayısıdır. **Seçim** başka bir eklemin
daha pahalı olmasını, **azalma** içerideki paket sayısının düşme zorunluluğunu,
**koruma** içerideki her paketi içeride tutabilmeyi gösterir. **Sıra** bir dönüşün
sonraki hamleye yer açması, **ok** yıldızdaki son bağlantı koşuludur.

| Rota · Bölümler | Hamle | Durum | Seçim | Yanıltıcı açılış | Azalma | Koruma | Sıra | Ok | Çoklu şekil |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 01 · 001–009 | 1–4 | 289 | 9 | 4 | 2 | 7 | 6 | 0 | 6 |
| 02 · 010–018 | 4–8 | 505 | 9 | 2 | 6 | 1 | 9 | 0 | 6 |
| 03 · 019–027 | 5–7 | 1121 | 9 | 5 | 8 | 1 | 9 | 0 | 6 |
| 04 · 028–036 | 6–9 | 1496 | 9 | 5 | 8 | 0 | 9 | 0 | 3 |
| 05 · 037–045 | 4–9 | 2097 | 9 | 6 | 8 | 1 | 9 | 5 | 6 |
| 06 · 046–054 | 8–12 | 1794 | 9 | 6 | 9 | 0 | 9 | 5 | 9 |
| 07 · 055–063 | 7–10 | 2169 | 9 | 3 | 9 | 0 | 9 | 2 | 7 |
| 08 · 064–072 | 7–11 | 2399 | 9 | 7 | 9 | 0 | 9 | 0 | 4 |
| 09 · 073–081 | 9–12 | 2510 | 9 | 7 | 9 | 0 | 9 | 9 | 5 |
| 10 · 082–090 | 9–11 | 2567 | 9 | 9 | 9 | 0 | 9 | 2 | 7 |
| 11 · 091–099 | 9–12 | 2444 | 9 | 6 | 9 | 0 | 9 | 1 | 8 |
| 12 · 100–108 | 10–14 | 2052 | 9 | 4 | 9 | 0 | 9 | 6 | 7 |
| 13 · 109–117 | 7–10 | 1855 | 9 | 5 | 5 | 3 | 9 | 0 | 6 |
| 14 · 118–126 | 7–11 | 1465 | 9 | 4 | 6 | 2 | 9 | 0 | 4 |
| 15 · 127–135 | 7–12 | 2569 | 9 | 6 | 6 | 2 | 9 | 9 | 9 |
| 16 · 136–144 | 8–12 | 2371 | 9 | 7 | 6 | 1 | 9 | 0 | 6 |
| 17 · 145–153 | 9–13 | 2444 | 9 | 7 | 7 | 2 | 9 | 9 | 6 |
| 18 · 154–162 | 10–14 | 2057 | 9 | 3 | 7 | 1 | 9 | 4 | 5 |

## Bölümlere göre çözümler

| Bölüm | En az hamle | Durum | En kısa yol sayısı | En az hamlede son düzen | Tüm son düzenler | Şekil | Örnek çözüm |
|---|---:|---:|---:|---:|---:|---:|---|
| 001 · İlk kıvrım | 1 | 10 | 1 | 1 | 2 | 2 | 2↻ |
| 002 · Sağ mı, sol mu? | 2 | 10 | 2 | 1 | 1 | 1 | 1↺ 2↻ |
| 003 · Uzun kol | 2 | 27 | 2 | 1 | 4 | 2 | 1↻ 2↺ |
| 004 · Basamaklar | 3 | 33 | 4 | 1 | 1 | 1 | 2↺ 3↻ 4↺ |
| 005 · Dar köşe | 3 | 51 | 2 | 1 | 4 | 3 | 4↺ 1↻ 3↺ |
| 006 · Havadan geçiş | 3 | 47 | 1 | 1 | 4 | 3 | 2↻ 2↻ 1↺ |
| 007 · Aynı adres | 4 | 47 | 2 | 1 | 4 | 3 | 4↻ 4↻ 1↺ 3↻ |
| 008 · Tek yön | 3 | 30 | 4 | 1 | 2 | 1 | 2↺ 1↻ 4↻ |
| 009 · Yıldızlı yuva | 4 | 34 | 1 | 1 | 2 | 2 | 2↻ 4↺ 2↻ 1↺ |
| 010 · Dar koridor | 5 | 13 | 2 | 1 | 1 | 1 | 2↻ 4↻ 3↻ 3↻ 2↺ |
| 011 · Halka | 4 | 106 | 5 | 2 | 2 | 2 | 1↺ 4↻ 4↻ 5↻ |
| 012 · Özel teslimat | 5 | 62 | 2 | 1 | 3 | 3 | 3↺ 1↻ 4↻ 2↺ 5↻ |
| 013 · Küçük hazırlık | 6 | 23 | 1 | 1 | 4 | 4 | 5↻ 1↻ 4↺ 2↺ 2↺ 1↻ |
| 014 · Bir adım geri | 7 | 49 | 1 | 1 | 1 | 1 | 2↺ 5↺ 4↺ 2↻ 2↻ 5↻ 5↻ |
| 015 · Kemer | 7 | 50 | 6 | 1 | 3 | 3 | 2↺ 4↻ 5↻ 1↺ 3↻ 5↺ 3↻ |
| 016 · Son teslimat | 8 | 38 | 3 | 1 | 1 | 1 | 5↺ 1↺ 3↻ 4↺ 3↻ 2↻ 1↺ 2↻ |
| 017 · Çatı katı | 5 | 78 | 2 | 1 | 4 | 2 | 5↻ 2↻ 1↺ 3↻ 2↻ |
| 018 · İki sapak | 5 | 86 | 3 | 1 | 2 | 2 | 3↺ 4↻ 5↻ 3↻ 5↻ |
| 019 · Alt geçit | 6 | 130 | 3 | 2 | 3 | 1 | 4↺ 3↻ 1↻ 2↺ 4↻ 5↻ |
| 020 · İç avlu | 6 | 67 | 1 | 1 | 2 | 2 | 2↺ 4↻ 3↺ 1↻ 4↺ 5↻ |
| 021 · Köşe dönüşü | 6 | 98 | 2 | 1 | 1 | 1 | 4↺ 3↻ 2↺ 5↺ 4↻ 1↻ |
| 022 · Yedinci paket | 5 | 225 | 1 | 1 | 5 | 3 | 4↺ 5↻ 1↻ 2↺ 3↻ |
| 023 · Çift rota | 6 | 49 | 3 | 2 | 2 | 2 | 1↺ 6↺ 5↻ 1↻ 3↺ 6↻ |
| 024 · Kuzey kapısı | 7 | 174 | 5 | 1 | 4 | 4 | 6↻ 4↺ 1↻ 2↺ 3↺ 6↻ 2↺ |
| 025 · Uzun cep | 6 | 156 | 6 | 2 | 5 | 4 | 2↻ 2↻ 1↺ 3↻ 4↺ 2↺ |
| 026 · Girinti | 7 | 117 | 3 | 2 | 4 | 3 | 5↺ 4↺ 3↻ 1↻ 2↺ 4↻ 1↺ |
| 027 · Çapraz hat | 7 | 105 | 6 | 1 | 1 | 1 | 4↺ 6↻ 5↻ 3↺ 2↻ 5↻ 4↻ |
| 028 · İki işaret | 7 | 34 | 1 | 1 | 1 | 1 | 4↻ 5↺ 2↺ 3↻ 6↻ 4↺ 1↻ |
| 029 · Sekizli | 6 | 47 | 1 | 1 | 1 | 1 | 6↺ 5↻ 4↺ 7↺ 6↻ 1↻ |
| 030 · Üç duvar | 8 | 335 | 4 | 1 | 1 | 1 | 5↺ 7↻ 1↻ 6↺ 6↺ 7↺ 1↺ 2↻ |
| 031 · Kanca | 7 | 47 | 4 | 1 | 1 | 1 | 2↻ 1↺ 4↺ 3↻ 5↺ 6↺ 6↺ |
| 032 · Tam kapasite | 8 | 95 | 7 | 1 | 1 | 1 | 4↻ 2↺ 7↺ 5↻ 6↺ 2↻ 6↺ 1↺ |
| 033 · Çift sıra | 8 | 308 | 8 | 1 | 1 | 1 | 1↻ 4↻ 6↺ 2↺ 1↻ 5↻ 4↺ 7↺ |
| 034 · Karşı kıyı | 8 | 181 | 3 | 1 | 2 | 2 | 5↺ 7↺ 4↺ 2↻ 5↻ 7↺ 5↻ 6↻ |
| 035 · Geniş basamak | 9 | 297 | 6 | 1 | 2 | 2 | 4↺ 5↻ 6↻ 4↺ 7↻ 2↻ 1↺ 6↺ 7↺ |
| 036 · Düğüm | 9 | 152 | 3 | 1 | 4 | 4 | 7↺ 2↺ 1↻ 3↺ 3↺ 1↻ 4↺ 6↻ 5↺ |
| 037 · Yönlü teslimat | 4 | 96 | 1 | 1 | 1 | 1 | 1↺ 5↺ 3↻ 5↺ |
| 038 · Yan giriş | 6 | 168 | 4 | 2 | 3 | 3 | 4↺ 1↻ 5↺ 6↻ 4↻ 1↺ |
| 039 · Yol ayrımı | 6 | 129 | 4 | 2 | 4 | 4 | 3↺ 4↻ 6↺ 3↻ 1↺ 5↺ |
| 040 · Ters bağlantı | 6 | 225 | 2 | 1 | 1 | 1 | 1↺ 2↻ 5↺ 6↺ 5↺ 2↻ |
| 041 · Beşik | 8 | 363 | 2 | 2 | 7 | 3 | 5↻ 3↺ 6↻ 2↻ 1↺ 4↺ 3↻ 1↺ |
| 042 · Alt kapı | 8 | 242 | 3 | 1 | 2 | 2 | 1↺ 4↻ 2↺ 1↻ 6↺ 4↻ 6↺ 5↺ |
| 043 · Yıldız meydanı | 9 | 225 | 13 | 3 | 6 | 6 | 6↻ 3↺ 2↻ 5↻ 6↺ 1↺ 3↻ 4↻ 4↻ |
| 044 · Pusula | 8 | 254 | 1 | 1 | 1 | 1 | 7↻ 6↺ 4↻ 7↺ 2↺ 2↺ 1↻ 7↻ |
| 045 · İç liman | 9 | 395 | 8 | 2 | 2 | 2 | 1↻ 3↺ 3↺ 1↻ 4↺ 7↺ 7↺ 6↺ 3↻ |
| 046 · Kıyıdan içeri | 10 | 113 | 3 | 1 | 2 | 2 | 3↻ 6↺ 7↺ 1↻ 2↺ 5↺ 4↻ 7↻ 5↺ 7↻ |
| 047 · Uzun askı | 8 | 170 | 1 | 1 | 2 | 2 | 4↻ 3↺ 5↻ 7↺ 5↻ 6↻ 7↻ 1↺ |
| 048 · Dar kuyu | 10 | 224 | 7 | 1 | 2 | 2 | 2↺ 7↺ 6↻ 3↺ 1↻ 3↺ 4↺ 1↻ 7↺ 6↺ |
| 049 · Ara durak | 10 | 175 | 3 | 1 | 6 | 4 | 4↺ 1↻ 6↻ 5↺ 7↻ 1↻ 5↺ 6↺ 7↺ 7↺ |
| 050 · Güney hattı | 11 | 217 | 4 | 1 | 2 | 2 | 2↺ 6↺ 3↻ 5↺ 6↻ 4↺ 5↻ 1↺ 2↻ 1↺ 7↺ |
| 051 · Basamak taşı | 10 | 354 | 2 | 1 | 4 | 4 | 1↺ 7↺ 3↻ 5↺ 2↺ 1↻ 4↻ 3↺ 5↻ 6↻ |
| 052 · Köşe cebi | 8 | 75 | 3 | 1 | 3 | 3 | 7↺ 6↺ 6↺ 5↻ 3↺ 6↻ 7↻ 1↻ |
| 053 · İki kanat | 11 | 149 | 2 | 1 | 2 | 2 | 5↺ 3↻ 1↺ 2↻ 3↺ 7↻ 7↻ 3↻ 2↺ 4↻ 4↻ |
| 054 · Büyük teslimat | 12 | 317 | 7 | 1 | 2 | 2 | 6↺ 7↺ 2↺ 1↻ 5↺ 4↻ 3↺ 3↺ 1↻ 7↻ 5↺ 1↺ |
| 055 · Elma kasası | 7 | 117 | 5 | 1 | 2 | 2 | 2↻ 1↺ 2↻ 4↻ 1↺ 5↻ 6↻ |
| 056 · Sepet sapı | 9 | 156 | 2 | 2 | 3 | 3 | 5↻ 5↻ 6↻ 3↻ 1↺ 2↻ 2↻ 1↺ 4↺ |
| 057 · Dal ucunda | 9 | 101 | 2 | 1 | 1 | 1 | 3↺ 4↻ 1↻ 2↺ 4↺ 6↻ 5↺ 5↺ 4↺ |
| 058 · Bahçe duvarı | 9 | 377 | 1 | 1 | 1 | 1 | 3↺ 4↻ 4↻ 3↻ 1↺ 6↺ 2↻ 1↺ 6↻ |
| 059 · Çifte sepet | 10 | 289 | 2 | 1 | 2 | 2 | 7↻ 6↺ 3↻ 1↺ 3↻ 4↻ 1↺ 5↻ 7↻ 1↻ |
| 060 · Hasat zamanı | 10 | 367 | 3 | 1 | 4 | 4 | 4↺ 6↻ 7↻ 3↻ 1↺ 4↺ 3↻ 2↻ 1↺ 7↺ |
| 061 · Elma ağacı | 8 | 391 | 4 | 1 | 2 | 2 | 3↻ 1↺ 4↺ 6↻ 7↺ 6↻ 1↻ 7↺ |
| 062 · Bahçe yolu | 9 | 159 | 1 | 1 | 2 | 2 | 6↻ 3↺ 3↺ 1↻ 4↺ 5↻ 1↺ 2↻ 4↺ |
| 063 · Son elma | 10 | 212 | 2 | 1 | 2 | 2 | 6↻ 1↻ 3↺ 5↻ 7↺ 1↻ 3↺ 7↻ 5↺ 4↻ |
| 064 · İlk perçin | 9 | 212 | 1 | 1 | 4 | 1 | 7↻ 3↺ 7↻ 2↻ 1↺ 5↻ 4↺ 7↺ 5↻ |
| 065 · Akarsu | 9 | 149 | 6 | 1 | 2 | 2 | 4↻ 6↺ 5↻ 3↻ 1↺ 2↻ 3↺ 4↺ 6↻ |
| 066 · Köprü ayağı | 9 | 385 | 2 | 1 | 1 | 1 | 5↻ 3↺ 2↻ 1↺ 2↻ 4↺ 3↻ 1↺ 7↺ |
| 067 · Asma halat | 7 | 124 | 1 | 1 | 4 | 3 | 6↻ 4↺ 3↻ 5↺ 1↺ 2↻ 6↻ |
| 068 · Çelik kapı | 11 | 225 | 1 | 1 | 3 | 3 | 5↻ 6↻ 1↺ 5↺ 3↻ 3↻ 1↺ 7↺ 5↻ 6↺ 7↻ |
| 069 · Kısa kiriş | 9 | 395 | 1 | 1 | 4 | 1 | 7↺ 4↻ 2↺ 1↻ 3↺ 6↺ 4↻ 7↻ 2↻ |
| 070 · Geçiş izni | 11 | 395 | 8 | 1 | 1 | 1 | 3↺ 7↻ 1↻ 5↺ 6↻ 4↺ 3↻ 4↺ 6↺ 6↺ 7↺ |
| 071 · Açılır köprü | 11 | 168 | 1 | 1 | 1 | 1 | 7↻ 2↺ 1↻ 5↺ 4↻ 6↺ 5↻ 2↺ 7↺ 6↻ 1↻ |
| 072 · İki yaka | 10 | 346 | 3 | 1 | 2 | 2 | 6↻ 5↺ 3↻ 2↺ 4↻ 6↺ 3↺ 5↻ 7↺ 5↻ |
| 073 · İlk esinti | 9 | 345 | 12 | 1 | 2 | 2 | 4↻ 3↺ 1↻ 3↺ 1↻ 6↻ 4↺ 6↻ 7↻ |
| 074 · Değirmen taşı | 9 | 353 | 2 | 1 | 3 | 3 | 5↻ 4↺ 7↺ 6↻ 2↻ 3↺ 5↺ 7↻ 5↺ |
| 075 · Çifte kanat | 10 | 367 | 1 | 1 | 1 | 1 | 4↻ 6↺ 7↻ 1↻ 2↺ 7↺ 6↻ 3↺ 2↺ 1↻ |
| 076 · Un çuvalı | 11 | 306 | 3 | 1 | 2 | 2 | 5↻ 7↺ 4↺ 5↻ 6↻ 2↻ 4↺ 6↺ 3↺ 5↺ 7↻ |
| 077 · Kuzey rüzgârı | 11 | 374 | 1 | 1 | 2 | 2 | 7↻ 4↻ 6↻ 5↻ 7↺ 4↻ 1↺ 6↺ 7↻ 2↻ 6↺ |
| 078 · Küçük çark | 11 | 212 | 1 | 1 | 1 | 1 | 2↺ 7↺ 3↻ 7↺ 6↺ 5↺ 7↻ 5↺ 3↺ 2↻ 7↻ |
| 079 · Yelken bezi | 11 | 251 | 1 | 1 | 2 | 2 | 5↺ 1↻ 2↺ 4↻ 5↻ 7↺ 2↺ 1↻ 3↺ 5↻ 6↻ |
| 080 · Rüzgâr gülü | 11 | 145 | 1 | 1 | 1 | 1 | 6↺ 2↺ 3↻ 3↻ 2↻ 1↺ 7↻ 4↻ 1↺ 7↺ 5↺ |
| 081 · Son kanat | 12 | 157 | 2 | 1 | 1 | 1 | 2↻ 4↺ 5↺ 3↻ 5↺ 7↻ 6↺ 1↺ 2↻ 3↻ 6↻ 7↺ |
| 082 · Kar izi | 9 | 377 | 1 | 1 | 6 | 3 | 6↻ 4↻ 7↻ 2↻ 1↺ 4↺ 6↻ 2↻ 1↺ |
| 083 · Kar cebi | 9 | 394 | 3 | 1 | 9 | 5 | 4↺ 5↻ 1↺ 2↻ 5↺ 6↻ 5↺ 4↺ 1↻ |
| 084 · Buz aynası | 11 | 290 | 1 | 1 | 1 | 1 | 4↺ 5↻ 1↺ 2↻ 5↺ 4↺ 1↻ 5↻ 3↺ 3↺ 2↺ |
| 085 · Dar geçit | 11 | 152 | 2 | 1 | 2 | 2 | 3↺ 7↺ 6↻ 4↺ 3↻ 5↺ 7↻ 5↺ 2↻ 6↺ 7↺ |
| 086 · İki patika | 11 | 300 | 20 | 2 | 7 | 6 | 5↺ 6↻ 2↺ 3↻ 5↺ 6↺ 7↺ 4↺ 2↻ 1↺ 7↻ |
| 087 · Kış güneşi | 11 | 300 | 1 | 1 | 3 | 3 | 7↻ 1↻ 2↺ 4↺ 1↻ 5↺ 6↻ 1↺ 2↻ 4↺ 2↻ |
| 088 · Karlı viraj | 9 | 368 | 3 | 2 | 4 | 4 | 4↻ 7↺ 3↻ 1↺ 5↺ 7↻ 2↻ 3↺ 4↻ |
| 089 · Buzul | 10 | 156 | 4 | 1 | 3 | 3 | 6↺ 5↺ 4↻ 2↺ 6↻ 6↻ 7↻ 1↻ 3↺ 3↺ |
| 090 · Zirve yolu | 11 | 230 | 6 | 1 | 1 | 1 | 3↺ 4↻ 5↻ 7↻ 6↻ 1↺ 2↻ 2↻ 1↺ 6↺ 3↻ |
| 091 · İlk yükseliş | 10 | 169 | 1 | 1 | 6 | 5 | 7↺ 3↻ 5↺ 1↺ 2↻ 6↻ 4↺ 1↺ 2↻ 7↻ |
| 092 · Çapraz rüzgâr | 10 | 277 | 6 | 1 | 3 | 3 | 4↺ 5↻ 2↻ 1↺ 2↻ 1↺ 6↺ 7↺ 3↻ 1↺ |
| 093 · İki gondol | 9 | 397 | 5 | 2 | 3 | 3 | 5↺ 4↻ 3↺ 1↻ 2↺ 6↺ 2↺ 1↻ 4↻ |
| 094 · Yüksekte | 12 | 240 | 3 | 1 | 2 | 2 | 6↻ 5↺ 1↺ 2↻ 7↻ 6↺ 1↺ 2↻ 3↻ 4↻ 6↺ 2↺ |
| 095 · Geniş yay | 9 | 313 | 4 | 1 | 3 | 3 | 7↺ 6↺ 1↻ 4↺ 4↺ 3↻ 6↻ 5↺ 4↻ |
| 096 · İkiz balonlar | 10 | 156 | 4 | 1 | 1 | 1 | 5↺ 3↺ 2↻ 6↻ 4↺ 1↺ 2↻ 3↻ 6↻ 7↻ |
| 097 · Alçak uçuş | 10 | 293 | 8 | 1 | 2 | 2 | 6↻ 3↺ 5↻ 3↺ 5↻ 4↻ 6↺ 4↻ 2↺ 7↻ |
| 098 · Renkli ipler | 11 | 299 | 4 | 1 | 2 | 2 | 2↺ 3↺ 4↺ 6↻ 7↻ 2↻ 4↺ 5↺ 7↻ 1↺ 2↻ |
| 099 · Vadi çıkışı | 11 | 300 | 2 | 1 | 3 | 3 | 2↺ 7↺ 5↻ 6↺ 2↻ 3↺ 5↻ 6↺ 4↻ 2↺ 1↺ |
| 100 · Kutup Yıldızı | 10 | 270 | 6 | 1 | 2 | 2 | 7↺ 4↻ 1↺ 5↻ 6↺ 1↻ 2↺ 4↻ 1↻ 2↺ |
| 101 · İkiz yıldızlar | 10 | 241 | 2 | 2 | 12 | 8 | 6↺ 5↻ 2↻ 1↺ 7↺ 3↻ 4↺ 6↻ 2↻ 3↺ |
| 102 · Gece nöbeti | 12 | 328 | 2 | 1 | 2 | 2 | 6↺ 5↺ 4↺ 3↺ 5↻ 3↺ 1↻ 2↺ 4↻ 2↺ 4↻ 3↻ |
| 103 · Gök merdiveni | 11 | 267 | 4 | 1 | 2 | 2 | 4↺ 1↻ 6↻ 5↺ 7↻ 3↺ 2↺ 1↻ 3↻ 2↺ 7↺ |
| 104 · Kuyruklu yıldız | 12 | 248 | 19 | 1 | 1 | 1 | 4↻ 2↻ 1↺ 5↺ 6↻ 2↻ 4↺ 7↻ 5↺ 6↺ 6↺ 3↻ |
| 105 · Ay ışığı | 13 | 124 | 2 | 1 | 2 | 2 | 2↺ 6↻ 1↻ 3↺ 7↻ 3↺ 1↻ 4↺ 7↺ 5↻ 1↺ 2↻ 4↺ |
| 106 · Gece yarısı | 11 | 117 | 2 | 1 | 2 | 2 | 5↻ 3↺ 6↺ 7↻ 4↻ 3↺ 7↺ 2↻ 6↻ 5↺ 1↺ |
| 107 · Son durak | 14 | 329 | 26 | 1 | 1 | 1 | 1↻ 3↺ 4↺ 6↺ 2↻ 4↺ 1↺ 2↻ 3↻ 5↺ 3↻ 4↻ 2↺ 5↻ |
| 108 · Son yıldız | 12 | 128 | 2 | 1 | 2 | 2 | 2↺ 6↻ 7↻ 4↻ 5↺ 2↺ 1↻ 7↺ 6↺ 7↺ 1↺ 2↻ |
| 109 · İlk çan | 7 | 205 | 3 | 2 | 2 | 1 | 3↺ 5↺ 2↻ 4↺ 6↺ 2↻ 6↺ |
| 110 · Çan ipi | 8 | 62 | 1 | 1 | 1 | 1 | 7↻ 6↺ 4↻ 7↺ 1↻ 2↺ 6↻ 1↻ |
| 111 · Küçük tokmak | 8 | 142 | 10 | 1 | 1 | 1 | 2↺ 3↻ 4↻ 5↺ 4↻ 1↺ 6↻ 6↻ |
| 112 · Öğle vakti | 9 | 336 | 9 | 2 | 4 | 4 | 4↻ 3↻ 2↻ 1↺ 6↺ 7↻ 2↻ 1↺ 7↺ |
| 113 · Yan yana | 8 | 245 | 6 | 1 | 2 | 2 | 2↺ 3↻ 6↺ 4↺ 2↻ 1↺ 5↻ 1↺ |
| 114 · Yankı | 9 | 346 | 4 | 1 | 7 | 4 | 7↺ 6↻ 5↺ 2↺ 1↻ 2↺ 7↻ 7↻ 6↻ |
| 115 · Kemerli kapı | 9 | 248 | 3 | 1 | 2 | 2 | 6↺ 6↺ 3↻ 4↺ 7↻ 5↺ 1↻ 6↻ 7↺ |
| 116 · İki ezgi | 9 | 64 | 6 | 2 | 2 | 2 | 3↻ 1↺ 4↻ 6↻ 7↻ 7↻ 5↻ 1↻ 2↺ |
| 117 · Çan korosu | 10 | 207 | 5 | 2 | 4 | 3 | 5↺ 3↻ 6↻ 4↺ 3↺ 2↺ 1↻ 3↻ 7↻ 6↻ |
| 118 · Vadi girişi | 7 | 152 | 1 | 1 | 5 | 5 | 4↻ 2↺ 5↺ 4↻ 6↺ 2↻ 1↻ |
| 119 · Kaya çıkıntısı | 8 | 52 | 1 | 1 | 1 | 1 | 7↻ 6↻ 1↺ 4↻ 7↺ 7↺ 6↺ 3↻ |
| 120 · Üç oyuk | 10 | 93 | 11 | 3 | 3 | 3 | 5↺ 2↻ 6↻ 5↺ 1↺ 2↻ 3↻ 4↻ 6↺ 2↺ |
| 121 · Taş basamak | 9 | 310 | 16 | 1 | 2 | 1 | 6↻ 4↺ 1↻ 5↺ 5↺ 1↻ 7↺ 7↺ 1↺ |
| 122 · İnce yarık | 10 | 334 | 2 | 1 | 1 | 1 | 5↻ 6↺ 7↻ 5↺ 4↺ 2↻ 3↺ 7↻ 3↺ 1↻ |
| 123 · Kaya kemeri | 9 | 55 | 9 | 1 | 2 | 2 | 6↻ 2↺ 6↻ 5↻ 4↻ 2↺ 1↻ 5↺ 5↺ |
| 124 · Köşe taşı | 10 | 79 | 1 | 1 | 1 | 1 | 6↺ 1↻ 3↺ 5↻ 3↺ 1↻ 5↺ 7↻ 5↺ 1↺ |
| 125 · İki kat | 9 | 140 | 1 | 1 | 2 | 1 | 7↻ 3↻ 4↺ 6↻ 3↻ 1↺ 5↺ 6↻ 1↺ |
| 126 · Kanyon çıkışı | 11 | 250 | 10 | 1 | 2 | 2 | 2↺ 1↻ 2↺ 7↻ 7↻ 6↻ 3↺ 1↻ 5↻ 6↺ 7↺ |
| 127 · Göl kıyısı | 7 | 245 | 2 | 1 | 2 | 2 | 5↺ 2↺ 1↻ 3↺ 6↻ 3↺ 6↻ |
| 128 · Sazlık | 9 | 374 | 4 | 3 | 6 | 6 | 4↻ 7↻ 5↺ 4↺ 2↻ 3↺ 5↻ 7↺ 5↻ |
| 129 · Sığ su | 8 | 242 | 2 | 2 | 3 | 3 | 6↻ 1↺ 4↻ 2↺ 1↻ 6↺ 6↺ 1↺ |
| 130 · Küçük ada | 8 | 395 | 13 | 1 | 3 | 3 | 1↻ 6↻ 7↻ 6↻ 1↺ 3↻ 5↻ 7↺ |
| 131 · Kuş yuvası | 11 | 196 | 23 | 2 | 2 | 2 | 4↺ 5↻ 4↺ 2↻ 1↺ 3↻ 5↺ 3↻ 1↺ 4↻ 6↺ |
| 132 · Durgun göl | 7 | 225 | 44 | 1 | 2 | 2 | 2↺ 3↻ 6↻ 4↺ 6↻ 4↺ 5↺ |
| 133 · Açık kanatlar | 12 | 395 | 30 | 3 | 3 | 3 | 2↺ 4↻ 5↻ 1↺ 3↻ 2↻ 1↺ 6↺ 3↻ 7↺ 7↺ 5↺ |
| 134 · Saz adası | 9 | 388 | 5 | 2 | 2 | 2 | 1↺ 2↻ 5↻ 4↺ 2↻ 7↻ 6↺ 1↺ 3↻ |
| 135 · Turna sürüsü | 11 | 109 | 3 | 2 | 2 | 2 | 5↻ 1↻ 2↺ 7↺ 7↺ 6↺ 5↺ 4↻ 6↻ 2↺ 7↻ |
| 136 · İlk kavşak | 8 | 245 | 17 | 2 | 2 | 2 | 5↺ 1↺ 2↻ 1↺ 3↻ 4↻ 5↻ 5↻ |
| 137 · Viraj | 10 | 398 | 8 | 1 | 4 | 3 | 4↺ 1↺ 2↻ 3↻ 5↺ 2↺ 2↺ 1↻ 1↻ 7↻ |
| 138 · Yan yol | 9 | 126 | 2 | 1 | 2 | 2 | 6↻ 2↺ 5↻ 5↻ 4↻ 3↺ 5↺ 4↻ 5↺ |
| 139 · İki uç | 9 | 360 | 17 | 1 | 1 | 1 | 1↻ 2↺ 4↻ 5↺ 4↻ 3↺ 2↻ 5↻ 7↺ |
| 140 · Beş varış | 9 | 329 | 14 | 2 | 5 | 5 | 4↻ 6↺ 5↺ 1↻ 4↺ 2↺ 1↻ 2↺ 7↻ |
| 141 · Yol levhası | 9 | 265 | 1 | 1 | 11 | 11 | 6↻ 2↻ 3↺ 5↺ 7↻ 3↺ 1↻ 2↺ 3↻ |
| 142 · Çift yön | 10 | 181 | 6 | 1 | 4 | 3 | 4↺ 2↻ 3↺ 7↺ 1↺ 2↻ 3↻ 4↻ 6↺ 3↺ |
| 143 · Dönel kavşak | 10 | 261 | 2 | 1 | 1 | 1 | 3↺ 4↻ 5↺ 6↺ 6↺ 1↻ 2↺ 6↻ 7↺ 7↺ |
| 144 · Üç çıkış | 12 | 206 | 2 | 1 | 2 | 1 | 3↺ 1↻ 5↺ 7↺ 7↺ 5↺ 1↺ 2↻ 5↻ 4↺ 5↻ 6↺ |
| 145 · Alt istasyon | 9 | 60 | 9 | 1 | 1 | 1 | 6↺ 5↺ 4↻ 1↻ 7↻ 5↺ 6↻ 7↻ 6↻ |
| 146 · Taşıyıcı direk | 10 | 367 | 2 | 1 | 1 | 1 | 4↻ 7↺ 7↺ 4↺ 6↻ 7↻ 5↺ 7↻ 2↻ 5↺ |
| 147 · Makara | 11 | 243 | 1 | 1 | 2 | 2 | 7↻ 4↻ 1↺ 3↻ 3↻ 1↺ 2↻ 6↺ 5↻ 3↺ 6↻ |
| 148 · Askıdaki yük | 9 | 193 | 2 | 1 | 3 | 3 | 3↺ 2↻ 6↺ 7↺ 1↺ 2↻ 3↻ 7↺ 6↻ |
| 149 · İkiz kabinler | 10 | 339 | 24 | 2 | 2 | 2 | 2↻ 3↺ 4↺ 5↻ 7↺ 5↻ 4↺ 7↺ 1↻ 5↺ |
| 150 · Ters yamaç | 11 | 276 | 2 | 1 | 3 | 3 | 3↻ 5↻ 5↻ 7↺ 2↺ 1↻ 5↺ 4↻ 2↺ 6↻ 6↻ |
| 151 · Yüksek hat | 11 | 346 | 16 | 1 | 2 | 2 | 3↺ 5↻ 6↺ 5↻ 2↺ 1↻ 4↺ 4↺ 5↺ 6↻ 7↺ |
| 152 · Üst geçiş | 10 | 269 | 1 | 1 | 5 | 5 | 7↻ 2↺ 1↻ 4↺ 5↺ 7↻ 2↻ 1↺ 3↻ 3↻ |
| 153 · Dağ terminali | 13 | 351 | 24 | 1 | 1 | 1 | 6↻ 4↺ 1↺ 6↻ 5↻ 4↻ 3↻ 3↻ 1↺ 6↺ 7↻ 1↻ 2↻ |
| 154 · İlk parıltı | 10 | 284 | 2 | 1 | 3 | 3 | 4↻ 5↺ 6↺ 6↺ 2↻ 3↺ 3↺ 1↻ 2↺ 6↻ |
| 155 · Buz feneri | 11 | 390 | 2 | 1 | 2 | 2 | 7↺ 4↻ 3↺ 5↻ 7↺ 5↻ 6↻ 3↻ 1↺ 2↻ 6↺ |
| 156 · Kırağı | 12 | 269 | 19 | 1 | 4 | 4 | 2↺ 1↻ 3↺ 6↺ 4↻ 6↺ 5↺ 7↻ 5↺ 3↻ 4↺ 7↻ |
| 157 · Işık şeridi | 14 | 87 | 7 | 1 | 1 | 1 | 7↺ 5↻ 6↺ 7↻ 1↻ 2↺ 7↺ 4↻ 3↺ 7↺ 6↺ 2↻ 4↺ 6↻ |
| 158 · Buz tepesi | 11 | 346 | 12 | 1 | 1 | 1 | 7↻ 2↻ 3↺ 4↺ 6↺ 7↺ 1↻ 2↺ 7↺ 2↺ 1↻ |
| 159 · Gece mavisi | 12 | 101 | 3 | 1 | 1 | 1 | 4↺ 3↻ 7↻ 7↻ 1↺ 4↻ 5↻ 6↺ 5↻ 1↻ 2↺ 2↺ |
| 160 · Işık halkası | 13 | 139 | 5 | 1 | 2 | 2 | 2↻ 1↺ 3↻ 1↺ 5↻ 7↺ 5↻ 6↺ 7↻ 1↻ 2↺ 4↻ 2↺ |
| 161 · Şafak çizgisi | 13 | 134 | 8 | 1 | 2 | 2 | 2↺ 1↻ 5↻ 3↺ 5↻ 6↻ 7↻ 1↺ 4↻ 2↻ 1↺ 2↻ 7↺ |
| 162 · Kutup postası | 14 | 307 | 4 | 1 | 1 | 1 | 4↺ 7↻ 5↻ 5↻ 4↻ 1↺ 7↺ 3↻ 7↺ 6↺ 5↺ 3↻ 2↻ 1↻ |

Örneklerin her biri en az hamlede kazanır. Aynı son düzene farklı yollardan
ulaşılabilir. Tabloda en az hamlede ulaşılan
düzen sayısı ile hamle sınırı olmadan ulaşılan toplam düzen sayısı ayrı verildi.
**Şekil** sütunu paket sırasını göz ardı ederek farklı dolu hücre kümelerini sayar.
Çözücü hedefe ulaştığı dalda yeni hamle aramaz. Kazanılan durumlardan geriye doğru
yapılan taramada geri alma ya da yeniden başlatma gerektiren çıkmaz bulunmadı.

## Başlangıç ve çerçeve koşulları

Her bölümün bağlantısı hedef hücreleri de içeren kaynak dosyayı açar. A1 sol üst
hücredir. Harf sağa, sayı aşağı doğru ilerler. İçeride sütunu başlangıçtaki
çerçeve içi paket sayısını ve toplamı verir. Tek yön sütununda kısıtlı eklemler
yer alır. Yıldız tek hücreyse yalnızca son paketin konumu belirlenmiştir.
İki hücre varsa ok sondan bir önceki paketten yıldızdaki son pakete gider.

Son iki sütun ek kısıtla gereken en az hamle sayısıdır. **Sayı** için
çerçevedeki paket sayısını azaltan hamleler elendi. **Paket** için her paketin
kimliği izlendi ve içerideki bir paketi dışarı çıkaran hamleler elendi.
Böylece bir paket girerken başka birinin çıkması ikinci koşulu ihlal eder.
Her iki arama da uzun yolları kapsar. **Yok**, bu kısıt altında kazanılamadığını
gösterir. Her dönüşte yalnızca iniş hücreleri değerlendirilir.

| No | Alan | Sabit paketten uca | İçeride | Engeller | Tek yön | Yıldız | Sayı | Paket |
|---|---|---|---:|---|---|---|---:|---:|
| [001](../data/levels/01.json) | 5×4 | B2 C2 D2 | 2/3 | – | – | – | 1 | 1 |
| [002](../data/levels/02.json) | 4×4 | B3 C3 D3 | 1/3 | – | – | – | 2 | 2 |
| [003](../data/levels/03.json) | 5×5 | B3 B2 B1 A1 | 2/4 | – | – | – | 2 | 2 |
| [004](../data/levels/04.json) | 5×5 | A4 B4 C4 D4 E4 | 2/5 | – | – | – | 3 | 3 |
| [005](../data/levels/05.json) | 5×5 | C2 D2 D3 D4 D5 | 1/5 | – | – | – | 3 | 3 |
| [006](../data/levels/06.json) | 5×5 | B3 C3 C2 D2 D1 | 4/5 | E2 | – | – | yok | yok |
| [007](../data/levels/07.json) | 5×5 | B3 B4 C4 D4 D3 | 2/5 | E2 | – | – | yok | yok |
| [008](../data/levels/08.json) | 5×5 | B2 C2 D2 D3 D4 | 2/5 | – | 2↺ | – | 3 | 3 |
| [009](../data/levels/09.json) | 4×5 | B3 B2 A2 A1 B1 | 3/5 | – | – | C2 | 5 | 5 |
| [010](../data/levels/10.json) | 4×5 | B2 B3 C3 C2 C1 | 4/5 | D3 | 4↻ | – | yok | yok |
| [011](../data/levels/11.json) | 5×5 | B3 C3 C4 C5 D5 D4 | 3/6 | – | – | – | 4 | yok |
| [012](../data/levels/12.json) | 5×5 | B3 C3 D3 E3 E2 E1 | 3/6 | D4 | – | D2 | yok | yok |
| [013](../data/levels/13.json) | 5×5 | C2 D2 D3 E3 E4 E5 | 2/6 | A2 C5 | – | – | 7 | yok |
| [014](../data/levels/14.json) | 5×6 | C3 C4 C5 B5 B4 B3 | 6/6 | D3 A4 | – | C2 | yok | yok |
| [015](../data/levels/15.json) | 5×5 | B3 B4 B5 C5 D5 E5 | 2/6 | – | 4↻ | – | yok | yok |
| [016](../data/levels/16.json) | 5×5 | B2 A2 A3 B3 C3 D3 | 4/6 | D1 C5 | 4↺ | C4 | yok | yok |
| [017](../data/levels/17.json) | 5×5 | B4 C4 C3 B3 B2 B1 | 4/6 | D2 | – | – | yok | yok |
| [018](../data/levels/18.json) | 5×5 | D2 C2 C3 C4 C5 D5 | 4/6 | B5 | – | B3 | 5 | 5 |
| [019](../data/levels/19.json) | 5×6 | C3 D3 D4 D5 C5 C6 | 2/6 | B6 | – | – | yok | yok |
| [020](../data/levels/20.json) | 5×5 | B4 C4 D4 D5 E5 E4 | 3/6 | B2 | – | – | yok | yok |
| [021](../data/levels/21.json) | 5×5 | B3 B2 C2 D2 D3 C3 | 5/6 | E4 | – | B4 | yok | yok |
| [022](../data/levels/22.json) | 5×6 | B5 A5 A4 A3 B3 C3 C4 | 4/7 | – | – | – | yok | yok |
| [023](../data/levels/23.json) | 5×5 | C2 D2 D3 C3 B3 A3 A2 | 4/7 | E4 | – | C4 | yok | yok |
| [024](../data/levels/24.json) | 5×5 | C2 D2 D3 C3 B3 B4 C4 | 4/7 | – | – | D1 | yok | yok |
| [025](../data/levels/25.json) | 5×6 | D2 C2 C3 D3 E3 E2 E1 | 4/7 | – | 4↺ | – | yok | yok |
| [026](../data/levels/26.json) | 6×5 | C3 C2 D2 E2 E3 E4 F4 | 5/7 | – | 3↻ | – | yok | yok |
| [027](../data/levels/27.json) | 5×6 | C2 C3 C4 C5 C6 D6 E6 | 3/7 | A6 | 3↺ | A4 | 7 | 7 |
| [028](../data/levels/28.json) | 5×6 | D2 C2 B2 B3 C3 D3 E3 | 5/7 | A2 | 2↺ 5↺ | – | yok | yok |
| [029](../data/levels/29.json) | 5×5 | B3 A3 A2 B2 C2 D2 D3 C3 | 5/8 | C5 | – | – | yok | yok |
| [030](../data/levels/30.json) | 5×6 | C2 B2 B3 C3 D3 D4 C4 B4 | 2/8 | D5 | – | – | 12 | yok |
| [031](../data/levels/31.json) | 5×6 | C5 C4 C3 C2 D2 E2 E3 | 3/7 | A3 | 5↺ | – | yok | yok |
| [032](../data/levels/32.json) | 6×5 | B3 B2 C2 C3 D3 E3 E4 E5 | 5/8 | D4 | – | D2 | yok | yok |
| [033](../data/levels/33.json) | 6×6 | B2 C2 D2 E2 E1 D1 C1 B1 | 1/8 | D5 | 6↺ | – | yok | yok |
| [034](../data/levels/34.json) | 5×6 | D3 D4 D5 C5 C4 C3 B3 B2 | 4/8 | A3 | – | – | yok | yok |
| [035](../data/levels/35.json) | 5×6 | B2 C2 D2 D3 C3 B3 A3 A4 | 5/8 | A1 | 5↻ | – | yok | yok |
| [036](../data/levels/36.json) | 5×6 | D5 C5 B5 B4 C4 D4 D3 D2 | 4/8 | – | 2↺ 5↺ | – | yok | yok |
| [037](../data/levels/37.json) | 5×5 | B2 B3 B4 B5 A5 A4 | 3/6 | – | – | C3→C4 | yok | yok |
| [038](../data/levels/38.json) | 5×5 | B4 C4 C3 B3 B2 C2 D2 | 6/7 | D1 | – | B1→C1 | yok | yok |
| [039](../data/levels/39.json) | 5×5 | B4 B3 C3 D3 E3 E4 E5 | 2/7 | – | 4↻ | – | 6 | 6 |
| [040](../data/levels/40.json) | 5×6 | D5 D4 C4 C3 C2 D2 E2 | 7/7 | – | – | E3→D3 | yok | yok |
| [041](../data/levels/41.json) | 5×6 | D2 D3 D4 C4 C3 B3 A3 A2 | 4/8 | A6 C6 | – | – | yok | yok |
| [042](../data/levels/42.json) | 6×5 | C3 C4 C5 D5 D4 E4 E5 | 3/7 | – | – | F3→F2 | yok | yok |
| [043](../data/levels/43.json) | 6×5 | E2 D2 C2 B2 B3 B4 C4 C3 | 6/8 | A4 | 2↻ | C1 | yok | yok |
| [044](../data/levels/44.json) | 6×5 | E3 D3 D2 C2 B2 B3 B4 B5 | 3/8 | E1 F2 | – | D4→D5 | yok | yok |
| [045](../data/levels/45.json) | 5×6 | D5 C5 C6 B6 B5 A5 A4 B4 | 2/8 | C1 | – | – | yok | yok |
| [046](../data/levels/46.json) | 5×6 | D3 E3 E4 E5 E6 D6 C6 B6 | 1/8 | B2 | 4↻ | B5→A5 | yok | yok |
| [047](../data/levels/47.json) | 6×5 | D2 C2 C3 C4 C5 D5 D4 D3 | 2/8 | – | 3↺ | – | yok | yok |
| [048](../data/levels/48.json) | 6×5 | D2 D3 D4 C4 C3 C2 C1 D1 | 8/8 | B1 E2 | – | C5→D5 | yok | yok |
| [049](../data/levels/49.json) | 6×6 | D2 D1 E1 E2 E3 D3 C3 B3 | 4/8 | C1 E4 | 4↺ | – | yok | yok |
| [050](../data/levels/50.json) | 5×6 | D4 C4 C3 C2 D2 E2 E3 D3 | 5/8 | – | 3↻ | B4→B3 | yok | yok |
| [051](../data/levels/51.json) | 5×6 | C2 B2 A2 A3 B3 B4 C4 D4 | 5/8 | A1 A5 | – | – | yok | yok |
| [052](../data/levels/52.json) | 5×5 | C4 B4 B3 B2 C2 D2 D3 D4 | 5/8 | – | 5↻ | E4→E5 | yok | yok |
| [053](../data/levels/53.json) | 6×6 | B4 B5 C5 D5 D4 D3 E3 E2 | 4/8 | B2 E6 | 5↺ | – | yok | yok |
| [054](../data/levels/54.json) | 6×6 | E2 E3 E4 D4 C4 C3 C2 C1 | 4/8 | D5 | 4↻ | F3→F2 | yok | yok |
| [055](../data/levels/55.json) | 5×5 | B4 C4 C3 D3 D2 C2 B2 | 4/7 | – | 6↻ | – | yok | yok |
| [056](../data/levels/56.json) | 6×5 | E4 E3 D3 C3 B3 B4 C4 | 5/7 | – | 4↺ | C2 | yok | yok |
| [057](../data/levels/57.json) | 5×6 | D2 D3 D4 C4 B4 B3 B2 | 6/7 | E5 | 6↻ | E3 | yok | yok |
| [058](../data/levels/58.json) | 6×6 | E3 D3 C3 B3 B4 B5 A5 A4 | 3/8 | E1 D2 | – | D4→E4 | yok | yok |
| [059](../data/levels/59.json) | 6×5 | D4 D3 E3 E2 D2 C2 B2 B3 | 4/8 | B4 | – | F5 | yok | yok |
| [060](../data/levels/60.json) | 6×5 | C2 B2 B3 C3 C4 B4 A4 A5 | 1/8 | D1 | – | – | yok | yok |
| [061](../data/levels/61.json) | 5×6 | D2 D3 C3 C4 B4 B3 A3 A2 | 7/8 | A5 B6 | – | B2→B1 | yok | yok |
| [062](../data/levels/62.json) | 5×6 | D3 C3 C4 B4 B3 B2 B1 | 5/7 | – | 6↻ | B5 | yok | yok |
| [063](../data/levels/63.json) | 5×6 | B5 B6 A6 A5 A4 A3 A2 A1 | 1/8 | C5 | – | E5 | yok | yok |
| [064](../data/levels/64.json) | 5×6 | D2 D3 D4 C4 C3 B3 B2 A2 | 3/8 | C2 | – | – | yok | yok |
| [065](../data/levels/65.json) | 6×5 | E3 E2 D2 D3 D4 D5 C5 | 4/7 | E4 | – | B4 | yok | yok |
| [066](../data/levels/66.json) | 6×6 | C2 C3 D3 D4 C4 C5 B5 A5 | 5/8 | F6 | 7↺ | – | yok | yok |
| [067](../data/levels/67.json) | 5×6 | D2 C2 B2 B3 B4 B5 C5 | 6/7 | C1 | 2↻ | – | yok | yok |
| [068](../data/levels/68.json) | 6×5 | E2 E1 D1 D2 C2 C3 C4 B4 | 5/8 | F2 B3 | – | – | yok | yok |
| [069](../data/levels/69.json) | 5×6 | D2 D3 D4 C4 C5 B5 B4 B3 | 1/8 | C6 | – | – | yok | yok |
| [070](../data/levels/70.json) | 5×6 | C2 C3 D3 E3 E4 D4 C4 B4 | 5/8 | D6 | – | D2 | yok | yok |
| [071](../data/levels/71.json) | 5×6 | B3 B2 C2 C3 C4 C5 B5 A5 | 5/8 | E3 | – | – | yok | yok |
| [072](../data/levels/72.json) | 5×6 | B5 C5 D5 E5 E4 E3 D3 C3 | 3/8 | A4 | – | C1 | yok | yok |
| [073](../data/levels/73.json) | 6×6 | C3 C4 D4 D5 D6 E6 E5 E4 | 2/8 | C1 E3 | – | C5→B5 | yok | yok |
| [074](../data/levels/74.json) | 5×6 | B2 C2 D2 D3 D4 D5 D6 C6 | 6/8 | E2 A6 | – | E3→E4 | yok | yok |
| [075](../data/levels/75.json) | 6×6 | C5 B5 B4 B3 A3 A2 B2 C2 | 6/8 | E3 E5 | – | C3→D3 | yok | yok |
| [076](../data/levels/76.json) | 6×6 | C3 D3 E3 E4 D4 D5 E5 F5 | 7/8 | D2 A4 | – | F4→F3 | yok | yok |
| [077](../data/levels/77.json) | 5×6 | B2 B3 C3 C4 D4 D3 D2 D1 | 6/8 | E1 E3 | – | B4→A4 | yok | yok |
| [078](../data/levels/78.json) | 5×6 | B5 B4 C4 D4 E4 E5 E6 D6 | 5/8 | C5 | – | D3→D2 | yok | yok |
| [079](../data/levels/79.json) | 5×5 | B2 B1 C1 C2 C3 C4 D4 E4 | 5/8 | A2 | – | B4→B5 | yok | yok |
| [080](../data/levels/80.json) | 6×6 | E4 D4 D3 C3 C4 B4 A4 A5 | 4/8 | D2 | 6↺ | C6→D6 | yok | yok |
| [081](../data/levels/81.json) | 5×6 | D5 D4 C4 C5 C6 B6 B5 A5 | 4/8 | E3 | 4↺ | C2→B2 | yok | yok |
| [082](../data/levels/82.json) | 5×6 | D2 C2 C3 C4 C5 B5 B6 C6 | 3/8 | A4 | – | – | yok | yok |
| [083](../data/levels/83.json) | 5×6 | D4 C4 B4 B3 C3 D3 D2 C2 | 7/8 | D1 | – | – | yok | yok |
| [084](../data/levels/84.json) | 5×6 | D4 C4 B4 B3 C3 C2 D2 D3 | 5/8 | A3 E5 | – | D6→C6 | yok | yok |
| [085](../data/levels/85.json) | 5×6 | D2 D3 D4 C4 B4 B3 B2 C2 | 7/8 | B1 E4 | – | B5 | yok | yok |
| [086](../data/levels/86.json) | 6×6 | D4 C4 C3 C2 D2 D3 E3 E4 | 4/8 | – | 3↻ | – | yok | yok |
| [087](../data/levels/87.json) | 5×6 | D4 C4 B4 B5 A5 A4 A3 A2 | 2/8 | D5 | – | D1 | yok | yok |
| [088](../data/levels/88.json) | 5×6 | C2 C3 C4 C5 D5 D6 C6 B6 | 4/8 | C1 | – | B2 | yok | yok |
| [089](../data/levels/89.json) | 6×5 | D2 D3 D4 C4 B4 B3 B2 A2 | 7/8 | E5 | 2↺ | C5→B5 | yok | yok |
| [090](../data/levels/90.json) | 5×6 | C2 B2 B3 B4 B5 B6 C6 D6 | 3/8 | – | 5↻ | – | yok | yok |
| [091](../data/levels/91.json) | 5×6 | B2 A2 A3 B3 C3 D3 D2 E2 | 5/8 | – | 4↺ 5↺ | – | yok | yok |
| [092](../data/levels/92.json) | 6×6 | E2 D2 D3 D4 C4 B4 B3 B2 | 3/8 | – | 5↻ 7↺ | – | yok | yok |
| [093](../data/levels/93.json) | 6×6 | E5 D5 D4 D3 C3 B3 B2 A2 | 5/8 | – | 3↺ | C4 | yok | yok |
| [094](../data/levels/94.json) | 5×6 | D5 E5 E4 E3 D3 C3 B3 B4 | 5/8 | C1 | 3↻ | A4→A5 | yok | yok |
| [095](../data/levels/95.json) | 5×6 | B2 B1 C1 D1 D2 D3 D4 D5 | 1/8 | – | 5↺ | – | yok | yok |
| [096](../data/levels/96.json) | 5×6 | D5 D4 C4 C3 C2 C1 B1 A1 | 5/8 | – | 4↺ 5↺ | D2 | yok | yok |
| [097](../data/levels/97.json) | 5×6 | B2 B3 B4 A4 A5 B5 C5 C4 | 3/8 | – | 2↺ | D5 | yok | yok |
| [098](../data/levels/98.json) | 6×6 | D3 C3 B3 A3 A2 B2 C2 C1 | 1/8 | – | 4↺ 6↻ | – | yok | yok |
| [099](../data/levels/99.json) | 6×6 | C4 D4 E4 F4 F3 E3 E2 E1 | 1/8 | – | 3↺ | B6 | yok | yok |
| [100](../data/levels/100.json) | 5×6 | B4 B3 C3 C4 D4 D3 D2 D1 | 5/8 | – | 6↺ | E5→E4 | yok | yok |
| [101](../data/levels/101.json) | 5×6 | B5 C5 C4 B4 B3 B2 C2 C3 | 7/8 | E3 A4 | – | – | yok | yok |
| [102](../data/levels/102.json) | 6×6 | D3 D4 C4 C3 C2 D2 E2 E1 | 5/8 | A2 | 6↺ | A4→A5 | yok | yok |
| [103](../data/levels/103.json) | 5×6 | B2 B1 C1 C2 C3 C4 D4 D3 | 6/8 | E3 | 5↺ | – | yok | yok |
| [104](../data/levels/104.json) | 6×5 | B4 C4 C3 C2 C1 D1 E1 F1 | 4/8 | A4 | 7↻ | D4→E4 | yok | yok |
| [105](../data/levels/105.json) | 6×5 | C2 D2 E2 E3 D3 C3 B3 A3 | 6/8 | F4 | 5↻ | E4→E5 | yok | yok |
| [106](../data/levels/106.json) | 6×5 | E3 E2 D2 D1 C1 C2 C3 D3 | 4/8 | B3 B4 | – | – | yok | yok |
| [107](../data/levels/107.json) | 6×6 | C4 C3 B3 A3 A2 B2 C2 C1 | 3/8 | F5 | 6↺ | F3→F2 | yok | yok |
| [108](../data/levels/108.json) | 6×5 | D2 C2 C1 B1 B2 B3 B4 B5 | 6/8 | E4 | 5↺ | D4→D3 | yok | yok |
| [109](../data/levels/109.json) | 6×5 | D2 C2 C3 C4 C5 B5 B4 | 3/7 | A3 | – | – | 7 | 7 |
| [110](../data/levels/110.json) | 5×5 | C2 C1 D1 D2 E2 E3 D3 D4 | 2/8 | A5 | – | – | yok | yok |
| [111](../data/levels/111.json) | 5×6 | D5 D4 D3 D2 C2 C1 B1 | 1/7 | – | 2↺ | – | 8 | 8 |
| [112](../data/levels/112.json) | 5×6 | D2 C2 C3 D3 E3 E4 E5 E6 | 7/8 | B5 | – | B3 | yok | yok |
| [113](../data/levels/113.json) | 5×6 | D3 D4 C4 B4 B3 B2 B1 | 2/7 | – | – | D5 | 8 | 8 |
| [114](../data/levels/114.json) | 5×6 | B2 C2 C3 B3 B4 B5 C5 D5 | 4/8 | A3 | – | – | yok | yok |
| [115](../data/levels/115.json) | 6×5 | E4 E3 D3 D4 C4 B4 B3 A3 | 3/8 | E5 | 5↺ | – | 9 | yok |
| [116](../data/levels/116.json) | 5×6 | D5 C5 C4 C3 B3 A3 A4 B4 | 6/8 | E3 | 5↻ | – | yok | yok |
| [117](../data/levels/117.json) | 6×5 | E2 E3 D3 C3 B3 A3 A4 A5 | 3/8 | D5 | 7↻ | – | yok | yok |
| [118](../data/levels/118.json) | 6×4 | B2 C2 D2 D3 E3 E4 D4 | 1/7 | – | – | – | 9 | 9 |
| [119](../data/levels/119.json) | 5×5 | B4 B5 C5 C4 C3 D3 D2 D1 | 6/8 | D4 | – | – | yok | yok |
| [120](../data/levels/120.json) | 5×5 | B4 C4 C3 C2 B2 B1 A1 | 5/7 | – | 5↺ | – | yok | yok |
| [121](../data/levels/121.json) | 5×5 | D2 C2 C3 D3 D4 C4 C5 B5 | 4/8 | A5 | – | – | 9 | 9 |
| [122](../data/levels/122.json) | 5×5 | B2 C2 D2 D3 C3 C4 C5 D5 | 3/8 | – | – | – | yok | yok |
| [123](../data/levels/123.json) | 6×4 | C3 D3 D4 E4 E3 E2 D2 | 4/7 | – | – | – | yok | yok |
| [124](../data/levels/124.json) | 5×5 | B4 B3 A3 A2 B2 C2 D2 D1 | 5/8 | A1 | 6↺ | – | yok | yok |
| [125](../data/levels/125.json) | 4×6 | B2 C2 C3 D3 D4 C4 C5 C6 | 2/8 | – | – | – | 16 | yok |
| [126](../data/levels/126.json) | 5×5 | B4 B3 C3 C4 D4 D3 D2 C2 | 5/8 | A4 | – | – | yok | yok |
| [127](../data/levels/127.json) | 5×6 | D4 C4 B4 B3 B2 B1 A1 | 4/7 | – | – | D5→D6 | 7 | 7 |
| [128](../data/levels/128.json) | 6×5 | B4 B3 B2 C2 D2 E2 E1 D1 | 4/8 | A3 | – | F4→F3 | yok | yok |
| [129](../data/levels/129.json) | 5×6 | C3 B3 A3 A4 B4 B5 B6 | 3/7 | – | – | E2→E1 | yok | yok |
| [130](../data/levels/130.json) | 5×6 | D2 C2 C3 D3 D4 E4 E3 E2 | 5/8 | C6 | – | A3→A2 | 8 | yok |
| [131](../data/levels/131.json) | 5×6 | B2 B3 B4 C4 C5 D5 D6 | 2/7 | A5 | – | D3→E3 | yok | yok |
| [132](../data/levels/132.json) | 5×6 | B2 B3 B4 C4 C5 B5 B6 | 2/7 | – | – | D1→E1 | 7 | 7 |
| [133](../data/levels/133.json) | 6×5 | D4 E4 F4 F3 F2 E2 E1 F1 | 1/8 | B5 | – | C1→B1 | yok | yok |
| [134](../data/levels/134.json) | 6×5 | E4 F4 F3 E3 D3 D4 D5 E5 | 4/8 | D1 | – | B3→B4 | yok | yok |
| [135](../data/levels/135.json) | 5×5 | D2 E2 E3 D3 C3 B3 A3 A2 | 6/8 | D5 | – | B4→A4 | yok | yok |
| [136](../data/levels/136.json) | 6×5 | D2 C2 B2 A2 A3 A4 A5 | 3/7 | – | – | C1 | 8 | 8 |
| [137](../data/levels/137.json) | 6×5 | D2 C2 B2 B3 B4 A4 A5 B5 | 3/8 | A3 | – | – | yok | yok |
| [138](../data/levels/138.json) | 6×5 | C4 D4 E4 F4 F3 E3 D3 | 3/7 | F2 | 6↻ | B1 | yok | yok |
| [139](../data/levels/139.json) | 5×6 | B5 A5 A4 B4 B3 B2 C2 C3 | 5/8 | A3 | – | B6 | yok | yok |
| [140](../data/levels/140.json) | 6×5 | E4 E5 D5 D4 C4 B4 B3 A3 | 4/8 | B2 | – | C5 | 9 | yok |
| [141](../data/levels/141.json) | 6×5 | B4 B3 B2 C2 C1 D1 E1 F1 | 1/8 | E5 | 7↻ | – | yok | yok |
| [142](../data/levels/142.json) | 5×6 | D5 D4 C4 C3 C2 B2 A2 A1 | 5/8 | A4 | 6↺ | – | yok | yok |
| [143](../data/levels/143.json) | 5×6 | B5 B4 C4 D4 D3 D2 E2 E3 | 4/8 | E4 | 5↺ | – | 12 | yok |
| [144](../data/levels/144.json) | 6×5 | E4 E3 D3 C3 B3 B2 B1 C1 | 5/8 | F2 | 6↺ | – | yok | yok |
| [145](../data/levels/145.json) | 6×5 | D2 C2 C3 D3 E3 E4 E5 F5 | 3/8 | C4 | – | A3→A2 | 9 | 9 |
| [146](../data/levels/146.json) | 5×6 | B3 B4 C4 C3 C2 D2 E2 E3 | 3/8 | A4 | – | E4→E5 | yok | yok |
| [147](../data/levels/147.json) | 5×5 | B4 B5 C5 C4 C3 B3 B2 B1 | 5/8 | A4 | – | D2→C2 | yok | yok |
| [148](../data/levels/148.json) | 5×5 | B4 C4 C3 D3 D2 C2 C1 D1 | 5/8 | D5 | – | E3→E2 | yok | yok |
| [149](../data/levels/149.json) | 6×6 | D5 D4 C4 B4 B3 A3 A2 B2 | 3/8 | C5 | – | D3→C3 | 10 | 10 |
| [150](../data/levels/150.json) | 6×5 | C4 B4 B3 B2 B1 A1 A2 A3 | 5/8 | E5 | 4↻ | D3→E3 | yok | yok |
| [151](../data/levels/151.json) | 6×5 | B4 B3 C3 D3 D4 E4 E5 D5 | 5/8 | C5 | – | B2→B1 | yok | yok |
| [152](../data/levels/152.json) | 5×6 | D4 C4 C3 B3 A3 A2 B2 B1 | 5/8 | C5 | – | E1→E2 | yok | yok |
| [153](../data/levels/153.json) | 6×6 | B4 B5 B6 C6 D6 E6 E5 D5 | 2/8 | C1 | 2↻ | A3→A2 | yok | yok |
| [154](../data/levels/154.json) | 5×6 | B5 B4 B3 C3 C2 C1 D1 D2 | 4/8 | A2 | 5↺ | – | 10 | yok |
| [155](../data/levels/155.json) | 5×6 | B3 B4 C4 D4 E4 E3 D3 D2 | 6/8 | D6 | – | D5→E5 | yok | yok |
| [156](../data/levels/156.json) | 5×6 | D2 D3 D4 C4 B4 B3 C3 C2 | 7/8 | E6 | 2↺ | – | yok | yok |
| [157](../data/levels/157.json) | 5×6 | D2 E2 E3 E4 E5 E6 D6 D5 | 1/8 | B2 | 3↺ | A5→A6 | yok | yok |
| [158](../data/levels/158.json) | 6×6 | D2 D3 D4 D5 C5 C6 B6 A6 | 2/8 | F3 | 3↺ | – | 11 | 15 |
| [159](../data/levels/159.json) | 5×6 | B2 C2 C3 C4 C5 D5 D6 E6 | 4/8 | A4 | 3↻ | E3→D3 | yok | yok |
| [160](../data/levels/160.json) | 5×6 | B4 C4 D4 E4 E3 D3 D2 E2 | 5/8 | B5 | 3↻ | – | yok | yok |
| [161](../data/levels/161.json) | 6×5 | B4 C4 D4 E4 F4 F3 E3 D3 | 3/8 | E2 | 4↻ | – | yok | yok |
| [162](../data/levels/162.json) | 6×6 | C4 C5 D5 D4 E4 E3 E2 E1 | 3/8 | C1 | 6↺ | A4→A5 | yok | yok |

## Tüm bölümlerde yön ve sıra kararları

Yönlü teslimat 52 bölümde kullanılıyor. Son bağlantı
koşulu 52 bölümde yıldızdaki en az bir yerleşimi eliyor. Yıldız korunup
ok kaldırılınca 52 bölüm daha az hamleyle çözülebiliyor.

Her kazanma durumundan ters yönde yapılan BFS, **geçerli** hamlelerden sonra
kalan kesin uzaklığı verir. İlk hamle sütunundaki **2↻(3)→5** gösterimi,
ikinci eklemi sağa çevirince üç paketin içeride olduğunu ve bu seçimle
başlayan en kısa çözümün toplam beş hamle sürdüğünü anlatır. Karşılaştırma
aynı başlangıç adımlarından sonra yapılır. ✓ işareti, daha pahalı seçimden sonra
önceki durumlardan geçmeyen bir en kısa devam yolu bulunduğunu gösterir.

İleri seçenekte yeni duruma başlangıçtan ulaşmak için gereken en az hamle
sayısı bir artar. Böylece önceki hamleyi tersine çevirmek elenir.
**Tek / tekrar**, örnek çözümde yalnız bir ileri seçenek kalan adım sayısını
ve aynı eklemin art arda kullanıldığı geçiş sayısını verir. ⇒ işareti, sağdaki
hamlenin soldaki uygulanmadan hemen önce geçersiz olduğunu gösterir.
**Oksuz** ok kaldırılıp yıldız korunduğunda gereken en az hamle sayısıdır.
**Elenen** özgün oyunda erişilen ve yalnızca son bağlantısı yanlış olduğu
için kazanma sayılmayan konumların sayısıdır.
Çizgi, ilgili gözlemin bulunmadığını veya o bölümde ok olmadığını gösterir.

| No | Seçenek | İlk hamle (içeride) → toplam | Başka eklem seçilirse | Açılan hamle | Tek / tekrar | Oksuz | Elenen |
|---|---:|---|---|---|---:|---:|---:|
| 001 | 3 | 1↻(2)→2, 2↺(2)→2, 2↻(3)→1 | 1. adım 2↻ yerine 1↻ (+1) ✓ | – | 0 / 0 | – | – |
| 002 | 3 | 1↺(2)→2, 2↺(2)→4, 2↻(1)→2 | 1. adım 1↺ yerine 2↺ (+2) ✓ | – | 0 / 0 | – | – |
| 003 | 3 | 1↻(2)→2, 2↺(2)→2, 2↻(3)→3 | 1. adım 1↻ yerine 2↻ (+1) ✓ | – | 0 / 0 | – | – |
| 004 | 4 | 2↺(3)→3, 3↺(4)→5, 4↺(2)→3, 4↻(2)→5 | 1. adım 2↺ yerine 3↺ (+2) ✓ | 1. 2↺ ⇒ 3↻ | 0 / 0 | – | – |
| 005 | 3 | 3↻(3)→4, 4↺(1)→3, 4↻(2)→4 | 1. adım 4↺ yerine 3↻ (+1) ✓ | 1. 4↺ ⇒ 1↻ | 0 / 0 | – | – |
| 006 | 3 | 1↻(1)→5, 2↻(3)→3, 3↺(3)→5 | 2. adım 2↻ yerine 4↻ (+1) ✓ | 2. 2↻ ⇒ 1↺ | 0 / 1 | – | – |
| 007 | 4 | 1↺(3)→5, 1↻(1)→6, 3↻(1)→5, 4↻(1)→4 | 1. adım 4↻ yerine 1↺ (+1) ✓ | 2. 4↻ ⇒ 1↺ | 0 / 1 | – | – |
| 008 | 3 | 2↺(2)→3, 4↺(2)→4, 4↻(3)→3 | 1. adım 2↺ yerine 4↺ (+1) ✓ | 1. 2↺ ⇒ 1↻ | 0 / 0 | – | – |
| 009 | 2 | 1↻(3)→5, 2↻(3)→4 | 1. adım 2↻ yerine 1↻ (+1) ✓ | 1. 2↻ ⇒ 4↺ | 0 / 0 | – | – |
| 010 | 4 | 1↺(2)→7, 1↻(3)→7, 2↻(4)→5, 4↻(4)→5 | 1. adım 2↻ yerine 1↻ (+2) ✓ | 2. 4↻ ⇒ 3↻ | 3 / 1 | – | – |
| 011 | 4 | 1↺(4)→4, 2↺(3)→4, 3↻(3)→6, 5↻(2)→4 | 1. adım 1↺ yerine 3↻ (+2) ✓ | 1. 1↺ ⇒ 4↻ | 1 / 1 | – | – |
| 012 | 4 | 2↺(3)→7, 2↻(3)→7, 3↺(6)→5, 5↺(4)→7 | 5. adım 5↻ yerine 4↻ (+1) ✓ | 1. 3↺ ⇒ 1↻ | 1 / 0 | – | – |
| 013 | 2 | 3↻(5)→8, 5↻(3)→6 | 1. adım 5↻ yerine 3↻ (+2) ✓ | 1. 5↻ ⇒ 1↻ | 2 / 1 | – | – |
| 014 | 3 | 1↻(4)→9, 2↺(4)→7, 3↺(3)→9 | 1. adım 2↺ yerine 3↺ (+2) ✓ | 1. 2↺ ⇒ 5↺ | 1 / 2 | – | – |
| 015 | 2 | 2↺(4)→7, 5↺(3)→9 | 1. adım 2↺ yerine 5↺ (+2) ✓ | 1. 2↺ ⇒ 4↻ | 0 / 0 | – | – |
| 016 | 3 | 1↻(1)→10, 5↺(4)→8, 5↻(4)→10 | 1. adım 5↺ yerine 1↻ (+2) ✓ | 1. 5↺ ⇒ 1↺ | 4 / 0 | – | – |
| 017 | 3 | 1↻(3)→7, 5↺(4)→7, 5↻(5)→5 | 1. adım 5↻ yerine 1↻ (+2) ✓ | 1. 5↻ ⇒ 2↻ | 1 / 0 | – | – |
| 018 | 4 | 1↻(1)→7, 3↺(4)→5, 3↻(4)→5, 4↺(5)→7 | 1. adım 3↺ yerine 1↻ (+2) ✓ | 1. 3↺ ⇒ 4↻ | 1 / 0 | – | – |
| 019 | 2 | 4↺(1)→6, 5↻(3)→7 | 1. adım 4↺ yerine 5↻ (+1) ✓ | 1. 4↺ ⇒ 3↻ | 0 / 0 | – | – |
| 020 | 2 | 2↺(3)→6, 3↺(3)→8 | 3. adım 3↺ yerine 4↻ (+2) ✓ | 1. 2↺ ⇒ 4↻ | 1 / 0 | – | – |
| 021 | 5 | 1↺(1)→8, 1↻(4)→8, 3↺(3)→8, 4↺(3)→6, 5↺(5)→8 | 1. adım 4↺ yerine 1↻ (+2) ✓ | 1. 4↺ ⇒ 3↻ | 1 / 0 | – | – |
| 022 | 4 | 1↻(4)→6, 4↺(1)→5, 5↺(2)→6, 6↺(4)→6 | 1. adım 4↺ yerine 1↻ (+1) ✓ | 1. 4↺ ⇒ 5↻ | 0 / 0 | – | – |
| 023 | 3 | 1↺(5)→6, 4↺(6)→6, 5↺(4)→8 | 1. adım 1↺ yerine 5↺ (+2) ✓ | 1. 1↺ ⇒ 6↺ | 2 / 0 | – | – |
| 024 | 5 | 1↺(7)→9, 1↻(2)→9, 3↺(3)→9, 5↻(4)→9, 6↻(4)→7 | 2. adım 4↺ yerine 6↻ (+2) ✓ | 1. 6↻ ⇒ 4↺ | 2 / 0 | – | – |
| 025 | 4 | 1↺(4)→8, 1↻(3)→8, 2↻(2)→6, 3↻(3)→6 | 1. adım 2↻ yerine 1↻ (+2) ✓ | 2. 2↻ ⇒ 1↺ | 0 / 1 | – | – |
| 026 | 3 | 5↺(5)→7, 5↻(5)→9, 6↻(5)→9 | 1. adım 5↺ yerine 6↻ (+2) ✓ | 1. 5↺ ⇒ 4↺ | 2 / 0 | – | – |
| 027 | 3 | 3↺(3)→9, 4↺(3)→7, 6↺(3)→9 | 1. adım 4↺ yerine 3↺ (+2) ✓ | 1. 4↺ ⇒ 6↻ | 0 / 0 | – | – |
| 028 | 3 | 1↺(3)→9, 4↻(3)→7, 6↻(5)→9 | 1. adım 4↻ yerine 6↻ (+2) ✓ | 1. 4↻ ⇒ 5↺ | 0 / 0 | – | – |
| 029 | 4 | 1↺(4)→8, 5↺(3)→8, 6↺(3)→6, 7↺(5)→8 | 2. adım 5↻ yerine 6↺ (+2) ✓ | 1. 6↺ ⇒ 5↻ | 2 / 0 | – | – |
| 030 | 5 | 1↺(1)→10, 1↻(4)→10, 3↻(6)→10, 5↺(2)→8, 7↺(3)→10 | 1. adım 5↺ yerine 3↻ (+2) ✓ | 1. 5↺ ⇒ 7↻ | 1 / 1 | – | – |
| 031 | 3 | 2↻(3)→7, 3↺(3)→9, 5↺(3)→9 | 1. adım 2↻ yerine 5↺ (+2) ✓ | 1. 2↻ ⇒ 1↺ | 2 / 1 | – | – |
| 032 | 3 | 4↻(4)→8, 5↺(6)→10, 7↺(5)→10 | 1. adım 4↻ yerine 5↺ (+2) | 1. 4↻ ⇒ 2↺ | 4 / 0 | – | – |
| 033 | 2 | 1↻(5)→8, 2↻(4)→10 | 1. adım 1↻ yerine 2↻ (+2) ✓ | 1. 1↻ ⇒ 4↻ | 0 / 0 | – | – |
| 034 | 4 | 1↻(6)→10, 2↺(2)→10, 5↺(3)→8, 6↻(6)→8 | 1. adım 5↺ yerine 1↻ (+2) ✓ | 1. 5↺ ⇒ 7↺ | 2 / 0 | – | – |
| 035 | 3 | 2↺(7)→11, 4↺(5)→9, 6↺(5)→11 | 1. adım 4↺ yerine 6↺ (+2) ✓ | 1. 4↺ ⇒ 5↻ | 2 / 0 | – | – |
| 036 | 3 | 5↺(3)→13, 7↺(4)→9, 7↻(4)→11 | 1. adım 7↺ yerine 5↺ (+4) ✓ | 1. 7↺ ⇒ 2↺ | 1 / 1 | – | – |
| 037 | 3 | 1↺(4)→4, 2↺(6)→6, 3↺(4)→6 | 1. adım 1↺ yerine 2↺ (+2) ✓ | 1. 1↺ ⇒ 5↺ | 0 / 0 | 1 | 4 |
| 038 | 4 | 2↻(2)→8, 3↻(4)→8, 4↺(4)→6, 6↺(7)→8 | 1. adım 4↺ yerine 6↺ (+2) ✓ | 1. 4↺ ⇒ 1↻ | 0 / 0 | 1 | 2 |
| 039 | 4 | 1↺(6)→8, 3↺(4)→6, 3↻(2)→6, 6↻(2)→8 | 1. adım 3↺ yerine 1↺ (+2) ✓ | 1. 3↺ ⇒ 4↻ | 1 / 0 | – | – |
| 040 | 5 | 1↺(2)→6, 3↺(3)→8, 4↺(4)→8, 6↺(6)→8, 6↻(7)→8 | 1. adım 1↺ yerine 6↺ (+2) ✓ | 1. 1↺ ⇒ 2↻ | 0 / 0 | 1 | 5 |
| 041 | 3 | 5↻(6)→8, 6↺(4)→9, 6↻(5)→10 | 1. adım 5↻ yerine 6↺ (+1) ✓ | 1. 5↻ ⇒ 3↺ | 2 / 0 | – | – |
| 042 | 4 | 1↺(5)→8, 1↻(1)→10, 5↺(5)→10, 6↺(3)→10 | 1. adım 1↺ yerine 5↺ (+2) ✓ | 1. 1↺ ⇒ 4↻ | 1 / 0 | 5 | 2 |
| 043 | 3 | 3↻(6)→11, 6↻(5)→9, 7↻(5)→9 | 1. adım 6↻ yerine 3↻ (+2) ✓ | 1. 6↻ ⇒ 3↺ | 2 / 1 | – | – |
| 044 | 3 | 2↺(6)→10, 7↺(4)→10, 7↻(3)→8 | 3. adım 4↻ yerine 2↺ (+2) ✓ | 1. 7↻ ⇒ 6↺ | 3 / 1 | 5 | 2 |
| 045 | 3 | 1↻(6)→9, 2↻(4)→9, 7↺(2)→11 | 1. adım 1↻ yerine 7↺ (+2) ✓ | 1. 1↻ ⇒ 3↺ | 0 / 2 | – | – |
| 046 | 4 | 1↻(6)→12, 3↻(4)→10, 6↻(3)→12, 7↻(2)→10 | 2. adım 6↺ yerine 1↺ (+2) ✓ | 1. 3↻ ⇒ 6↺ | 2 / 0 | 5 | 3 |
| 047 | 4 | 1↻(1)→9, 4↻(1)→8, 6↻(2)→9, 7↻(2)→10 | 1. adım 4↻ yerine 1↻ (+1) ✓ | 1. 4↻ ⇒ 3↺ | 1 / 0 | – | – |
| 048 | 3 | 2↺(4)→10, 3↺(5)→10, 5↺(5)→12 | 1. adım 2↺ yerine 5↺ (+2) ✓ | 1. 2↺ ⇒ 7↺ | 3 / 0 | 9 | 2 |
| 049 | 4 | 4↺(1)→10, 6↺(3)→12, 7↺(4)→12, 7↻(4)→12 | 1. adım 4↺ yerine 6↺ (+2) ✓ | 1. 4↺ ⇒ 1↻ | 1 / 1 | – | – |
| 050 | 4 | 1↺(8)→13, 2↺(4)→11, 5↺(3)→13, 7↺(5)→13 | 1. adım 2↺ yerine 7↺ (+2) ✓ | 1. 2↺ ⇒ 6↺ | 2 / 0 | 6 | 2 |
| 051 | 4 | 1↺(5)→10, 6↻(3)→12, 7↺(5)→10, 7↻(4)→12 | 1. adım 1↺ yerine 6↻ (+2) ✓ | 2. 7↺ ⇒ 3↻ | 1 / 0 | – | – |
| 052 | 5 | 1↺(3)→10, 1↻(8)→10, 3↺(1)→10, 7↺(5)→8, 7↻(5)→8 | 1. adım 7↺ yerine 1↺ (+2) ✓ | 1. 7↺ ⇒ 6↺ | 5 / 1 | 5 | 2 |
| 053 | 3 | 5↺(6)→11, 6↺(4)→13, 7↻(4)→13 | 1. adım 5↺ yerine 7↻ (+2) ✓ | 1. 5↺ ⇒ 3↻ | 2 / 2 | – | – |
| 054 | 4 | 3↺(3)→14, 6↺(4)→12, 7↺(4)→12, 7↻(5)→14 | 1. adım 6↺ yerine 3↺ (+2) ✓ | 2. 7↺ ⇒ 2↺ | 1 / 1 | 2 | 1 |
| 055 | 3 | 2↻(3)→7, 4↻(3)→9, 6↻(3)→11 | 1. adım 2↻ yerine 6↻ (+4) ✓ | 1. 2↻ ⇒ 1↺ | 0 / 0 | – | – |
| 056 | 4 | 1↻(1)→11, 3↻(5)→11, 5↻(4)→9, 6↻(4)→9 | 1. adım 5↻ yerine 1↻ (+2) ✓ | 2. 5↻ ⇒ 6↻ | 0 / 2 | – | – |
| 057 | 4 | 2↻(4)→11, 3↺(4)→9, 4↺(5)→11, 6↻(7)→9 | 1. adım 3↺ yerine 2↻ (+2) ✓ | 1. 3↺ ⇒ 4↻ | 1 / 1 | – | – |
| 058 | 5 | 2↺(6)→11, 3↺(7)→9, 3↻(4)→11, 5↺(3)→11, 6↺(3)→11 | 1. adım 3↺ yerine 5↺ (+2) ✓ | 1. 3↺ ⇒ 4↻ | 0 / 1 | 5 | 1 |
| 059 | 4 | 1↻(6)→12, 2↺(6)→12, 6↻(4)→12, 7↻(4)→10 | 1. adım 7↻ yerine 1↻ (+2) ✓ | 1. 7↻ ⇒ 6↺ | 0 / 0 | – | – |
| 060 | 3 | 1↺(7)→11, 4↺(4)→10, 6↺(2)→11 | 1. adım 4↺ yerine 1↺ (+1) ✓ | 1. 4↺ ⇒ 6↻ | 2 / 0 | – | – |
| 061 | 3 | 2↺(2)→10, 3↻(7)→8, 6↻(7)→10 | 1. adım 3↻ yerine 2↺ (+2) ✓ | 1. 3↻ ⇒ 1↺ | 0 / 0 | 5 | 1 |
| 062 | 3 | 1↺(4)→11, 2↻(3)→11, 6↻(5)→9 | 1. adım 6↻ yerine 1↺ (+2) ✓ | 1. 6↻ ⇒ 3↺ | 0 / 1 | – | – |
| 063 | 3 | 5↻(3)→12, 6↻(3)→10, 7↻(1)→12 | 1. adım 6↻ yerine 7↻ (+2) ✓ | 1. 6↻ ⇒ 1↻ | 0 / 0 | – | – |
| 064 | 4 | 2↺(6)→11, 4↺(3)→11, 6↺(3)→11, 7↻(3)→9 | 1. adım 7↻ yerine 2↺ (+2) ✓ | 1. 7↻ ⇒ 3↺ | 1 / 0 | – | – |
| 065 | 4 | 1↻(1)→11, 3↻(1)→11, 4↻(3)→9, 5↻(5)→9 | 1. adım 4↻ yerine 1↻ (+2) ✓ | 1. 4↻ ⇒ 6↺ | 2 / 0 | – | – |
| 066 | 4 | 1↺(3)→11, 2↻(2)→11, 5↻(4)→9, 7↺(5)→11 | 1. adım 5↻ yerine 1↺ (+2) ✓ | 1. 5↻ ⇒ 3↺ | 0 / 0 | – | – |
| 067 | 3 | 5↺(6)→9, 5↻(4)→9, 6↻(5)→7 | 1. adım 6↻ yerine 5↺ (+2) ✓ | 1. 6↻ ⇒ 4↺ | 0 / 0 | – | – |
| 068 | 4 | 4↺(5)→13, 5↻(3)→11, 6↺(5)→13, 7↺(5)→13 | 1. adım 5↻ yerine 4↺ (+2) ✓ | 1. 5↻ ⇒ 6↻ | 1 / 1 | – | – |
| 069 | 2 | 2↻(7)→11, 7↺(1)→9 | 1. adım 7↺ yerine 2↻ (+2) ✓ | 1. 7↺ ⇒ 4↻ | 2 / 0 | – | – |
| 070 | 4 | 1↻(4)→13, 2↻(6)→13, 3↺(3)→11, 7↺(5)→13 | 1. adım 3↺ yerine 2↻ (+2) ✓ | 1. 3↺ ⇒ 7↻ | 0 / 1 | – | – |
| 071 | 4 | 1↺(2)→13, 5↺(2)→13, 7↺(5)→13, 7↻(5)→11 | 1. adım 7↻ yerine 1↺ (+2) ✓ | 1. 7↻ ⇒ 2↺ | 2 / 0 | – | – |
| 072 | 3 | 6↻(2)→10, 7↺(2)→12, 7↻(3)→12 | 1. adım 6↻ yerine 7↺ (+2) ✓ | 1. 6↻ ⇒ 5↺ | 0 / 0 | – | – |
| 073 | 4 | 1↺(2)→11, 2↻(4)→11, 4↻(3)→9, 7↻(2)→11 | 1. adım 4↻ yerine 2↻ (+2) ✓ | 1. 4↻ ⇒ 3↺ | 1 / 0 | 6 | 1 |
| 074 | 4 | 4↻(6)→11, 5↻(7)→9, 6↺(6)→11, 6↻(7)→11 | 1. adım 5↻ yerine 4↻ (+2) ✓ | 1. 5↻ ⇒ 4↺ | 3 / 0 | 4 | 2 |
| 075 | 3 | 3↻(8)→12, 4↻(7)→10, 7↺(6)→12 | 1. adım 4↻ yerine 7↺ (+2) ✓ | 1. 4↻ ⇒ 6↺ | 1 / 0 | 5 | 1 |
| 076 | 3 | 4↺(7)→13, 5↻(5)→11, 7↻(6)→13 | 1. adım 5↻ yerine 7↻ (+2) ✓ | 1. 5↻ ⇒ 7↺ | 2 / 0 | 9 | 1 |
| 077 | 3 | 2↻(6)→13, 7↺(7)→13, 7↻(6)→11 | 1. adım 7↻ yerine 2↻ (+2) ✓ | 1. 7↻ ⇒ 4↻ | 1 / 0 | 4 | 5 |
| 078 | 3 | 1↺(3)→13, 2↺(3)→11, 3↺(8)→13 | 1. adım 2↺ yerine 1↺ (+2) ✓ | 1. 2↺ ⇒ 7↺ | 1 / 0 | 8 | 4 |
| 079 | 4 | 5↺(4)→11, 5↻(6)→13, 7↺(6)→13, 7↻(5)→13 | 1. adım 5↺ yerine 7↻ (+2) ✓ | 1. 5↺ ⇒ 1↻ | 2 / 0 | 6 | 3 |
| 080 | 3 | 4↻(3)→13, 5↺(7)→13, 6↺(5)→11 | 1. adım 6↺ yerine 4↻ (+2) ✓ | 1. 6↺ ⇒ 2↺ | 1 / 1 | 8 | 1 |
| 081 | 4 | 1↻(6)→14, 2↻(7)→12, 3↻(7)→14, 7↻(5)→14 | 1. adım 2↻ yerine 1↻ (+2) ✓ | 1. 2↻ ⇒ 4↺ | 1 / 0 | 3 | 2 |
| 082 | 3 | 4↺(7)→11, 5↺(4)→11, 6↻(3)→9 | 1. adım 6↻ yerine 4↺ (+2) ✓ | 1. 6↻ ⇒ 4↻ | 2 / 0 | – | – |
| 083 | 4 | 1↺(3)→11, 2↺(3)→10, 4↺(4)→9, 6↻(6)→10 | 1. adım 4↺ yerine 2↺ (+1) ✓ | 1. 4↺ ⇒ 5↻ | 2 / 0 | – | – |
| 084 | 4 | 1↺(8)→13, 4↺(4)→11, 6↺(4)→13, 7↺(4)→13 | 3. adım 1↺ yerine 7↺ (+2) ✓ | 1. 4↺ ⇒ 5↻ | 3 / 1 | 9 | 1 |
| 085 | 4 | 2↻(4)→13, 3↺(4)→11, 4↺(5)→13, 6↺(7)→13 | 3. adım 6↻ yerine 4↻ (+2) ✓ | 1. 3↺ ⇒ 7↺ | 1 / 0 | – | – |
| 086 | 5 | 1↺(6)→13, 1↻(4)→13, 2↺(6)→13, 5↺(3)→11, 7↺(3)→13 | 1. adım 5↺ yerine 1↺ (+2) ✓ | 1. 5↺ ⇒ 6↻ | 0 / 0 | – | – |
| 087 | 3 | 2↻(7)→13, 3↻(5)→13, 7↻(3)→11 | 1. adım 7↻ yerine 2↻ (+2) ✓ | 1. 7↻ ⇒ 1↻ | 1 / 0 | – | – |
| 088 | 3 | 3↺(7)→11, 3↻(4)→11, 4↻(5)→9 | 1. adım 4↻ yerine 3↺ (+2) ✓ | 1. 4↻ ⇒ 7↺ | 1 / 0 | – | – |
| 089 | 4 | 1↺(3)→12, 6↺(6)→10, 6↻(8)→12, 7↻(7)→12 | 4. adım 2↺ yerine 1↺ (+2) ✓ | 1. 6↺ ⇒ 5↺ | 3 / 2 | 5 | 2 |
| 090 | 3 | 3↺(5)→11, 4↺(7)→13, 7↺(3)→13 | 1. adım 3↺ yerine 7↺ (+2) ✓ | 1. 3↺ ⇒ 4↻ | 0 / 1 | – | – |
| 091 | 3 | 1↻(3)→12, 6↻(5)→12, 7↺(4)→10 | 1. adım 7↺ yerine 1↻ (+2) ✓ | 1. 7↺ ⇒ 3↻ | 1 / 0 | – | – |
| 092 | 4 | 3↺(6)→12, 3↻(3)→11, 4↺(4)→10, 7↺(3)→11 | 1. adım 4↺ yerine 3↺ (+2) ✓ | 1. 4↺ ⇒ 5↻ | 1 / 0 | – | – |
| 093 | 4 | 5↺(6)→9, 5↻(5)→9, 6↺(5)→11, 7↻(5)→11 | 1. adım 5↺ yerine 6↺ (+2) ✓ | 1. 5↺ ⇒ 4↻ | 0 / 0 | – | – |
| 094 | 3 | 6↺(4)→14, 6↻(3)→12, 7↻(5)→14 | 1. adım 6↻ yerine 7↻ (+2) ✓ | 1. 6↻ ⇒ 5↺ | 2 / 0 | 9 | 1 |
| 095 | 3 | 6↻(3)→11, 7↺(1)→9, 7↻(2)→11 | 1. adım 7↺ yerine 6↻ (+2) ✓ | 1. 7↺ ⇒ 6↺ | 1 / 1 | – | – |
| 096 | 3 | 4↺(8)→12, 5↺(8)→10, 7↺(6)→12 | 1. adım 5↺ yerine 4↺ (+2) ✓ | 1. 5↺ ⇒ 3↺ | 1 / 0 | – | – |
| 097 | 4 | 1↺(4)→12, 2↺(8)→12, 6↻(2)→10, 7↻(3)→10 | 1. adım 6↻ yerine 2↺ (+2) ✓ | 1. 6↻ ⇒ 3↺ | 0 / 0 | – | – |
| 098 | 3 | 1↺(6)→13, 2↺(3)→11, 7↻(1)→13 | 1. adım 2↺ yerine 1↺ (+2) ✓ | 1. 2↺ ⇒ 3↺ | 0 / 0 | – | – |
| 099 | 4 | 2↺(3)→11, 6↺(2)→13, 7↺(1)→11, 7↻(1)→13 | 1. adım 2↺ yerine 7↻ (+2) ✓ | 2. 7↺ ⇒ 5↻ | 0 / 0 | – | – |
| 100 | 4 | 1↻(6)→12, 3↺(3)→12, 7↺(5)→10, 7↻(5)→10 | 1. adım 7↺ yerine 1↻ (+2) ✓ | 1. 7↺ ⇒ 4↻ | 2 / 0 | 3 | 2 |
| 101 | 4 | 1↻(2)→12, 5↺(5)→12, 6↺(5)→10, 7↺(7)→10 | 1. adım 6↺ yerine 5↺ (+2) ✓ | 1. 6↺ ⇒ 5↻ | 1 / 0 | – | – |
| 102 | 6 | 1↺(5)→14, 1↻(3)→14, 2↺(6)→14, 4↺(5)→14, 6↺(5)→12, 7↻(5)→14 | 1. adım 6↺ yerine 1↺ (+2) ✓ | 1. 6↺ ⇒ 5↺ | 1 / 0 | 7 | 1 |
| 103 | 3 | 4↺(3)→11, 6↻(5)→13, 7↻(5)→11 | 1. adım 4↺ yerine 6↻ (+2) ✓ | 1. 4↺ ⇒ 1↻ | 2 / 0 | – | – |
| 104 | 3 | 4↻(8)→12, 6↻(6)→12, 7↻(4)→14 | 1. adım 4↻ yerine 7↻ (+2) ✓ | 1. 4↻ ⇒ 2↻ | 2 / 1 | 3 | 4 |
| 105 | 4 | 2↺(6)→13, 6↺(8)→15, 7↺(6)→15, 7↻(6)→15 | 1. adım 2↺ yerine 7↺ (+2) ✓ | 1. 2↺ ⇒ 6↻ | 2 / 0 | 12 | 2 |
| 106 | 3 | 1↺(7)→13, 5↻(2)→11, 7↻(4)→13 | 3. adım 6↺ yerine 1↻ (+2) ✓ | 1. 5↻ ⇒ 3↺ | 2 / 0 | – | – |
| 107 | 4 | 1↻(6)→14, 2↻(5)→16, 6↺(2)→14, 7↻(4)→16 | 1. adım 1↻ yerine 2↻ (+2) ✓ | 1. 1↻ ⇒ 3↺ | 2 / 0 | 9 | 1 |
| 108 | 4 | 2↺(7)→12, 6↺(7)→14, 7↺(7)→14, 7↻(6)→12 | 1. adım 2↺ yerine 6↺ (+2) ✓ | 1. 2↺ ⇒ 6↻ | 3 / 0 | 7 | 1 |
| 109 | 3 | 3↺(3)→7, 4↺(3)→9, 6↺(3)→9 | 1. adım 3↺ yerine 4↺ (+2) ✓ | 1. 3↺ ⇒ 5↺ | 0 / 0 | – | – |
| 110 | 2 | 1↻(7)→10, 7↻(3)→8 | 1. adım 7↻ yerine 1↻ (+2) ✓ | 1. 7↻ ⇒ 6↺ | 1 / 0 | – | – |
| 111 | 3 | 2↺(4)→8, 3↺(4)→10, 5↺(1)→8 | 1. adım 2↺ yerine 3↺ (+2) ✓ | 1. 2↺ ⇒ 3↻ | 1 / 1 | – | – |
| 112 | 3 | 4↻(6)→9, 6↻(8)→11, 7↻(7)→9 | 1. adım 4↻ yerine 6↻ (+2) ✓ | 1. 4↻ ⇒ 3↻ | 4 / 0 | – | – |
| 113 | 4 | 1↺(5)→10, 2↺(3)→8, 6↺(2)→8, 6↻(2)→10 | 1. adım 2↺ yerine 1↺ (+2) ✓ | 1. 2↺ ⇒ 3↻ | 0 / 0 | – | – |
| 114 | 4 | 3↺(6)→11, 5↻(4)→11, 7↺(5)→9, 7↻(4)→11 | 1. adım 7↺ yerine 3↺ (+2) ✓ | 1. 7↺ ⇒ 6↻ | 2 / 1 | – | – |
| 115 | 2 | 6↺(3)→9, 7↻(3)→11 | 1. adım 6↺ yerine 7↻ (+2) ✓ | 2. 6↺ ⇒ 3↻ | 3 / 1 | – | – |
| 116 | 4 | 3↻(7)→9, 4↻(5)→11, 5↻(5)→9, 7↻(6)→11 | 1. adım 3↻ yerine 4↻ (+2) ✓ | 1. 3↻ ⇒ 1↺ | 1 / 1 | – | – |
| 117 | 2 | 4↻(6)→12, 5↺(3)→10 | 1. adım 5↺ yerine 4↻ (+2) ✓ | 1. 5↺ ⇒ 3↻ | 3 / 0 | – | – |
| 118 | 4 | 2↻(6)→9, 3↺(1)→9, 4↻(2)→7, 5↺(1)→9 | 1. adım 4↻ yerine 3↺ (+2) ✓ | 1. 4↻ ⇒ 2↺ | 1 / 0 | – | – |
| 119 | 3 | 5↺(5)→10, 7↺(7)→10, 7↻(7)→8 | 1. adım 7↻ yerine 5↺ (+2) ✓ | 1. 7↻ ⇒ 6↻ | 2 / 1 | – | – |
| 120 | 3 | 1↻(1)→12, 3↻(4)→12, 5↺(5)→10 | 1. adım 5↺ yerine 1↻ (+2) ✓ | 1. 5↺ ⇒ 2↻ | 1 / 0 | – | – |
| 121 | 2 | 3↻(3)→11, 6↻(4)→9 | 7. adım 7↺ yerine 6↻ (+2) ✓ | 1. 6↻ ⇒ 4↺ | 1 / 2 | – | – |
| 122 | 2 | 5↻(5)→10, 6↻(5)→12 | 1. adım 5↻ yerine 6↻ (+2) ✓ | 1. 5↻ ⇒ 6↺ | 3 / 0 | – | – |
| 123 | 3 | 1↺(6)→11, 5↻(3)→11, 6↻(3)→9 | 1. adım 6↻ yerine 1↺ (+2) ✓ | 1. 6↻ ⇒ 2↺ | 1 / 1 | – | – |
| 124 | 3 | 2↻(6)→12, 6↺(5)→10, 7↻(5)→12 | 1. adım 6↺ yerine 2↻ (+2) ✓ | 1. 6↺ ⇒ 1↻ | 4 / 0 | – | – |
| 125 | 3 | 6↻(2)→11, 7↺(2)→11, 7↻(2)→9 | 1. adım 7↻ yerine 6↻ (+2) ✓ | 1. 7↻ ⇒ 3↻ | 1 / 0 | – | – |
| 126 | 4 | 2↺(5)→11, 4↻(4)→13, 6↻(4)→13, 7↻(6)→13 | 9. adım 5↻ yerine 7↺ (+2) ✓ | 1. 2↺ ⇒ 1↻ | 4 / 1 | – | – |
| 127 | 3 | 4↻(7)→9, 5↺(4)→7, 5↻(5)→9 | 1. adım 5↺ yerine 4↻ (+2) ✓ | 1. 5↺ ⇒ 2↺ | 0 / 0 | 6 | 2 |
| 128 | 3 | 4↻(7)→9, 5↻(6)→11, 6↻(5)→11 | 1. adım 4↻ yerine 5↻ (+2) ✓ | 1. 4↻ ⇒ 7↻ | 1 / 0 | 8 | 4 |
| 129 | 3 | 5↺(5)→10, 6↺(3)→10, 6↻(3)→8 | 1. adım 6↻ yerine 5↺ (+2) ✓ | 1. 6↻ ⇒ 1↺ | 0 / 1 | 3 | 2 |
| 130 | 3 | 1↻(5)→8, 2↻(7)→10, 3↻(5)→8 | 1. adım 1↻ yerine 2↻ (+2) ✓ | 1. 1↻ ⇒ 6↻ | 1 / 0 | 7 | 1 |
| 131 | 4 | 2↺(5)→13, 4↺(4)→11, 5↻(2)→11, 6↺(2)→11 | 1. adım 4↺ yerine 2↺ (+2) ✓ | 2. 5↻ ⇒ 4↺ | 1 / 0 | 6 | 2 |
| 132 | 4 | 2↺(5)→7, 4↺(2)→7, 5↺(2)→9, 6↻(2)→7 | 1. adım 2↺ yerine 5↺ (+2) ✓ | 1. 2↺ ⇒ 3↻ | 0 / 0 | 4 | 2 |
| 133 | 3 | 1↺(4)→14, 2↺(5)→12, 6↺(2)→14 | 1. adım 2↺ yerine 1↺ (+2) ✓ | 1. 2↺ ⇒ 4↻ | 0 / 1 | 11 | 1 |
| 134 | 5 | 1↺(4)→9, 1↻(4)→11, 4↻(4)→9, 5↻(5)→11, 6↻(6)→11 | 1. adım 1↺ yerine 5↻ (+2) ✓ | 1. 1↺ ⇒ 2↻ | 1 / 0 | 7 | 1 |
| 135 | 4 | 5↺(6)→13, 5↻(4)→11, 6↺(7)→13, 6↻(6)→13 | 1. adım 5↻ yerine 6↺ (+2) ✓ | 1. 5↻ ⇒ 1↻ | 3 / 1 | 6 | 3 |
| 136 | 4 | 2↺(4)→10, 3↺(7)→10, 5↺(5)→8, 6↺(3)→8 | 1. adım 5↺ yerine 2↺ (+2) ✓ | 1. 5↺ ⇒ 1↺ | 1 / 1 | – | – |
| 137 | 3 | 2↺(3)→11, 4↺(7)→10, 5↺(4)→11 | 1. adım 4↺ yerine 2↺ (+1) ✓ | 1. 4↺ ⇒ 1↺ | 0 / 2 | – | – |
| 138 | 3 | 1↺(6)→11, 3↻(2)→11, 6↻(2)→9 | 1. adım 6↻ yerine 1↺ (+2) ✓ | 1. 6↻ ⇒ 2↺ | 0 / 1 | – | – |
| 139 | 4 | 1↻(5)→9, 4↻(7)→11, 6↺(4)→11, 7↺(4)→9 | 1. adım 1↻ yerine 4↻ (+2) ✓ | 1. 1↻ ⇒ 2↺ | 0 / 0 | – | – |
| 140 | 3 | 4↻(5)→9, 5↻(6)→11, 6↺(3)→9 | 1. adım 4↻ yerine 5↻ (+2) ✓ | 2. 6↺ ⇒ 5↺ | 1 / 0 | – | – |
| 141 | 3 | 4↻(3)→11, 6↻(2)→9, 7↻(2)→13 | 1. adım 6↻ yerine 7↻ (+4) ✓ | 1. 6↻ ⇒ 2↻ | 2 / 0 | – | – |
| 142 | 3 | 4↺(6)→10, 4↻(5)→12, 6↺(6)→15 | 1. adım 4↺ yerine 6↺ (+5) ✓ | 1. 4↺ ⇒ 2↻ | 1 / 0 | – | – |
| 143 | 4 | 3↺(4)→10, 3↻(4)→12, 5↺(5)→18, 6↺(4)→10 | 1. adım 3↺ yerine 5↺ (+8) ✓ | 1. 3↺ ⇒ 4↻ | 2 / 2 | – | – |
| 144 | 3 | 3↺(4)→12, 4↺(5)→14, 6↺(5)→18 | 1. adım 3↺ yerine 6↺ (+6) ✓ | 1. 3↺ ⇒ 1↻ | 0 / 1 | – | – |
| 145 | 3 | 1↻(6)→11, 6↺(3)→9, 6↻(3)→11 | 8. adım 7↻ yerine 4↺ (+2) ✓ | 1. 6↺ ⇒ 5↺ | 2 / 0 | 5 | 1 |
| 146 | 3 | 3↻(6)→12, 4↻(5)→10, 6↺(2)→12 | 1. adım 4↻ yerine 6↺ (+2) ✓ | 1. 4↻ ⇒ 7↺ | 0 / 1 | 9 | 1 |
| 147 | 3 | 5↻(4)→13, 7↺(4)→13, 7↻(5)→11 | 1. adım 7↻ yerine 5↻ (+2) ✓ | 1. 7↻ ⇒ 4↻ | 2 / 1 | 10 | 1 |
| 148 | 3 | 3↺(5)→9, 5↻(7)→11, 6↺(6)→11 | 1. adım 3↺ yerine 5↻ (+2) ✓ | 1. 3↺ ⇒ 2↻ | 3 / 0 | 2 | 2 |
| 149 | 4 | 2↻(3)→10, 3↻(6)→12, 5↻(4)→10, 7↺(3)→10 | 1. adım 2↻ yerine 3↻ (+2) ✓ | 1. 2↻ ⇒ 3↺ | 1 / 0 | 5 | 2 |
| 150 | 3 | 1↻(6)→13, 3↻(8)→11, 4↻(5)→15 | 1. adım 3↻ yerine 4↻ (+4) ✓ | 1. 3↻ ⇒ 5↻ | 2 / 2 | 4 | 4 |
| 151 | 4 | 1↺(6)→13, 3↺(4)→11, 4↺(4)→11, 6↺(5)→11 | 2. adım 5↻ yerine 7↺ (+2) ✓ | 1. 3↺ ⇒ 5↻ | 1 / 1 | 8 | 2 |
| 152 | 2 | 3↻(8)→12, 7↻(6)→10 | 1. adım 7↻ yerine 3↻ (+2) ✓ | 1. 7↻ ⇒ 2↺ | 2 / 1 | 1 | 3 |
| 153 | 2 | 6↻(2)→13, 7↻(3)→15 | 1. adım 6↻ yerine 7↻ (+2) ✓ | 1. 6↻ ⇒ 4↺ | 2 / 1 | 6 | 1 |
| 154 | 4 | 2↻(5)→12, 4↻(7)→10, 5↺(5)→10, 7↺(4)→12 | 1. adım 4↻ yerine 2↻ (+2) ✓ | 2. 5↺ ⇒ 6↺ | 1 / 2 | – | – |
| 155 | 2 | 1↻(4)→13, 7↺(7)→11 | 1. adım 7↺ yerine 1↻ (+2) ✓ | 1. 7↺ ⇒ 4↻ | 1 / 0 | 8 | 1 |
| 156 | 4 | 2↺(5)→12, 3↺(5)→14, 4↺(7)→14, 6↺(6)→12 | 1. adım 2↺ yerine 3↺ (+2) ✓ | 1. 2↺ ⇒ 1↻ | 3 / 0 | – | – |
| 157 | 2 | 4↻(4)→16, 7↺(1)→14 | 1. adım 7↺ yerine 4↻ (+2) ✓ | 1. 7↺ ⇒ 5↻ | 3 / 0 | 7 | 2 |
| 158 | 2 | 5↻(2)→13, 7↻(2)→11 | 1. adım 7↻ yerine 5↻ (+2) ✓ | 1. 7↻ ⇒ 2↻ | 0 / 0 | – | – |
| 159 | 3 | 4↺(8)→12, 4↻(4)→14, 6↺(4)→14 | 3. adım 7↻ yerine 5↻ (+2) ✓ | 1. 4↺ ⇒ 3↻ | 1 / 2 | 7 | 1 |
| 160 | 4 | 2↺(6)→15, 2↻(2)→13, 6↺(5)→14, 7↺(6)→15 | 1. adım 2↻ yerine 6↺ (+1) ✓ | 1. 2↻ ⇒ 1↺ | 1 / 0 | – | – |
| 161 | 3 | 2↺(5)→13, 4↻(2)→17, 6↻(2)→15 | 1. adım 2↺ yerine 4↻ (+4) ✓ | 1. 2↺ ⇒ 1↻ | 2 / 0 | – | – |
| 162 | 5 | 1↻(5)→16, 4↺(5)→14, 6↺(4)→18, 7↺(3)→16, 7↻(3)→14 | 1. adım 4↺ yerine 1↻ (+2) ✓ | 2. 7↻ ⇒ 5↻ | 2 / 1 | 6 | 1 |

## 109–162 · Kısıtların en kısa çözüme etkisi

Her karşılaştırma özgün bölümden başlar. Engellerin tümünü kaldırarak ve tek
yönlü eklemleri **tek tek** serbest bırakarak BFS yeniden çalıştırıldı.
Örneğin **3↺ → 8**, yalnızca sola dönen üçüncü ekleme sağa dönme izni verilince
sekiz hamlenin yeterli olduğunu gösterir. **Yıldızsız** sütununda yıldız ve varsa
son bağlantı koşulu birlikte kaldırıldı. Hedef değiştiğinde, özgün aramada yeni
koşulu sağlayan ilk konum en az hamleyi verir. Bu değişiklik yalnızca oyunun
daha erken bitmesini sağlayabilir. Tüm örnekler ilgili kurallarla yeniden oynandı.
Çizgi, bölümde o kısıtın bulunmadığını gösterir.

| No | Özgün | Engelsiz | Serbest eklem → en az hamle | Yıldızsız |
|---|---:|---:|---|---:|
| 109 | 7 | 5 | – | – |
| 110 | 8 | 6 | – | – |
| 111 | 8 | – | 2↺ → 4 | – |
| 112 | 9 | 7 | – | 1 |
| 113 | 8 | – | – | 4 |
| 114 | 9 | 6 | – | – |
| 115 | 9 | 7 | 5↺ → 6 | – |
| 116 | 9 | 4 | 5↻ → 3 | – |
| 117 | 10 | 6 | 7↻ → 7 | – |
| 118 | 7 | – | – | – |
| 119 | 8 | 4 | – | – |
| 120 | 10 | – | 5↺ → 7 | – |
| 121 | 9 | 8 | – | – |
| 122 | 10 | – | – | – |
| 123 | 9 | – | – | – |
| 124 | 10 | 8 | 6↺ → 9 | – |
| 125 | 9 | – | – | – |
| 126 | 11 | 9 | – | – |
| 127 | 7 | – | – | 1 |
| 128 | 9 | 5 | – | 8 |
| 129 | 8 | – | – | 3 |
| 130 | 8 | 6 | – | 7 |
| 131 | 11 | 7 | – | 6 |
| 132 | 7 | – | – | 4 |
| 133 | 12 | 10 | – | 8 |
| 134 | 9 | 7 | – | 6 |
| 135 | 11 | 7 | – | 5 |
| 136 | 8 | – | – | 1 |
| 137 | 10 | 8 | – | – |
| 138 | 9 | 7 | 6↻ → 7 | 6 |
| 139 | 9 | 5 | – | 2 |
| 140 | 9 | 7 | – | 5 |
| 141 | 9 | 7 | 7↻ → 8 | – |
| 142 | 10 | 8 | 6↺ → 9 | – |
| 143 | 10 | 8 | 5↺ → 7 | – |
| 144 | 12 | 8 | 6↺ → 7 | – |
| 145 | 9 | 7 | – | 4 |
| 146 | 10 | 6 | – | 7 |
| 147 | 11 | 9 | – | 9 |
| 148 | 9 | 7 | – | 2 |
| 149 | 10 | 8 | – | 2 |
| 150 | 11 | 9 | 4↻ → 7 | 1 |
| 151 | 11 | 7 | – | 8 |
| 152 | 10 | 6 | – | 1 |
| 153 | 13 | 11 | 2↻ → 11 | 6 |
| 154 | 10 | 8 | 5↺ → 5 | – |
| 155 | 11 | 9 | – | 5 |
| 156 | 12 | 10 | 2↺ → 7 | – |
| 157 | 14 | 6 | 3↺ → 12 | 7 |
| 158 | 11 | 9 | 3↺ → 8 | – |
| 159 | 12 | 10 | 3↻ → 10 | 1 |
| 160 | 13 | 11 | 3↻ → 8 | – |
| 161 | 13 | 9 | 4↻ → 4 | – |
| 162 | 14 | 8 | 6↺ → 12 | 4 |

## Benzerlik ve tekrar

Her karşılaştırma ayna simetrisini hesaba katar. Geometri karşılaştırması dört
dönüşü de içerir. Renkler, metinler ve bölüm numaraları karşılaştırmaya girmez.

- Alan ve hedefler yok sayıldığında bile başlangıç zincirinin kıvrımları aynı olanlar · 001/002.
- Başlangıç zinciri, çalışma alanı ve hedef çerçevesi aynı olanlar · eşleşme yok.
- Engel hücreleri de aynı olanlar · eşleşme yok.
- İlk seçimler ve en kısa toplam maliyetler aynı olanlar · eşleşme yok.
- En az bir en kısa hamle dizisi ortak olanlar · 002/003 (hedef farklı, geçişler farklı).
- Tüm en kısa eklem ve yön dizileri aynı olanlar · 002/003.
- Başlangıçtan erişilen tüm yasal geçişler ve kazanan durumlar aynı olanlar · eşleşme yok.

Ortak dizi kontrolünde iki bölümün en kısa yolları eşzamanlı tarandı.
Hedef kontrolü alan boyutunu, çerçeveyi, yıldızı ve son bağlantı yönünü kapsar.
Her eklemin numarası korunur, yansımada sağ ve sol birlikte değiştirilir.
Son iki kontrol için en kısa hamle dizilerinin ve tüm geçişlerin sabit BFS
sırasındaki SHA-256 özetleri karşılaştırılır. 002 ve 003'te en kısa yollar
aynalandığında eşleşir. 002'de 10, 003'te 27 duruma erişilir. 003'te zincir
bir paket daha uzundur ve çerçeve birden fazla son şekle izin verir.

Örnekler en kısa yol olduğundan hiçbirinde aynı duruma dönüş ya da çıkarılabilir
bir hamle dizisi yoktur. 006–007, 010, 013–014, 031, 036, 043–044, 049, 052–054, 056–058, 062, 068, 080, 084, 089, 115, 119, 129, 135, 137–138, 143–144, 146–147, 150, 152–154, 159, 162 numaralı bölümlerde aynı eklemi art arda
çevirmeden en kısa uzunluğa ulaşmak mümkün değildir. Bu kontrol, en kısa
yollar üzerinde bir önceki eklemin tekrar seçilmesi yasaklanarak yapıldı.

## İlk sürümden izlenen üç risk

**006 · Havadan geçiş.** En kısa yolun ilk dönüşü 2↻. Son paketin ızgaradaki dönüş yayı (4, 1) engelinin merkezinden geçer. İniş (4, 3) hücresinde olduğundan hamle geçerli. Oyuncunun kaldırma efektinden bu ayrımı çıkarıp çıkarmadığı sınanmalı.

**014 · Bir adım geri.** Başlangıçta altı paket çerçevede, yıldız boş. 3 olası ilk hamlenin her biri en az 2 paketi dışarı çıkarıyor. 2↺ hamlesi 5↺ için yer açar. İlk bakışta tamamlanmış görünen düzenden vazgeçmenin anlaşılabilirliği sınanmalı.

**016 · Son teslimat.** İlk hamlelerin toplam maliyeti 1↻→10, 5↺→8, 5↻→10. 15. bölüm yedi hamlede altı yoldan çözülebiliyor. Burada en az 8 hamle gerekiyor ve bu uzunlukta 3 yol var. Örnek yolda 4 adımda tek ileri seçenek kalıyor. Çıkmaz yok. Ucu ters yönde çevirmenin bedelinin öngörülebilirliği oyuncuyla sınanmalı.

Otomatik doğrulama çözülebilirliği gösterir. İnsanlar için zorluk dengesi,
ipuçları ve dokunmatik kullanım ayrıca oyun testinde değerlendirilmelidir.

Raporu yeniden üretmek için proje kökünde şu komutu çalıştırın.

```powershell
Godot_v4.7.2-stable_win64_console.exe --headless --fixed-fps 60 --path . -s res://tests/core_tests.gd
```
