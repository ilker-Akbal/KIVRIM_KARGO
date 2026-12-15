# KIVRIM KARGO · Faz 5 · v0.5.0

**15 Aralık 2026** · Godot 4.7.2 · Compatibility · Windows x64 ve Android debug · TR/EN

## Oyun ve ilerleme

**162 bölüm, 18 posta rotası ve 18 kart.** Posta Rotaları ekranında yatay kaydırarak [ilk dokuz rota](ekranlar/v5/rotalar-01-09.png) ile [son dokuz rota](ekranlar/v5/rotalar-10-18.png) arasında geçiş yapılır. «Son rota» en son oynanan rotayı, «Sıradaki» sıradaki teslimatı açar. Çan Avlusu, Taş Kanyon, Turna Gölü, Yol Ayrımı, Teleferik ve Kutup Işıkları rotalarını ekledik. [Albüm](ekranlar/v5/album-13.png), [altın plaka vitrini](ekranlar/v5/plakalar-tam.png) ve [final](ekranlar/v5/sonuc-162.png) çevrim dışı çalışır.

Her ilk teslimat bir pul kazandırır. Eski istasyonlar 6 × (3 + 6 + 9) = **108 pul**, yeni plakalar 6 × 9 = **54 pul** tutar. Toplam 162 pul tüm süslemelere yeter. 13–18. rotalarda her plaka, ilgili rotayı tamamladıktan sonra isteğe bağlı olarak alınabilir. Kart rota tamamlandığında ücretsiz açılır. [Kayıt](../scripts/services/profile.gd) v1–v4 dosyalarını kendi biçimlerinde doğrular, başarılı yazmada v5'e geçirir. Plaka sahipliği diske yazıldıktan sonra bellekte değişir.

## Doğrulama

Başlangıçta `b9c0c2e` üzerinde 1.378.761 kontrol geçti. v0.5.0'da **2.228.980 otomatik kontrol, 0 hata**. Paket ve tekrar koşuları toplama dahil edilmedi.

| Grup | Kontrol | Sonuç |
|---|---:|---|
| [Bulmaca ve BFS](COZUM_RAPORU.md) | 2.060.547 | 162/162 çözüm, 34.204 durum, 458.644 önizleme, 1.440 hamle ve 1.829 ipucu. İlk 108 JSON, geçişler, çözümler, kazanma koşulları ve 1.179 eski öneri korundu. |
| Kayıt, ekonomi ve ses | 1.393 | v1–v5, bozuk dosya, yedek, 54/107/108 teslimat, yinelenen ödül ve satın alma, yazma hatası, 162 pul ve 12 efekt. |
| Arayüz | 120.258 | 162 bölüm ve 648 oyun yerleşimi, dokunma, fare, hızlı giriş, rota ve albüm kaydırma, istasyon ve plaka harcamaları. |
| Erişilebilirlik | 30.751 | 1.620 yerleşim, TR/EN, üç metin boyutu, yüksek kontrast, klavye, güvenli alan ve dört çözünürlük. |
| Hareket ve çizim | 15.533 + 498 | Kıvrılma, önizleme, geri alma, kapalı animasyon, 30 istasyon ve 36 kart görünümü. |

[109–162](COZUM_RAPORU.md) arasında en kısa çözümler 7–14 hamle sürdü. Başka eklem seçiminin maliyeti artırdığı 54, yanıltıcı açılışı olan 32 ve farklı son şekillere izin veren 36 bölüm var. 17 bölümü çerçevedeki paket sayısını hiç azaltmadan bitirmek mümkün. 162 farklı karar grafı doğrulandı.

## Paketler ve sınırlar

[Windows ZIP](../build/KivrimKargo-Windows-x64-0.5.0.zip) temiz dizine açıldı. [EXE](../build/windows/KivrimKargo.exe), [PCK](../build/windows/KivrimKargo.pck) ve iki lisansın SHA-256 değerleri kaynaklarıyla eşleşti. EXE ana sahneyi penceresiz açtı ve çıkış kodu 0 oldu. Çıkarılan PCK üzerinde 120.258 arayüz kontrolü geçti. Windows'ta etkileşimli pencere testi **NOT TESTED**.

[Android debug APK](../build/android/KivrimKargo-debug.apk) imzaları v2/v3, sürüm kodu 5. Pixel 8 AVD, API 36, 720×1280 üzerinde [temiz kurulum](ekranlar/v5/temiz.png) 001'de açıldı. Ayrı denemede v0.4.0'a [108 teslimatlık test kaydı](../tests/fixtures/profile-v4-108.json) yüklendi. Üzerine güncellemede [109](ekranlar/v5/guncelleme.png) açıldı. İlk 108 rekor, istasyonlar, 48 pul ve [ayarlar](ekranlar/v5/ayarlar-adb.png) korundu.

ADB dokunuşlarıyla [109–117](ekranlar/v5/rota-13.png) en kısa yollardan tamamlandı. [Çan Avlusu](ekranlar/v5/teslimat-117.png) kartı açıldı. [57 pul](ekranlar/v5/plaka-oncesi.png) vardı. Plaka düğmesine art arda iki kez dokununca yalnızca 9 pul harcandı. Yeniden açılışta [118](ekranlar/v5/yeniden-acilis.png), [plaka ve 48 pul](ekranlar/v5/vitrin-adb.png) korundu. [117 önizlemesi](ekranlar/v5/onizleme-117.png) büyük metin ve yüksek kontrastla sınandı. [Tekrar teslimat](ekranlar/v5/tekrar-117.png) ek ödül vermedi.

[Performans](PERFORMANS_RAPORU.md) **PARTIAL**. 720×1280'de ortalama ≥ 58 FPS ve p95 ≤ 20 ms eşiklerini birlikte sağlayan soğuk tur sayısı 2/3, sıcak tur sayısı 0/3 oldu. İki yüksek çözünürlükte de hedef kaçtı. 054'te iki yönlü önizleme için ilk soğuk turdaki medyan çizim çağrısı 63'ten 41'e indi. Doğrudan SwiftShader GLES hatası açık. [Oyuncu testi](OYUNCU_TEST_PLANI.md) ve fiziksel Android **NOT TESTED**. 054 ve 153'te sıkışık hücrelerin okunabilirliğiyle yeni rotaların zorluk dengesi oyuncularla sınanmalı. [Gelir önerisi](GELIR_MODELI_KARARI.md) yalnızca değerlendirme aşamasında. Oyunda reklam ve ödeme yok.
