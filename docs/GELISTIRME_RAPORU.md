# KIVRIM KARGO · Faz 2 · v0.2.0

**15 Aralık 2026** · Godot 4.7.2 · GDScript · Compatibility · Windows x64 ve Android debug

## Oyun ve kararlar

54 bölüm üç sayfada sunuluyor. İlk 16 JSON dosyası değişmedi. 38 yeni bulmacada zincir sekiz pakete kadar uzuyor. Oyuncu tahtaya veya eklem numarasına dokunabiliyor. Ücretsiz ipucu, mevcut konumdan kazanmaya kadar doğrulanmış bir yolun ilk hamlesini işaretliyor. Dönüşü oyuncu yapıyor.

Tek yeni kural **yönlü teslimat**. 37. bölümden itibaren 10 bulmacada son paket yıldızda, bir önceki paket düz okun bulunduğu hücrede olmalı. Bu şart kaldırıldığında 10 bulmacanın da en kısa çözümü kısalıyor. Diğer yeni bölümlerin 19'unda birden çok son şekil mümkün.

38 yeni bölümün tamamında ilk eklem seçimi toplam hamle sayısını değiştiriyor ve bir dönüş sonraki bir hamleye alan açıyor. 23'ünde ilk anda daha fazla paketi içeri almak çözümü uzatabiliyor. Örneğin 35'te yedi paketi içeri alan açılış 11, beşini içeri alan açılış 9 hamle gerektiriyor. Yeni zincirlerde döndürülmüş veya aynalanmış kopya yok. 54 bölümdeki hamle grafı karşılaştırmasında eşleşme çıkmadı. [Bölüm bazında çözüm ve karar analizi](COZUM_RAPORU.md)

## Doğrulama

`de6cc53` üzerinde **25.183** eski kontrol yeniden geçti. v0.2.0 kaynak testlerinde **433.973 kontrol, 0 hata**. Tekrar çalıştırmalar toplama dahil edilmedi.

| Kontrol | Sonuç |
|---|---|
| Kurallar ve BFS · 414.992 | 54/54 çözüm, 7.302 durum, 91.820 önizleme ve 357 çözüm hamlesi. 488 ipucunun her biri kalan en kısa yolu bir adım azalttı. 16/16 eski bölümün ölçümleri korundu. |
| Kayıt ve ses · 193 | Temiz profil, v1'den v2'ye geçiş, kilitler, rekorlar, yedek ve sesler geçti. 16. bölümü tamamlayanlar 17'ye geçiyor. |
| Arayüz · 18.788 | TR/EN, ipucu, geri alma, yeniden başlatma, hızlı ve eşzamanlı girişler, 54 bölümün fare ve dokunmayla tekrarı. 360×640, 720×1280, 1080×1920 ve 1080×2400 boyutlarında 216 yerleşim kontrol edildi. |
| Windows | ZIP'teki dört dosyanın özetleri asıllarıyla eşleşti. EXE headless modda iki sahneyi de yükledi. Çıkarılan PCK üzerinde arayüz testleri yeniden geçti. |
| Android | v2/v3 imza doğrulaması geçti. Pixel 8 emülatöründe temiz kurulumda yalnız 01 açıktı. Ayrı emülatörde tamamlanmış v1 test kaydıyla eski APK güncellendi. 17 oynandı, 18 açıldı. Eski 16 rekor ve tercihler korundu. |

Android'de test profiliyle [37. bölümü](ekranlar/yonlu-37.png) açtım. [Yanlış bağlantı](ekranlar/yanlis-yon-37.png) kazanmadı. Doğru bağlantı dört hamlede 38'i açtı. Finalde [ilk ipucu](ekranlar/ipucu-54.png) 6. eklemi, [hamle sonrası ipucu](ekranlar/ipucu-54-devam.png) 7. eklemi sola çevirmeyi önerdi.

## Paketler ve kalan riskler

[Windows ZIP](../build/KivrimKargo-Windows-x64-0.2.0.zip) · [EXE](../build/windows/KivrimKargo.exe) ve [PCK](../build/windows/KivrimKargo.pck) · [Android APK](../build/android/KivrimKargo-debug.apk)

Doğrudan SwiftShader GLES yolunda gölgelendirici sınırı hatası tekrarlandı. Geçici emülatörde [oyuna özel ANGLE seçimi](https://chromium.googlesource.com/angle/angle/+/HEAD/doc/DevSetupAndroid.md#angle-for-a-single-opengl-es-app) ile SwiftShader üzerinde görüntü ve dokunma çalıştı. Bazı emülatör dokunuşları gecikti veya tekrar gerektirdi. Donanım hızlandırmalı testte ek sürücü ayarı gerekmedi.

İnsan zorluğu ve fiziksel telefon performansı ölçülmedi. 06'da noktalı dönüş yayının engel üzerinden geçişi, 14'te en az iki paketi geçici olarak dışarı çıkarma gereği, 16'da yalnız bir açılışın sekiz hamlede kazandırması ve 37'de ok ile yıldızın ayrımı oyuncularla sınanmalı. Windows görsel kullanıcı testi ve iOS derlemesi yapılmadı.
