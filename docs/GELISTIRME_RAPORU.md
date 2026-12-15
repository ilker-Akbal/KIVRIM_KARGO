# KIVRIM KARGO · Faz 3 · v0.3.0

**15 Aralık 2026** · Godot 4.7.2 · GDScript · Compatibility · TR/EN · Windows x64 ve Android debug

## Oyun ve ilerleme

**108 bölüm, 12 posta rotası.** Devam Et sıradaki teslimatı açar. Her dokuz teslimatta bir kart albüme eklenir. İki rota bitince ilgili istasyon açılır. Altı istasyonun her birinde posta kutusu ve çiçekler 3 pul, tente ve paket standı 6 pul, flamalar ve aydınlatma 9 pul tutar. 18 kozmetik aşama için toplam 108 pul yeterlidir. Oyun reklamsız ve çevrim dışıdır.

[Kayıt sistemi](../scripts/services/profile.gd) ilk tamamlamaları ve en iyi hamle sayılarını saklar. Kazanılan pul benzersiz teslimatlardan, harcanan pul doğrulanmış aşamalardan hesaplanır. Kartlar rota ilerlemesinden gelir. Aynı bölümü yeniden bitirmek ödülü tekrarlamaz. Kayıt sonuç animasyonundan önce yazılır. v1 ve v2 dosyaları kendi sürümlerinin özetiyle doğrulanır, bir sonraki kayıtta v3 olur.

**055–108** için en kısa yollar 7–14 hamle. 54'ünde ilk eklem tercihi maliyeti değiştiriyor, 36'sında ilk hamlede daha çok paketi çerçeveye almak yolu uzatabiliyor. 38'inde birden fazla son şekil var. 20 yeni yönlü teslimatta ok, en kısa yolu değiştiriyor. 108'in iki farklı 12 hamlelik çözümü oynatıldı. [Bölüm bazında kanıtlar ve çözüm yolları](COZUM_RAPORU.md)

## Doğrulama

Başlangıçta `18272c3` üzerinde 433.973 kontrol geçti. **v0.3.0 için 1.353.535 kontrol, 0 hata.** Tekrar çalıştırmalar bu sayıya dahil edilmedi.

| Grup | Doğrulanan davranış |
|---|---|
| Kurallar ve BFS · 1.286.695 | 108/108 çözüm, 21.443 durum, 286.208 yön ve eklem önizlemesi, 908 çözüm hamlesi, 1.179 geçerli ipucu. İlk 54 bölümün verileri, geçişleri, kazanma koşulları, çözüm ölçümleri ve önceki 488 ipucu korundu. |
| Kayıt, ekonomi ve ses · 889 | v1/v2 geçişleri, v3 yeniden yükleme, 108 pul sınırı, kartlar, 18 harcama, yinelenen işlem, yetersiz bakiye, yazma hatası, bozuk kayıt ve yedek. |
| Arayüz · 65.661 | 108 bölüm, 432 oyun yerleşimi, TR/EN menüler, dokunma, fare, kaydırma, çift giriş, geri alma, animasyon atlama ve ödül sırasında yeniden yükleme. 360×640, 720×1280, 1080×1920 ve 1080×2400 sınandı. |
| Çizimler · 290 | Altı istasyonun kilitli, temel ve geliştirilmiş görünümleri ile 12 kartın açık ve kilitli çizimlerinde renklerden bağımsız şekiller ve sınırlar karşılaştırıldı. |
| Windows | ZIP'teki dört dosya asıllarıyla eşleşti. Çıkarılan EXE headless çalıştı. Arşivdeki PCK üzerinde 108 bölümlük arayüz testi geçti. |
| Android | v2 ve v3 APK imzaları doğrulandı. Paket 108 özgün JSON dosyası içeriyor. Pixel 8 emülatöründe donanım hızlandırmalı kurulum ve ADB dokunuşları sınandı. |

Tamamlanmış v0.2.0 test kaydıyla uygulama yerinde güncellendi. [Altı rota, 54 pul ve 055](ekranlar/rotalar-054.png) açıldı. 54 rekor ve ayarlar korundu. İlk geliştirme 3 pul tuttu. [055 yedi hamlede bir pul kazandırdı](ekranlar/teslimat-055.png). Ayrı bir 62 teslimatlık kayıtta 063 on hamlede tamamlandı. [Elma Bahçesi kartı](ekranlar/kart-063.png) [albümde](ekranlar/album-07.png) göründü. [Çarşı Meydanı'nın üç aşaması](ekranlar/istasyon-01.png) açıldı. Yeniden başlatınca bakiye 45, sıradaki bölüm 064 idi.

## Paketler ve açık testler

[Windows ZIP](../build/KivrimKargo-Windows-x64-0.3.0.zip) · [EXE](../build/windows/KivrimKargo.exe) ve [PCK](../build/windows/KivrimKargo.pck) · [Android APK](../build/android/KivrimKargo-debug.apk)

SwiftShader'ın doğrudan GLES sürücüsünde `GL_MAX_FRAGMENT_UNIFORM_VECTORS (261)` hatası tekrarlandı. Geçici emülatörde oyuna özel ANGLE seçimiyle ana menü ve rota ekranı çalıştı. Donanım hızlandırmada bu ayar gerekmedi. Bazı emülatör girişleri gecikti ve tekrar gerektirdi. Fiziksel cihaz performansı, insanlarla zorluk dengesi ve Windows'ta görsel oyun testi bekliyor. iOS derlemesi yapılmadı.
