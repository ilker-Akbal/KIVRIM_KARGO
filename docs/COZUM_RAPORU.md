# KIVRIM KARGO · v0.1.0 · Çözüm doğrulaması

Godot 4.7.2-stable (official) ile 16/16 bölüm doğrulandı. BFS toplam 630 ayrı durum inceledi.
En kısa yollar gerçek oyun kodunda 67 hamlede yeniden oynandı. Başlangıçtan
erişilen tüm durumlarda 5242 yön ve eklem seçiminin önizlemesi, hamle sonucu
ve geri alma davranışı denetlendi. Dönüş ve yansımalar hesaba katıldığında
aynı düzeni tekrarlayan bölüm bulunmadı.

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

Örneklerin her biri en az hamlede kazanır. Eklemler sabit paketten başlayarak
oyunda ve bu tabloda 1'den, kodda 0'dan sayılır. ↻ sağa, ↺ sola 90° dönüşü gösterir.

Aynı son düzene farklı yollardan ulaşılabilir. Tabloda en az hamlede ulaşılan
düzen sayısı ile hamle sınırı olmadan ulaşılan toplam düzen sayısı ayrı verildi.
**Şekil** sütunu paket sırasını göz ardı ederek farklı dolu hücre kümelerini sayar.
Çözücü hedefe ulaştığı dalda yeni hamle aramaz. Kazanılan durumlardan geriye doğru
yapılan taramada geri alma ya da yeniden başlatma gerektiren çıkmaz bulunmadı.

Otomatik doğrulama çözülebilirliği gösterir. İnsanlar için zorluk dengesi,
ipuçları ve dokunmatik kullanım ayrıca oyun testinde değerlendirilmelidir.

Raporu yeniden üretmek için proje kökünde şu komutu çalıştırın.

```powershell
Godot_v4.7.2-stable_win64_console.exe --headless --path . -s res://tests/core_tests.gd
```
