# Mağazaya geçmeden önce · 0.7.0 RC2

**30 Aralık 2026 · STORE METADATA BLOCKED · ACCOUNT REQUIREMENTS NOT VERIFIED.** Bu kontrol listesi resmî kamu belgelerine ve yerel dosyalara dayanır. Mağaza kaydı, gönderim veya site yayını yapılmadı. Hesap türü, haklar ve bölgesel beyanlar konsolda ayrıca doğrulanmalı.

## RC2 yerel kontrolü

Üç tarayıcı motorunda 120 yerleşim ve 120 bağlantı kontrolü geçti. Metin denetimi 16 TR/EN alanını, görsel denetimi 20 Android görüntüsünü ve dokuz ikon kaynağını sınadı. [Seçilen 18 dosyanın](../build/play/0.7.0-rc2/) SHA-256 özeti tek tek RC1 ile eşleşti. Dört taslakta iletişim eksikleri devam ediyor. **SUPPORT CONTACT BLOCKED · PUBLIC URL BLOCKED.** Gerekli onaylar ve her eksik için kapatma testi [yayın planında](YAYIN_ENGEL_KAPATMA_PLANI.md).

## Yayıncıdan gereken bilgiler

[Statik denetim](../tools/check_public.py) dört sayfadaki alanları tek tek okudu. Aşağıdaki sayılar sayfa sayısıdır. Aynı iletişim kanalı birden çok sayfada kullanılabilir.

| Eksik alan | Durum | Yayıncının sağlaması gereken bilgi | Sonraki doğrulama |
|---|---|---|---|
| Yayıncı · 4/4 | BLOCKED | Mağazada görünecek gerçek kişi veya kuruluş adı ve politikanın yürürlük tarihi | Adı görünür iletişim bölümünde ve `meta[name=author]` alanında eşleştirin. Gerçek yayın tarihini sayfanın taslak tarihinden ayırın. |
| Destek e-postası · 2/2 | SUPPORT CONTACT BLOCKED | Yanıtlanan, mağazada gösterilmesine izin verilen destek adresi | Her iki destek sayfasındaki `#contact` bölümüne e-posta bağlantısı ekleyin. Yetkiyle test iletisi gönderip yanıtı doğrulayın. |
| Gizlilik başvuru kanalı · 2/2 | BLOCKED | Taleplerin iletileceği gerçek e-posta adresi veya güvenli başvuru sayfası | Her iki gizlilik sayfasındaki `#contact` bölümüne bu bağlantıyı ekleyin. Yayıncı, başvuruların kime ulaştığını ve saklama süresini doğrulamalı. |
| Destek ve gizlilik URL’leri · 4/4 | PUBLIC URL BLOCKED | Onaylı HTTPS alan adı, varsa site alt dizini, barındırma izni ve günlüklerin işlenme biçimi | Her sayfanın `link[rel=canonical]` adresini doğru dil ve konuya bağlayın. Son dağıtımda sertifikayı, yönlendirmeleri, anonim erişimi ve dil geçişini sınayın. |

Bu HTML işaretleri yerel kontrol aracının kullandığı düzendir. Gerçek bilgiler eklenince dört taslak uyarısını kaldırın. İletişim adreslerine test iletisi göndermek ve dışarıda yayın yapmak için ayrıca izin gerekir.

## HTTPS barındırma hazırlığı

1. `python -B tools/check_public.py --static` yalnız yerel dosyaları okur. Dört HTML sayfası, bir stil dosyası ve oyun simgesi doğrulandı. Denetim yabancı kaynak bağlantısı, yanlış dil, eksik bölüm hedefi, aktif içerik, kimlik ve yedek açıklaması gibi konuları kontrol ediyor. Bellekte oluşturulan 15 hatalı örnek reddedildi.
2. `python -B tools/check_public.py --require-metadata` eksik bilgi olduğunda **2** ile çıkar. RC2’de beklenen sonuç alındı. Alanların dolu olması, yayıncı kimliğinin veya adresin gerçekten çalıştığının kanıtı olmaz.
3. `python -B tools/check_public.py --preview` ile [yerel önizleme ZIP’i](../build/web/KivrimKargo-0.7.0-rc2-PREVIEW-ONLY.zip) üretildi. Dosya listesi, içerik eşitliği ve CRC doğrulandı. Arşiv 11.485 bayt. SHA-256 `2d6683d123021dac0e47becca59317fc16c31b20e5462138736c3f433476cd0a`. Bu kopya taslak uyarılarını içeriyor. Kamusal dağıtım için kullanmayın.
4. Arşiv altı dosyaya ek olarak [`_headers` biçiminde](https://developers.cloudflare.com/pages/configuration/headers/) bir sunucu ayarı örneği içerir. Barındırma sağlayıcısı seçilmedi. Bu biçimi desteklemeyen sunucuda aynı dört başlığı sunucu yapılandırmasına aktarın. HTML ve CSS için UTF-8, SVG için `image/svg+xml` kullanın. Dizin listesini kapatın ve her dizinde `index.html` sunun.
5. Gerçek bilgilerle kontrolü ve `python -B tools/check_public.py --all` testini tekrarlayın. Yayın onayı alınınca yalnız doğrulanan dört güncel sayfayı, `parcel.svg` ve `post.css` dosyalarını, gerekiyorsa sunucu ayarlarını dağıtın. HTTP’den HTTPS’ye yönlendirmeyi ve geçerli alan adı sertifikasını sağlayıcıda etkinleştirin. Depoyu, kayıtları veya `build/` dizinini yayımlamayın.
6. Her iki dilde destek ve gizlilik adreslerini oturumsuz açın. HTTPS üzerinden 200 yanıtı, doğru `lang`, yerel kaynaklar, güvenlik başlıkları ve mobil yerleşim kontrol edilmeli. Erişim için hesap veya bölge kısıtı olmamalı. **Canlı HTTPS ve alan adı doğrulaması NOT TESTED.**

## Google Play

| Konu | Yerel bulgu ve sonraki adım |
|---|---|
| Hedef API | 31 Ağustos 2026’dan itibaren telefonlar için yeni uygulama ve güncellemelerde [Android 16 / API 36 veya üstü](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en) gerekiyor. Aday paketlerin manifestleri [Android raporunda](ANDROID_YAYIN.md). |
| Paket ve imza | Yeni oyun için [AAB](https://developer.android.com/guide/app-bundle) ve [Play App Signing](https://developer.android.com/studio/publish/app-signing) gerekiyor. Yayıncıya ait yükleme sertifikası bekleniyor. RC1’in yerel kodu 7. RC2 için kod 8’in önceki tüm Play yüklemelerinden yüksek olduğu ve `com.kivrimkargo.game` kimliğinin uygunluğu konsolda doğrulanmalı. |
| 16 KB | Android 15 ve üzerini hedefleyen yeni uygulama ve güncellemeler için [1 Kasım 2025 koşulu](https://android-developers.googleblog.com/2025/05/prepare-play-apps-for-devices-with-16kb-page-size.html) geçerli. ELF hizalaması, AAB, APK ve çalışma ortamı sonuçları [paket denetiminde](ANDROID_YAYIN.md) ayrı gösteriliyor. Gerçek ARM cihazı bekliyor. |
| Listeleme | İçeriğe uygun [Oyun → Bulmaca](https://support.google.com/googleplay/android-developer/answer/9859673?hl=en) öneriliyor. Hesapta seçim yapılmadı. [TR ve EN metinleri](MAGAZA_METINLERI.md) ile [telefon görselleri](magaza/README.md) yerel. [Google Play görsel kılavuzu](https://support.google.com/googleplay/android-developer/answer/9866151?hl=en) cihaz türü başına en fazla sekiz görüntüye izin veriyor. |
| Test erişimi | [13 Kasım 2023’ten sonra oluşturulan kişisel geliştirici hesaplarında](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en) üretim erişimi başvurusu öncesinde en az 12 katılımcının kapalı teste kesintisiz en az 14 gün kayıtlı kalması gerekiyor. Katılım takibi, geri bildirim ve üretime erişim başvurusu ayrıca yapılır. Hesabın türü, açılış tarihi ve mevcut üretim erişimi bilinmiyor. Emülatör ve gönüllü oturumları bu şartı karşılamaz. |
| Veri ve erişim | Oyunda hesap, reklam, ödeme ve ağ izni yok. Uygulama erişimi ve reklam beyanı ile [Veri güvenliği](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en) formunu son imzalı paket üzerinden doğrulayın. [Taslak](GIZLILIK_VE_IZINLER.md) cihaz dışına veri gönderilmediği bulgusuna dayanıyor. |
| Gizlilik ve destek | [Google](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en) herkese açık, oturum veya bölge engeli bulunmayan politika URL’si ile oyun içinde metin veya bağlantı istiyor. Ayarlar’daki metin çalışıyor. [İletişim e-postası](https://support.google.com/googleplay/android-developer/answer/9859152?hl=en) zorunlu. Yayıncı adı ve doğrulanmış destek adresi bekleniyor. |
| Yaş ve içerik | Yayıncı [hedef yaş gruplarını](https://support.google.com/googleplay/android-developer/answer/9867159?hl=en) belirlemeli. Çocuklar seçilirse Families gereksinimleri, SDK’lar, Android kimliğinin cihazda işlenmesi ve mağaza sunumu yeniden gözden geçirilmeli. [IARC anketi](https://support.google.com/googleplay/android-developer/answer/9859655?hl=en) ve Apple yanıtları [taslak](GIZLILIK_VE_IZINLER.md) aşamasında. **AGE RATING NOT SUBMITTED.** |

## İki mağazada ortak hazırlık

**Yerel metin denetimi · PASS.** `python -B tools/check_copy.py` 16 alanı ve açıklamalardaki özellikleri denetledi. Aşağıdaki uzunluklar TR / EN sırasındadır. Tanıtım ve anahtar kelimeler Apple içindir. Sürüm notları Google Play’in 500 karakterlik sınırına da uyuyor.

| Ad | Alt başlık | Kısa | Uzun | Tanıtım | Anahtar kelime | Sürüm notu |
|---|---|---|---|---|---|---|
| 12 / 12 | 21 / 23 | 76 / 60 | 1.182 / 1.190 | 137 / 141 | 77 / 73 UTF-8 baytı | 173 / 179 |

[TR gizlilik](../public/tr/privacy/index.html), [EN privacy](../public/en/privacy/index.html), [TR destek](../public/tr/support/index.html) ve [EN support](../public/en/support/index.html) sayfaları yerel taslak. **IN-APP PUBLIC PRIVACY LINK BLOCKED.** Politika adresleri doğrulanınca oyunun diline uygun, isteğe bağlı bağlantı ekleyin. Bağlantı başarısız olduğunda [Ayarlar → Gizlilik](GIZLILIK_VE_IZINLER.md) özeti çevrim dışı okunabilmeli.

Fiziksel Android, iPhone ve iPad’de kurulum, dokunma, ses, kayıt, ekran döndürme ve performansı sınayın. [Gönüllü formunu](OYUNCU_TEST_FORMU.md) ayrı bir test cihazında kullanın. İmzası uyuşmayan kurulumu silmek yerel ilerlemeyi kaybettirebilir.

## Apple ve CI

[CI yönergesindeki](CI_DOGRULAMA.md) doğrulanmış Team ID ve Bundle ID ile yetkili bir Mac veya izinli bir GitHub deposu gerekiyor. Simülatör işini çalıştırıp [iOS kontrol listesini](IOS_DERLEME_HAZIRLIGI.md) tamamlayın. Cihaz arşivi ve TestFlight için ayrıca Apple Distribution, uygun provisioning profile ve App Store Connect yetkisi gerekiyor.

| Alan | Durum | Yayına geçiş koşulu |
|---|---|---|
| iPhone görselleri · TR / EN | BLOCKED | Gerçek iPhone simülatöründen iki dilde yerel çözünürlükte çekim. |
| 13 inç iPad görselleri · TR / EN | BLOCKED | iPad simülatöründe ayrı iki dil turu. Her iki cihazda [Apple boyutları](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/), güvenli alan ve metin taşmaları sınanmalı. Android görüntüleri dönüştürülmedi. |
| Simge | PARTIAL | [1024 × 1024 kaynak](../assets/brand/ios-1024.png) mevcut. Gerçek Xcode paketinde ve cihaz görünümünde doğrulanmalı. |
| App Privacy | PARTIAL | [Apple’ın veri tanımı](https://developer.apple.com/app-store/app-privacy-details/) uyarınca kaynak kodu yerel işlemeye işaret ediyor. Son uygulamanın SDK’ları ve gizlilik manifesti görülmeden kesin beyan verilemez. |
| Destek ve politika | BLOCKED | [Destek sayfası gerçek iletişim bilgisi sağlamalı](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/). [Politika bağlantısı](https://developer.apple.com/app-store/review/guidelines/#privacy) mağazada ve uygulama içinde bulunmalı. |
| Yaş | AGE RATING NOT SUBMITTED | [Taslağı](GIZLILIK_VE_IZINLER.md) son iOS sürümüyle karşılaştırın. Hedef yaş seçilmedi. |

İmzalı son sürümde her iki mağazanın güncel içerik ve veri beyanlarını tekrar doğrulayın. Gönderim ve yayın ayrıca onay gerektirir.
