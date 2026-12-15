# KIVRIM KARGO · Faz 1 · v0.1.0

**15 Aralık 2026** · Godot 4.7.2 Stable · GDScript · Compatibility · Dikey 2D

## Teslim edilen oyun

Oyuncu sarı eklemlerden birini seçip zincirin devamını sola veya sağa 90° döndürüyor. Sabit paket, iki yönün önizlemesi, geçersiz iniş uyarısı, engeller, tek yönlü eklemler ve yıldızlı son yuva oyunda yer alıyor. Dönüşte grup yükseliyor, yalnızca iniş hücreleri sınanıyor. Hedef dolunca kapaklar kapanıyor ve teslimat damgası beliriyor. Süre ve hamle sınırı yok. Geri alma ve yeniden başlatma ücretsiz.

Ana menü, 16 bölümlük seçim ekranı, oyun, sonuç paneli, yardım ve ayarlar Türkçe ve İngilizce çalışıyor. Yerel sürümlü kayıt ilerlemeyi, en iyi hamleleri, dili, ses ve animasyon tercihlerini saklıyor. Oyun bozuk kayıtta yedeği, o da geçersizse varsayılanları kullanıyor. İnternet gerekmiyor.

## Kontrol sonuçları

| Kontrol | Sonuç |
|---|---|
| Kurallar ve BFS | 24.828 kontrol geçti. 16/16 bölüm, 630 durum, 5.242 önizleme ve toplam 67 çözüm hamlesi doğrulandı. |
| Kayıt ve ses | 65 kontrol geçti. Yedekten kurtarma, bozuk veri, ilerleme, tercihler ve üretilen sesler sınandı. |
| Arayüz | 290 kontrol geçti. Gerçek sahnede dokunma ve fare olaylarıyla 16 bölüm oynandı. Çift dokunma, eşzamanlı giriş, animasyon sırasında geri alma ve yeniden başlatma denendi. |
| Windows x64 | ZIP açıldı. EXE, PCK ve iki lisans dosyasının özetleri asıllarıyla eşleşti. EXE headless açıldı. PCK üzerinde de 290 arayüz kontrolü geçti. |
| Android debug | APK'nın v2 ve v3 imzaları doğrulandı. GPU hızlandırmalı Pixel 8 emülatöründe ADB ile 1080×2400 ve 720×1280 düzenleri, ilk üç teslimat, yanlış hamle uyarısı, kayıt ve dördüncü bölümün açılması kontrol edildi. |

En kısa çözümler 1–8 hamle. Bölüm 11 iki farklı en kısa son düzene izin veriyor. [Çözüm raporunda](COZUM_RAPORU.md) yollar ve alternatifler bulunuyor.

Emülatör görüntüleri · [Ana menü](ekranlar/menu.png) · [Önizleme](ekranlar/onizleme.png) · [Teslimat](ekranlar/teslimat.png)

## Paketler

- [Windows ZIP](../build/KivrimKargo-Windows-x64-0.1.0.zip)
- [Windows EXE](../build/windows/KivrimKargo.exe) ve [yanında bulunması gereken PCK](../build/windows/KivrimKargo.pck)
- [Android debug APK](../build/android/KivrimKargo-debug.apk) · arm64-v8a, armeabi-v7a, x86_64

## Bulgular ve Faz 2 öncesi kararlar

İlk dışa aktarımda önbellekte kalan betiksiz sahne boş ekran üretti. Sahne bağlantısı yenilendi ve paketlemeye PCK testi eklendi. Son otomatik testlerde hata kalmadı. SwiftShader denemesinde gölgelendirici hataları görüldü. Android görsel testi donanım hızlandırmalı emülatörde yapıldı. Emülatörde gecikme yaşandığı için performans hakkında kesin sonuç çıkarılamıyor.

Fiziksel telefonlarda tek parmakla eklem seçimi, iki önizlemenin ayrımı, yıldızlı yuva, ses ve akıcılık denenmeli. Windows'ta görsel kullanıcı testi ve iOS derleme testi yapılmadı. Otomatik çözüm insan zorluğunu ölçmüyor. Özellikle 6. bölümde havadan geçişin anlaşılırlığı, 14. bölümde hedeften geçici çıkış ve finaldeki zorluk artışı oyuncularla değerlendirilmeli.
