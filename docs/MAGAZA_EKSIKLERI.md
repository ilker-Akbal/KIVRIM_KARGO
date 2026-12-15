# Mağazaya geçmeden önce · 0.7.0 (7)

**16 Aralık 2026 · ACCOUNT REQUIREMENTS NOT VERIFIED.** Bu kontrol listesi resmî kamu belgelerine ve yerel paketlere dayanır. Play Console, App Store Connect ve GitHub üzerinde oturum açılmadı. Yeni uygulama kaydı oluşturulmadı. Hesap türü, haklar ve bölgesel beyanlar konsolda ayrıca doğrulanmalı.

## Google Play

| Konu | Yerel bulgu ve sonraki adım |
|---|---|
| Hedef API | 31 Ağustos 2026’dan itibaren telefonlar için yeni uygulama ve güncellemelerde [Android 16 / API 36 veya üstü](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en) gerekiyor. RC1 üç Android çıktısında da 36’yı hedefliyor. |
| Paket ve imza | Yeni oyun için [AAB](https://developer.android.com/guide/app-bundle) ve [Play App Signing](https://developer.android.com/studio/publish/app-signing) gerekiyor. [Denetim raporundaki](ANDROID_YAYIN.md) adımlarla proje sahibince doğrulanmış yükleme sertifikasını kullanın. Yalnız test imzalı paket hazır. Uygulama kimliğinin hesapta kullanılabilirliği ve kod 7’nin önceki yüklemelerden yüksek olup olmadığı doğrulanmadı. |
| 16 KB | Android 15 ve üzerini hedefleyen yeni uygulama ve güncellemeler için [1 Kasım 2025 koşulu](https://android-developers.googleblog.com/2025/05/prepare-play-apps-for-devices-with-16kb-page-size.html) geçerli. 64 bit ELF segmentleri, AAB isteği, evrensel APK hizalaması ve 16 KB x86_64 çalışma testi geçti. Gerçek ARM cihazı bekliyor. |
| Listeleme | İçeriğe uygun [Oyun → Bulmaca](https://support.google.com/googleplay/android-developer/answer/9859673?hl=en) öneriliyor. Hesapta seçim yapılmadı. [TR ve EN metinleri](MAGAZA_METINLERI.md) ile [telefon görselleri](magaza/README.md) yerel. Tablet veya katlanır ekran görselleri ayrıca gerekirse o cihazda çekilmeli. |
| Test erişimi | [13 Kasım 2023’ten sonra oluşturulan kişisel geliştirici hesaplarında](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en) üretim erişimi başvurusu öncesinde en az 12 katılımcının kapalı teste kesintisiz en az 14 gün kayıtlı kalması gerekiyor. Katılım takibi, geri bildirim ve üretime erişim başvurusu ayrıca yapılır. Hesabın türü, açılış tarihi ve mevcut üretim erişimi bilinmiyor. Emülatör ve gönüllü oturumları bu şartı karşılamaz. |
| Veri ve erişim | Oyunda hesap, reklam, ödeme ve ağ izni yok. Uygulama erişimi ve reklam beyanı ile [Veri güvenliği](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en) formunu son imzalı paket üzerinden doğrulayın. [Taslak](GIZLILIK_VE_IZINLER.md) cihaz dışına veri gönderilmediği bulgusuna dayanıyor. |
| Gizlilik ve destek | [Google](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en) herkese açık, oturum veya bölge engeli bulunmayan politika URL’si ile oyun içinde metin veya bağlantı istiyor. Ayarlar’daki metin çalışıyor. [İletişim e-postası](https://support.google.com/googleplay/android-developer/answer/9859152?hl=en) zorunlu. Yayıncı adı ve doğrulanmış destek adresi bekleniyor. |
| Yaş ve içerik | Yayıncı [hedef yaş gruplarını](https://support.google.com/googleplay/android-developer/answer/9867159?hl=en) belirlemeli. Çocuklar seçilirse Families gereksinimleri, SDK’lar, Android kimliğinin cihazda işlenmesi ve mağaza sunumu yeniden gözden geçirilmeli. [IARC anketi](https://support.google.com/googleplay/android-developer/answer/9859655?hl=en) ve Apple yanıtları [taslak](GIZLILIK_VE_IZINLER.md) aşamasında. **AGE RATING NOT SUBMITTED.** |

## İki mağazada ortak hazırlık

1. Yayıncı tüzel veya gerçek kişi adını, erişilebilir destek e-postasını ve gizlilik başvuru kanalını doğrulayın. Bu alanları [TR gizlilik](../public/tr/privacy/index.html), [EN privacy](../public/en/privacy/index.html), [TR destek](../public/tr/support/index.html) ve [EN support](../public/en/support/index.html) sayfalarına işleyin. Barındırma ve destek sağlayıcılarının fiilî veri işleme koşullarını açıklayın.
2. Yetki verildiğinde yalnızca `public/` içeriğini statik HTTPS barındırmaya dağıtın. Yerel testleri yeniden uygulayın. Son adreslerin anonim erişimini, iki dil arasındaki bağlantıları ve mobil görünümü kontrol edin. Onaylı URL’leri mağaza alanlarına, isteğe bağlı dil bağlantısını oyuna ekleyin. **PUBLIC PRIVACY URL BLOCKED**, **PUBLIC SUPPORT URL BLOCKED**, **IN-APP PUBLIC PRIVACY LINK BLOCKED**.
3. Fiziksel Android, iPhone ve iPad’de kurulum, dokunma, ses, kayıt, ekran döndürme ve performansı sınayın. [Gönüllü formunu](OYUNCU_TEST_FORMU.md) ayrı bir test cihazında kullanın. İmzası uyuşmayan kurulumu silmek yerel ilerlemeyi kaybettirebilir.
4. İmzalı son sürümde her iki mağazanın güncel kurallarını ve içerik beyanlarını tekrar doğrulayın. Yayın ve gönderim için ayrıca onay alın.

## Apple ve CI

[CI yönergesindeki](CI_DOGRULAMA.md) doğrulanmış Team ID ve Bundle ID ile yetkili bir Mac veya izinli bir GitHub deposu gerekiyor. Simülatör işini çalıştırıp [iOS kontrol listesini](IOS_DERLEME_HAZIRLIGI.md) tamamlayın. İki dilde gerçek iPhone ve 13 inç iPad görüntülerini inceleyin. Cihaz arşivi ve TestFlight için ayrıca Apple Distribution, uygun provisioning profile ve App Store Connect yetkisi gerekiyor. Xcode arşivi, IPA, App Store yüklemesi ve son kullanıcı erişimi henüz yok.
