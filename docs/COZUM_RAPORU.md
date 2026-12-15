# KIVRIM KARGO · v0.4.0 · Çözüm ve karar analizi

Godot 4.7.2-stable (official) ile 108/108 bölüm doğrulandı. BFS toplam 21443 ayrı durum inceledi.
Her bölümden bir en kısa çözüm seçildi ve bu çözümler gerçek oyun kodunda
toplam 908 hamlede yeniden oynandı. Başlangıçtan
erişilen tüm durumlarda 286208 yön ve eklem seçiminin önizlemesi, hamle sonucu
ve geri alma davranışı denetlendi. Dönüş ve yansımalar hesaba katıldığında
aynı düzeni tekrarlayan bölüm bulunmadı.

**108 bölümün tamamı korundu.** Her bölüm için v0.3.0 (`9cf73c0`) ile
karşılaştırılan JSON özeti, altı BFS ölçümü, örnek çözüm, tüm erişilebilir
konumlar, geçerli hamleler ve kazanma durumları aynı kaldı. JSON özetinde
satır sonları eşitlendi. İlk 54 bölümün önceki sürümden gelen referansı
[`levels_v2.tsv`](../tests/fixtures/levels_v2.tsv), kalan 54 bölümün referansı
[`levels_v3.tsv`](../tests/fixtures/levels_v3.tsv) dosyasında.

İpuçları başlangıçta, her geçerli ilk hamleden sonra ve örnek yolların
devamında sınandı. Önerilen 1179 hamlenin her biri kalan en az hamle sayısını
bir azalttı. Denenen her konumda önerilen eklem ve yön v0.3.0 ile aynı.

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

Örneklerin her biri en az hamlede kazanır. Eklemler sabit paketten başlayarak
oyunda ve bu tabloda 1'den, kodda 0'dan sayılır. ↻ sağa, ↺ sola 90° dönüşü gösterir.

Aynı son düzene farklı yollardan ulaşılabilir. Tabloda en az hamlede ulaşılan
düzen sayısı ile hamle sınırı olmadan ulaşılan toplam düzen sayısı ayrı verildi.
**Şekil** sütunu paket sırasını göz ardı ederek farklı dolu hücre kümelerini sayar.
Çözücü hedefe ulaştığı dalda yeni hamle aramaz. Kazanılan durumlardan geriye doğru
yapılan taramada geri alma ya da yeniden başlatma gerektiren çıkmaz bulunmadı.

## 055–108 · Son altı rota

Bu rotalarda 14141 ayrı duruma erişildi ve 551 çözüm hamlesi oyun koduyla
yeniden oynandı. **54/54** bölümde farklı bir eklemi çevirmek en kısa
çözümü uzatıyor. Bu fark 54 bölümde ilk hamlede görülüyor.

Örnek yollarda 54 bölümde daha uzun seçeneği izleyip o seçimin en kısa
devamını önceki konumlara dönmeden oynamak mümkün. 54 bölümde bir
eklemi çevirmek sonraki hamleye yer açıyor.

Hamle sütunu rotadaki en kısa çözümlerin aralığını, durum sütunu taranan
toplam konum sayısını verir. Diğer sütunlar o özelliği taşıyan bölüm sayısıdır.
**Seçim** farklı eklem maliyetini, **sıra** sonraki hamleye alan açmayı,
**ok** yönlü teslimatı, **çoklu şekil** farklı hücre kümelerinde bitirebilmeyi gösterir.

| Rota · Bölümler | Hamle | Durum | Seçim | Yanıltıcı açılış | Zorunlu çıkış | Sıra | Ok | Çoklu şekil |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| 07 · 055–063 | 7–10 | 2169 | 9 | 3 | 9 | 9 | 2 | 7 |
| 08 · 064–072 | 7–11 | 2399 | 9 | 7 | 9 | 9 | 0 | 4 |
| 09 · 073–081 | 9–12 | 2510 | 9 | 7 | 9 | 9 | 9 | 5 |
| 10 · 082–090 | 9–11 | 2567 | 9 | 9 | 9 | 9 | 2 | 7 |
| 11 · 091–099 | 9–12 | 2444 | 9 | 6 | 9 | 9 | 1 | 8 |
| 12 · 100–108 | 10–14 | 2052 | 9 | 4 | 9 | 9 | 6 | 7 |

**Yanıltıcı açılış.** Bu rotalardaki 36 bölümde bir ilk hamle, en kısa yolların tüm
başlangıçlarından daha çok paketi çerçeveye yerleştirdiği hâlde çözümü uzatıyor.
090. bölümde 4↺ ile 7 paket içeride ve toplam 13 hamle gerekiyor. 3↺ ile 5 paket içeride kalıyor ve çözüm 11 hamle sürüyor. Bu durum 056, 059–060, 064, 066–070, 072–073, 075–080, 082–092, 094–095, 097–098, 100, 102, 105–106 numaralı bölümlerde görülüyor.

**Zorunlu çıkış.** Çerçevedeki paket sayısını azaltan hamleleri dışarıda
bıraktığımızda 54 bölümde (055–108) hiçbir kazanma durumuna ulaşılamadı.
Bu bölümlerde daha uzun yollar da geçici olarak dışarı açılmayı gerektiriyor.

**108 · Son yıldız.** İlk hamlelerin toplam maliyeti 2↺→12, 6↺→14, 7↺→14, 7↻→12. Tablodaki 2↺ açılışına ek olarak 7↻ 6↻ 2↺ 4↻ 5↺ 2↺ 1↻ 7↺ 6↺ 7↺ 1↺ 2↻ dizisi de 12 hamlede kazanıyor. İki yol da oyun kodunda oynatıldı. Yön koşulu kaldırılırsa 7 hamle yeterli.

## Tüm bölümlerde yön ve sıra kararları

Yönlü teslimat 30 bölümde kullanılıyor. Son bağlantı
koşulu 30 bölümde yıldızdaki en az bir yerleşimi eliyor. Yıldız korunup
ok kaldırılınca 30 bölüm daha az hamleyle çözülebiliyor.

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
Son sütun ok kaldırılıp yıldız korunduğunda gereken en az hamle sayısıdır.
Çizgi, ilgili gözlemin bulunmadığını veya o bölümde ok olmadığını gösterir.

| No | Seçenek | İlk hamle (içeride) → toplam | Başka eklem seçilirse | Açılan hamle | Tek / tekrar | Oksuz |
|---|---:|---|---|---|---:|---:|
| 001 | 3 | 1↻(2)→2, 2↺(2)→2, 2↻(3)→1 | 1. adım 2↻ yerine 1↻ (+1) ✓ | – | 0 / 0 | – |
| 002 | 3 | 1↺(2)→2, 2↺(2)→4, 2↻(1)→2 | 1. adım 1↺ yerine 2↺ (+2) ✓ | – | 0 / 0 | – |
| 003 | 3 | 1↻(2)→2, 2↺(2)→2, 2↻(3)→3 | 1. adım 1↻ yerine 2↻ (+1) ✓ | – | 0 / 0 | – |
| 004 | 4 | 2↺(3)→3, 3↺(4)→5, 4↺(2)→3, 4↻(2)→5 | 1. adım 2↺ yerine 3↺ (+2) ✓ | 1. 2↺ ⇒ 3↻ | 0 / 0 | – |
| 005 | 3 | 3↻(3)→4, 4↺(1)→3, 4↻(2)→4 | 1. adım 4↺ yerine 3↻ (+1) ✓ | 1. 4↺ ⇒ 1↻ | 0 / 0 | – |
| 006 | 3 | 1↻(1)→5, 2↻(3)→3, 3↺(3)→5 | 2. adım 2↻ yerine 4↻ (+1) ✓ | 2. 2↻ ⇒ 1↺ | 0 / 1 | – |
| 007 | 4 | 1↺(3)→5, 1↻(1)→6, 3↻(1)→5, 4↻(1)→4 | 1. adım 4↻ yerine 1↺ (+1) ✓ | 2. 4↻ ⇒ 1↺ | 0 / 1 | – |
| 008 | 3 | 2↺(2)→3, 4↺(2)→4, 4↻(3)→3 | 1. adım 2↺ yerine 4↺ (+1) ✓ | 1. 2↺ ⇒ 1↻ | 0 / 0 | – |
| 009 | 2 | 1↻(3)→5, 2↻(3)→4 | 1. adım 2↻ yerine 1↻ (+1) ✓ | 1. 2↻ ⇒ 4↺ | 0 / 0 | – |
| 010 | 4 | 1↺(2)→7, 1↻(3)→7, 2↻(4)→5, 4↻(4)→5 | 1. adım 2↻ yerine 1↻ (+2) ✓ | 2. 4↻ ⇒ 3↻ | 3 / 1 | – |
| 011 | 4 | 1↺(4)→4, 2↺(3)→4, 3↻(3)→6, 5↻(2)→4 | 1. adım 1↺ yerine 3↻ (+2) ✓ | 1. 1↺ ⇒ 4↻ | 1 / 1 | – |
| 012 | 4 | 2↺(3)→7, 2↻(3)→7, 3↺(6)→5, 5↺(4)→7 | 5. adım 5↻ yerine 4↻ (+1) ✓ | 1. 3↺ ⇒ 1↻ | 1 / 0 | – |
| 013 | 2 | 3↻(5)→8, 5↻(3)→6 | 1. adım 5↻ yerine 3↻ (+2) ✓ | 1. 5↻ ⇒ 1↻ | 2 / 1 | – |
| 014 | 3 | 1↻(4)→9, 2↺(4)→7, 3↺(3)→9 | 1. adım 2↺ yerine 3↺ (+2) ✓ | 1. 2↺ ⇒ 5↺ | 1 / 2 | – |
| 015 | 2 | 2↺(4)→7, 5↺(3)→9 | 1. adım 2↺ yerine 5↺ (+2) ✓ | 1. 2↺ ⇒ 4↻ | 0 / 0 | – |
| 016 | 3 | 1↻(1)→10, 5↺(4)→8, 5↻(4)→10 | 1. adım 5↺ yerine 1↻ (+2) ✓ | 1. 5↺ ⇒ 1↺ | 4 / 0 | – |
| 017 | 3 | 1↻(3)→7, 5↺(4)→7, 5↻(5)→5 | 1. adım 5↻ yerine 1↻ (+2) ✓ | 1. 5↻ ⇒ 2↻ | 1 / 0 | – |
| 018 | 4 | 1↻(1)→7, 3↺(4)→5, 3↻(4)→5, 4↺(5)→7 | 1. adım 3↺ yerine 1↻ (+2) ✓ | 1. 3↺ ⇒ 4↻ | 1 / 0 | – |
| 019 | 2 | 4↺(1)→6, 5↻(3)→7 | 1. adım 4↺ yerine 5↻ (+1) ✓ | 1. 4↺ ⇒ 3↻ | 0 / 0 | – |
| 020 | 2 | 2↺(3)→6, 3↺(3)→8 | 3. adım 3↺ yerine 4↻ (+2) ✓ | 1. 2↺ ⇒ 4↻ | 1 / 0 | – |
| 021 | 5 | 1↺(1)→8, 1↻(4)→8, 3↺(3)→8, 4↺(3)→6, 5↺(5)→8 | 1. adım 4↺ yerine 1↻ (+2) ✓ | 1. 4↺ ⇒ 3↻ | 1 / 0 | – |
| 022 | 4 | 1↻(4)→6, 4↺(1)→5, 5↺(2)→6, 6↺(4)→6 | 1. adım 4↺ yerine 1↻ (+1) ✓ | 1. 4↺ ⇒ 5↻ | 0 / 0 | – |
| 023 | 3 | 1↺(5)→6, 4↺(6)→6, 5↺(4)→8 | 1. adım 1↺ yerine 5↺ (+2) ✓ | 1. 1↺ ⇒ 6↺ | 2 / 0 | – |
| 024 | 5 | 1↺(7)→9, 1↻(2)→9, 3↺(3)→9, 5↻(4)→9, 6↻(4)→7 | 2. adım 4↺ yerine 6↻ (+2) ✓ | 1. 6↻ ⇒ 4↺ | 2 / 0 | – |
| 025 | 4 | 1↺(4)→8, 1↻(3)→8, 2↻(2)→6, 3↻(3)→6 | 1. adım 2↻ yerine 1↻ (+2) ✓ | 2. 2↻ ⇒ 1↺ | 0 / 1 | – |
| 026 | 3 | 5↺(5)→7, 5↻(5)→9, 6↻(5)→9 | 1. adım 5↺ yerine 6↻ (+2) ✓ | 1. 5↺ ⇒ 4↺ | 2 / 0 | – |
| 027 | 3 | 3↺(3)→9, 4↺(3)→7, 6↺(3)→9 | 1. adım 4↺ yerine 3↺ (+2) ✓ | 1. 4↺ ⇒ 6↻ | 0 / 0 | – |
| 028 | 3 | 1↺(3)→9, 4↻(3)→7, 6↻(5)→9 | 1. adım 4↻ yerine 6↻ (+2) ✓ | 1. 4↻ ⇒ 5↺ | 0 / 0 | – |
| 029 | 4 | 1↺(4)→8, 5↺(3)→8, 6↺(3)→6, 7↺(5)→8 | 2. adım 5↻ yerine 6↺ (+2) ✓ | 1. 6↺ ⇒ 5↻ | 2 / 0 | – |
| 030 | 5 | 1↺(1)→10, 1↻(4)→10, 3↻(6)→10, 5↺(2)→8, 7↺(3)→10 | 1. adım 5↺ yerine 3↻ (+2) ✓ | 1. 5↺ ⇒ 7↻ | 1 / 1 | – |
| 031 | 3 | 2↻(3)→7, 3↺(3)→9, 5↺(3)→9 | 1. adım 2↻ yerine 5↺ (+2) ✓ | 1. 2↻ ⇒ 1↺ | 2 / 1 | – |
| 032 | 3 | 4↻(4)→8, 5↺(6)→10, 7↺(5)→10 | 1. adım 4↻ yerine 5↺ (+2) | 1. 4↻ ⇒ 2↺ | 4 / 0 | – |
| 033 | 2 | 1↻(5)→8, 2↻(4)→10 | 1. adım 1↻ yerine 2↻ (+2) ✓ | 1. 1↻ ⇒ 4↻ | 0 / 0 | – |
| 034 | 4 | 1↻(6)→10, 2↺(2)→10, 5↺(3)→8, 6↻(6)→8 | 1. adım 5↺ yerine 1↻ (+2) ✓ | 1. 5↺ ⇒ 7↺ | 2 / 0 | – |
| 035 | 3 | 2↺(7)→11, 4↺(5)→9, 6↺(5)→11 | 1. adım 4↺ yerine 6↺ (+2) ✓ | 1. 4↺ ⇒ 5↻ | 2 / 0 | – |
| 036 | 3 | 5↺(3)→13, 7↺(4)→9, 7↻(4)→11 | 1. adım 7↺ yerine 5↺ (+4) ✓ | 1. 7↺ ⇒ 2↺ | 1 / 1 | – |
| 037 | 3 | 1↺(4)→4, 2↺(6)→6, 3↺(4)→6 | 1. adım 1↺ yerine 2↺ (+2) ✓ | 1. 1↺ ⇒ 5↺ | 0 / 0 | 1 |
| 038 | 4 | 2↻(2)→8, 3↻(4)→8, 4↺(4)→6, 6↺(7)→8 | 1. adım 4↺ yerine 6↺ (+2) ✓ | 1. 4↺ ⇒ 1↻ | 0 / 0 | 1 |
| 039 | 4 | 1↺(6)→8, 3↺(4)→6, 3↻(2)→6, 6↻(2)→8 | 1. adım 3↺ yerine 1↺ (+2) ✓ | 1. 3↺ ⇒ 4↻ | 1 / 0 | – |
| 040 | 5 | 1↺(2)→6, 3↺(3)→8, 4↺(4)→8, 6↺(6)→8, 6↻(7)→8 | 1. adım 1↺ yerine 6↺ (+2) ✓ | 1. 1↺ ⇒ 2↻ | 0 / 0 | 1 |
| 041 | 3 | 5↻(6)→8, 6↺(4)→9, 6↻(5)→10 | 1. adım 5↻ yerine 6↺ (+1) ✓ | 1. 5↻ ⇒ 3↺ | 2 / 0 | – |
| 042 | 4 | 1↺(5)→8, 1↻(1)→10, 5↺(5)→10, 6↺(3)→10 | 1. adım 1↺ yerine 5↺ (+2) ✓ | 1. 1↺ ⇒ 4↻ | 1 / 0 | 5 |
| 043 | 3 | 3↻(6)→11, 6↻(5)→9, 7↻(5)→9 | 1. adım 6↻ yerine 3↻ (+2) ✓ | 1. 6↻ ⇒ 3↺ | 2 / 1 | – |
| 044 | 3 | 2↺(6)→10, 7↺(4)→10, 7↻(3)→8 | 3. adım 4↻ yerine 2↺ (+2) ✓ | 1. 7↻ ⇒ 6↺ | 3 / 1 | 5 |
| 045 | 3 | 1↻(6)→9, 2↻(4)→9, 7↺(2)→11 | 1. adım 1↻ yerine 7↺ (+2) ✓ | 1. 1↻ ⇒ 3↺ | 0 / 2 | – |
| 046 | 4 | 1↻(6)→12, 3↻(4)→10, 6↻(3)→12, 7↻(2)→10 | 2. adım 6↺ yerine 1↺ (+2) ✓ | 1. 3↻ ⇒ 6↺ | 2 / 0 | 5 |
| 047 | 4 | 1↻(1)→9, 4↻(1)→8, 6↻(2)→9, 7↻(2)→10 | 1. adım 4↻ yerine 1↻ (+1) ✓ | 1. 4↻ ⇒ 3↺ | 1 / 0 | – |
| 048 | 3 | 2↺(4)→10, 3↺(5)→10, 5↺(5)→12 | 1. adım 2↺ yerine 5↺ (+2) ✓ | 1. 2↺ ⇒ 7↺ | 3 / 0 | 9 |
| 049 | 4 | 4↺(1)→10, 6↺(3)→12, 7↺(4)→12, 7↻(4)→12 | 1. adım 4↺ yerine 6↺ (+2) ✓ | 1. 4↺ ⇒ 1↻ | 1 / 1 | – |
| 050 | 4 | 1↺(8)→13, 2↺(4)→11, 5↺(3)→13, 7↺(5)→13 | 1. adım 2↺ yerine 7↺ (+2) ✓ | 1. 2↺ ⇒ 6↺ | 2 / 0 | 6 |
| 051 | 4 | 1↺(5)→10, 6↻(3)→12, 7↺(5)→10, 7↻(4)→12 | 1. adım 1↺ yerine 6↻ (+2) ✓ | 2. 7↺ ⇒ 3↻ | 1 / 0 | – |
| 052 | 5 | 1↺(3)→10, 1↻(8)→10, 3↺(1)→10, 7↺(5)→8, 7↻(5)→8 | 1. adım 7↺ yerine 1↺ (+2) ✓ | 1. 7↺ ⇒ 6↺ | 5 / 1 | 5 |
| 053 | 3 | 5↺(6)→11, 6↺(4)→13, 7↻(4)→13 | 1. adım 5↺ yerine 7↻ (+2) ✓ | 1. 5↺ ⇒ 3↻ | 2 / 2 | – |
| 054 | 4 | 3↺(3)→14, 6↺(4)→12, 7↺(4)→12, 7↻(5)→14 | 1. adım 6↺ yerine 3↺ (+2) ✓ | 2. 7↺ ⇒ 2↺ | 1 / 1 | 2 |
| 055 | 3 | 2↻(3)→7, 4↻(3)→9, 6↻(3)→11 | 1. adım 2↻ yerine 6↻ (+4) ✓ | 1. 2↻ ⇒ 1↺ | 0 / 0 | – |
| 056 | 4 | 1↻(1)→11, 3↻(5)→11, 5↻(4)→9, 6↻(4)→9 | 1. adım 5↻ yerine 1↻ (+2) ✓ | 2. 5↻ ⇒ 6↻ | 0 / 2 | – |
| 057 | 4 | 2↻(4)→11, 3↺(4)→9, 4↺(5)→11, 6↻(7)→9 | 1. adım 3↺ yerine 2↻ (+2) ✓ | 1. 3↺ ⇒ 4↻ | 1 / 1 | – |
| 058 | 5 | 2↺(6)→11, 3↺(7)→9, 3↻(4)→11, 5↺(3)→11, 6↺(3)→11 | 1. adım 3↺ yerine 5↺ (+2) ✓ | 1. 3↺ ⇒ 4↻ | 0 / 1 | 5 |
| 059 | 4 | 1↻(6)→12, 2↺(6)→12, 6↻(4)→12, 7↻(4)→10 | 1. adım 7↻ yerine 1↻ (+2) ✓ | 1. 7↻ ⇒ 6↺ | 0 / 0 | – |
| 060 | 3 | 1↺(7)→11, 4↺(4)→10, 6↺(2)→11 | 1. adım 4↺ yerine 1↺ (+1) ✓ | 1. 4↺ ⇒ 6↻ | 2 / 0 | – |
| 061 | 3 | 2↺(2)→10, 3↻(7)→8, 6↻(7)→10 | 1. adım 3↻ yerine 2↺ (+2) ✓ | 1. 3↻ ⇒ 1↺ | 0 / 0 | 5 |
| 062 | 3 | 1↺(4)→11, 2↻(3)→11, 6↻(5)→9 | 1. adım 6↻ yerine 1↺ (+2) ✓ | 1. 6↻ ⇒ 3↺ | 0 / 1 | – |
| 063 | 3 | 5↻(3)→12, 6↻(3)→10, 7↻(1)→12 | 1. adım 6↻ yerine 7↻ (+2) ✓ | 1. 6↻ ⇒ 1↻ | 0 / 0 | – |
| 064 | 4 | 2↺(6)→11, 4↺(3)→11, 6↺(3)→11, 7↻(3)→9 | 1. adım 7↻ yerine 2↺ (+2) ✓ | 1. 7↻ ⇒ 3↺ | 1 / 0 | – |
| 065 | 4 | 1↻(1)→11, 3↻(1)→11, 4↻(3)→9, 5↻(5)→9 | 1. adım 4↻ yerine 1↻ (+2) ✓ | 1. 4↻ ⇒ 6↺ | 2 / 0 | – |
| 066 | 4 | 1↺(3)→11, 2↻(2)→11, 5↻(4)→9, 7↺(5)→11 | 1. adım 5↻ yerine 1↺ (+2) ✓ | 1. 5↻ ⇒ 3↺ | 0 / 0 | – |
| 067 | 3 | 5↺(6)→9, 5↻(4)→9, 6↻(5)→7 | 1. adım 6↻ yerine 5↺ (+2) ✓ | 1. 6↻ ⇒ 4↺ | 0 / 0 | – |
| 068 | 4 | 4↺(5)→13, 5↻(3)→11, 6↺(5)→13, 7↺(5)→13 | 1. adım 5↻ yerine 4↺ (+2) ✓ | 1. 5↻ ⇒ 6↻ | 1 / 1 | – |
| 069 | 2 | 2↻(7)→11, 7↺(1)→9 | 1. adım 7↺ yerine 2↻ (+2) ✓ | 1. 7↺ ⇒ 4↻ | 2 / 0 | – |
| 070 | 4 | 1↻(4)→13, 2↻(6)→13, 3↺(3)→11, 7↺(5)→13 | 1. adım 3↺ yerine 2↻ (+2) ✓ | 1. 3↺ ⇒ 7↻ | 0 / 1 | – |
| 071 | 4 | 1↺(2)→13, 5↺(2)→13, 7↺(5)→13, 7↻(5)→11 | 1. adım 7↻ yerine 1↺ (+2) ✓ | 1. 7↻ ⇒ 2↺ | 2 / 0 | – |
| 072 | 3 | 6↻(2)→10, 7↺(2)→12, 7↻(3)→12 | 1. adım 6↻ yerine 7↺ (+2) ✓ | 1. 6↻ ⇒ 5↺ | 0 / 0 | – |
| 073 | 4 | 1↺(2)→11, 2↻(4)→11, 4↻(3)→9, 7↻(2)→11 | 1. adım 4↻ yerine 2↻ (+2) ✓ | 1. 4↻ ⇒ 3↺ | 1 / 0 | 6 |
| 074 | 4 | 4↻(6)→11, 5↻(7)→9, 6↺(6)→11, 6↻(7)→11 | 1. adım 5↻ yerine 4↻ (+2) ✓ | 1. 5↻ ⇒ 4↺ | 3 / 0 | 4 |
| 075 | 3 | 3↻(8)→12, 4↻(7)→10, 7↺(6)→12 | 1. adım 4↻ yerine 7↺ (+2) ✓ | 1. 4↻ ⇒ 6↺ | 1 / 0 | 5 |
| 076 | 3 | 4↺(7)→13, 5↻(5)→11, 7↻(6)→13 | 1. adım 5↻ yerine 7↻ (+2) ✓ | 1. 5↻ ⇒ 7↺ | 2 / 0 | 9 |
| 077 | 3 | 2↻(6)→13, 7↺(7)→13, 7↻(6)→11 | 1. adım 7↻ yerine 2↻ (+2) ✓ | 1. 7↻ ⇒ 4↻ | 1 / 0 | 4 |
| 078 | 3 | 1↺(3)→13, 2↺(3)→11, 3↺(8)→13 | 1. adım 2↺ yerine 1↺ (+2) ✓ | 1. 2↺ ⇒ 7↺ | 1 / 0 | 8 |
| 079 | 4 | 5↺(4)→11, 5↻(6)→13, 7↺(6)→13, 7↻(5)→13 | 1. adım 5↺ yerine 7↻ (+2) ✓ | 1. 5↺ ⇒ 1↻ | 2 / 0 | 6 |
| 080 | 3 | 4↻(3)→13, 5↺(7)→13, 6↺(5)→11 | 1. adım 6↺ yerine 4↻ (+2) ✓ | 1. 6↺ ⇒ 2↺ | 1 / 1 | 8 |
| 081 | 4 | 1↻(6)→14, 2↻(7)→12, 3↻(7)→14, 7↻(5)→14 | 1. adım 2↻ yerine 1↻ (+2) ✓ | 1. 2↻ ⇒ 4↺ | 1 / 0 | 3 |
| 082 | 3 | 4↺(7)→11, 5↺(4)→11, 6↻(3)→9 | 1. adım 6↻ yerine 4↺ (+2) ✓ | 1. 6↻ ⇒ 4↻ | 2 / 0 | – |
| 083 | 4 | 1↺(3)→11, 2↺(3)→10, 4↺(4)→9, 6↻(6)→10 | 1. adım 4↺ yerine 2↺ (+1) ✓ | 1. 4↺ ⇒ 5↻ | 2 / 0 | – |
| 084 | 4 | 1↺(8)→13, 4↺(4)→11, 6↺(4)→13, 7↺(4)→13 | 3. adım 1↺ yerine 7↺ (+2) ✓ | 1. 4↺ ⇒ 5↻ | 3 / 1 | 9 |
| 085 | 4 | 2↻(4)→13, 3↺(4)→11, 4↺(5)→13, 6↺(7)→13 | 3. adım 6↻ yerine 4↻ (+2) ✓ | 1. 3↺ ⇒ 7↺ | 1 / 0 | – |
| 086 | 5 | 1↺(6)→13, 1↻(4)→13, 2↺(6)→13, 5↺(3)→11, 7↺(3)→13 | 1. adım 5↺ yerine 1↺ (+2) ✓ | 1. 5↺ ⇒ 6↻ | 0 / 0 | – |
| 087 | 3 | 2↻(7)→13, 3↻(5)→13, 7↻(3)→11 | 1. adım 7↻ yerine 2↻ (+2) ✓ | 1. 7↻ ⇒ 1↻ | 1 / 0 | – |
| 088 | 3 | 3↺(7)→11, 3↻(4)→11, 4↻(5)→9 | 1. adım 4↻ yerine 3↺ (+2) ✓ | 1. 4↻ ⇒ 7↺ | 1 / 0 | – |
| 089 | 4 | 1↺(3)→12, 6↺(6)→10, 6↻(8)→12, 7↻(7)→12 | 4. adım 2↺ yerine 1↺ (+2) ✓ | 1. 6↺ ⇒ 5↺ | 3 / 2 | 5 |
| 090 | 3 | 3↺(5)→11, 4↺(7)→13, 7↺(3)→13 | 1. adım 3↺ yerine 7↺ (+2) ✓ | 1. 3↺ ⇒ 4↻ | 0 / 1 | – |
| 091 | 3 | 1↻(3)→12, 6↻(5)→12, 7↺(4)→10 | 1. adım 7↺ yerine 1↻ (+2) ✓ | 1. 7↺ ⇒ 3↻ | 1 / 0 | – |
| 092 | 4 | 3↺(6)→12, 3↻(3)→11, 4↺(4)→10, 7↺(3)→11 | 1. adım 4↺ yerine 3↺ (+2) ✓ | 1. 4↺ ⇒ 5↻ | 1 / 0 | – |
| 093 | 4 | 5↺(6)→9, 5↻(5)→9, 6↺(5)→11, 7↻(5)→11 | 1. adım 5↺ yerine 6↺ (+2) ✓ | 1. 5↺ ⇒ 4↻ | 0 / 0 | – |
| 094 | 3 | 6↺(4)→14, 6↻(3)→12, 7↻(5)→14 | 1. adım 6↻ yerine 7↻ (+2) ✓ | 1. 6↻ ⇒ 5↺ | 2 / 0 | 9 |
| 095 | 3 | 6↻(3)→11, 7↺(1)→9, 7↻(2)→11 | 1. adım 7↺ yerine 6↻ (+2) ✓ | 1. 7↺ ⇒ 6↺ | 1 / 1 | – |
| 096 | 3 | 4↺(8)→12, 5↺(8)→10, 7↺(6)→12 | 1. adım 5↺ yerine 4↺ (+2) ✓ | 1. 5↺ ⇒ 3↺ | 1 / 0 | – |
| 097 | 4 | 1↺(4)→12, 2↺(8)→12, 6↻(2)→10, 7↻(3)→10 | 1. adım 6↻ yerine 2↺ (+2) ✓ | 1. 6↻ ⇒ 3↺ | 0 / 0 | – |
| 098 | 3 | 1↺(6)→13, 2↺(3)→11, 7↻(1)→13 | 1. adım 2↺ yerine 1↺ (+2) ✓ | 1. 2↺ ⇒ 3↺ | 0 / 0 | – |
| 099 | 4 | 2↺(3)→11, 6↺(2)→13, 7↺(1)→11, 7↻(1)→13 | 1. adım 2↺ yerine 7↻ (+2) ✓ | 2. 7↺ ⇒ 5↻ | 0 / 0 | – |
| 100 | 4 | 1↻(6)→12, 3↺(3)→12, 7↺(5)→10, 7↻(5)→10 | 1. adım 7↺ yerine 1↻ (+2) ✓ | 1. 7↺ ⇒ 4↻ | 2 / 0 | 3 |
| 101 | 4 | 1↻(2)→12, 5↺(5)→12, 6↺(5)→10, 7↺(7)→10 | 1. adım 6↺ yerine 5↺ (+2) ✓ | 1. 6↺ ⇒ 5↻ | 1 / 0 | – |
| 102 | 6 | 1↺(5)→14, 1↻(3)→14, 2↺(6)→14, 4↺(5)→14, 6↺(5)→12, 7↻(5)→14 | 1. adım 6↺ yerine 1↺ (+2) ✓ | 1. 6↺ ⇒ 5↺ | 1 / 0 | 7 |
| 103 | 3 | 4↺(3)→11, 6↻(5)→13, 7↻(5)→11 | 1. adım 4↺ yerine 6↻ (+2) ✓ | 1. 4↺ ⇒ 1↻ | 2 / 0 | – |
| 104 | 3 | 4↻(8)→12, 6↻(6)→12, 7↻(4)→14 | 1. adım 4↻ yerine 7↻ (+2) ✓ | 1. 4↻ ⇒ 2↻ | 2 / 1 | 3 |
| 105 | 4 | 2↺(6)→13, 6↺(8)→15, 7↺(6)→15, 7↻(6)→15 | 1. adım 2↺ yerine 7↺ (+2) ✓ | 1. 2↺ ⇒ 6↻ | 2 / 0 | 12 |
| 106 | 3 | 1↺(7)→13, 5↻(2)→11, 7↻(4)→13 | 3. adım 6↺ yerine 1↻ (+2) ✓ | 1. 5↻ ⇒ 3↺ | 2 / 0 | – |
| 107 | 4 | 1↻(6)→14, 2↻(5)→16, 6↺(2)→14, 7↻(4)→16 | 1. adım 1↻ yerine 2↻ (+2) ✓ | 1. 1↻ ⇒ 3↺ | 2 / 0 | 9 |
| 108 | 4 | 2↺(7)→12, 6↺(7)→14, 7↺(7)→14, 7↻(6)→12 | 1. adım 2↺ yerine 6↺ (+2) ✓ | 1. 2↺ ⇒ 6↻ | 3 / 0 | 7 |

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
bir hamle dizisi yoktur. 006–007, 010, 013–014, 031, 036, 043–044, 049, 052–054, 056–058, 062, 068, 080, 084, 089 numaralı bölümlerde aynı eklemi art arda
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
Godot_v4.7.2-stable_win64_console.exe --headless --path . -s res://tests/core_tests.gd
```
