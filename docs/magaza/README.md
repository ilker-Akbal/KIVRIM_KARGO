# Google Play görselleri · 0.7.0 RC2

[Özellik grafiği](android/feature.png) 1024×500. [Liste ikonu](../../assets/brand/play-512.png) 512×512. [Vektör kaynak](../../assets/parcel.svg) ve [küçük görünüm](../../assets/brand/small-32.png) ayrı.

[Google Play kuralları](https://support.google.com/googleplay/android-developer/answer/9866151?hl=en) telefon için dil başına 2–8 PNG veya JPEG görüntüsü kabul ediyor. Her kenar 320–3840 piksel, dosya en fazla 8 MB. Faz 6’da çekilen 20 özgün görüntü korundu. Oyun görünümü aynı kaldığı için bu sürümde yeniden kullanıldı. Seçilen sekizli [Türkçe](../../build/play/0.7.0-rc2/tr/phone/) ve [İngilizce](../../build/play/0.7.0-rc2/en/phone/) klasörlerinde. Sıralama iki yönde önizleme, uzun zincir, yönlü teslimat, ilk kıvrım, rotalar, istasyon, albüm ve sonuç. Kaynak numaraları 04, 03, 05, 02, 06, 07, 08, 10. Ana menü ve plaka vitrini yedekte. Ekranlar 1080×1920, 9∶16, RGB PNG. Tanıtım grafiği oyun çizimlerinden ayrıca oluşturuldu.

| Sahne | Türkçe | English |
|---|---|---|
| Ana menü | [TR 01](android/tr/01-home.png) | [EN 01](android/en/01-home.png) |
| İlk kıvrım | [TR 02](android/tr/02-fold.png) | [EN 02](android/en/02-fold.png) |
| Uzun zincir | [TR 03](android/tr/03-chain.png) | [EN 03](android/en/03-chain.png) |
| İki yönlü önizleme | [TR 04](android/tr/04-preview.png) | [EN 04](android/en/04-preview.png) |
| Yönlü teslimat | [TR 05](android/tr/05-target.png) | [EN 05](android/en/05-target.png) |
| Rotalar | [TR 06](android/tr/06-routes.png) | [EN 06](android/en/06-routes.png) |
| İstasyon | [TR 07](android/tr/07-station.png) | [EN 07](android/en/07-station.png) |
| Albüm | [TR 08](android/tr/08-album.png) | [EN 08](android/en/08-album.png) |
| Plakalar | [TR 09](android/tr/09-plaques.png) | [EN 09](android/en/09-plaques.png) |
| Rota sonucu | [TR 10](android/tr/10-result.png) | [EN 10](android/en/10-result.png) |

[Çekim betiği](../../tools/store.gd) gerçek oyun sahnesini ayrı bir Android test paketinde çalıştırır. Ekranlar geçici profil ve oyun içi çözücüyle hazırlandı. Kareler çizimden sonra doğrudan kaydedildi. Ekranların üzerine metin veya kontrol eklenmedi. Play Console'a yükleme yapılmadı. iOS ekran görüntüleri [ayrı test](../IOS_DERLEME_HAZIRLIGI.md) gerektiriyor.

Yeniden çekmek için `tools/lab.ps1 -Mode store` ile test paketini üretin. 1080×1920 ve 480 dpi test emülatöründe `com.kivrimkargo.lab.store` paketini başlatın. Logcat'te `KKSTORE DONE` sonrası `run-as` ile `files/shots/` dizinini alın. Dil öneklerini dizin adına taşıyın. Teknik denetim için Pillow kurulu Python ile `python -B tools/check_store.py --stage` çalıştırın. Betik iki dilin sekizer karesini ve ortak ikonla grafiği `build/play/0.7.0-rc2` altına kopyalar, kaynakla bayt bayt karşılaştırır. RC1’de 20 kare farklıydı. Seçilen 16 telefon görüntüsünde gözle incelemede kesik yazı görülmedi. Mağaza içi önizleme, katlanır cihaz ve tablet kontrolleri **NOT TESTED**.
