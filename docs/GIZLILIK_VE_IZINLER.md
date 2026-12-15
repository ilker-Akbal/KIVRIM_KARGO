# KIVRIM KARGO · Gizlilik, izinler ve içerik · 0.6.0

**15 Aralık 2026 · PARTIAL.** Bu dosya yerel incelemeyi ve yayın öncesi taslakları içerir. Mağaza beyanı gönderilmedi. Yayıncının doğrulanmış adı ve gizlilik iletişim kanalı ile herkese açık politika URL’si eksik. **Politikanın yayımlanması ve resmî mağaza işlemleri BLOCKED.**

## Gizlilik politikası taslağı · TR

**KIVRIM KARGO · 0.6.0**

Oyun çevrim dışı çalışır. Hesap açmanız veya adınızı, adresinizi ya da iletişim bilgilerinizi vermeniz gerekmez. Oyunda reklam, uygulama içi ödeme ve diğer oyuncularla mesajlaşma yoktur.

**Cihazınızda neler saklanır?** Kaldığınız yerden devam edebilmeniz için oyun son oynadığınız rotayı, açtığınız ve tamamladığınız bölümleri, en iyi hamle sayılarını, istasyon geliştirmelerini ve altın plakaları saklar. Pullar ve albüm kartları bu kayıttan hesaplanır. Dil, ses, yazı boyutu, kontrast ve animasyon tercihleri de cihazınızda kalır.

**Cihaz bilgileri nasıl kullanılır?** Oyun dokunuşları ve tuşları hamleleriniz için, ekran ölçülerini düğmeleri yerleştirmek için kullanır. Android’de Godot oyun motoru başlarken sistemin sağladığı Android kimliğini yerel olarak okur. Oyun bu kimliği profilinize yazmaz, sizi izlemek için kullanmaz ve göndermez. Konumunuza, kameranıza veya mikrofonunuza erişim istemez.

**Paylaşım ve saklama.** Oyun bilgilerinizi bize, reklam ağlarına veya başka kişilere iletmez. Oyun sunucusu ya da bulut kayıt hizmeti yoktur. Oyun, kayıt bozulursa ilerlemenizi kurtarabilmek için aynı uygulama alanında bir yedek tutar. Oyun kaydı ve yedeği, yenilenene veya silinene kadar bu cihazda kalır. İşletim sisteminizin kendi yedekleme ve cihaz taşıma ayarları ayrıca geçerli olabilir.

**Silme.** Android’de sistem ayarlarından oyunun uygulama verilerini temizlemek yerel kaydı ve yedeği siler. Windows’ta oyunu kapattıktan sonra oyunun kullanıcı verisi klasöründeki `profile.json`, `profile.json.bak` ve varsa bunlara ait `.tmp` dosyalarını kaldırabilirsiniz. Bu işlem ilerlemenizi ve ayarlarınızı siler. Bizde geri yükleyebileceğimiz bir kopya bulunmaz.

## Draft privacy policy · EN

**KIVRIM KARGO · 0.6.0**

The game works offline. You don’t need an account, a name, an address or contact details to play. There are no ads, in-app payments or messages between players.

**What stays on your device?** To let you continue playing, the game saves your last route, unlocked and completed levels, best move counts, station upgrades and gold plaques. It calculates your stamp balance and album cards from this record. It also remembers your language, sound, text size, contrast and animation settings.

**How does the game use device information?** It uses taps and key presses to play and screen dimensions to position controls. On Android, the Godot engine reads the system’s Android ID locally at startup. The game does not save this ID in your profile, use it to track you or send it anywhere. It does not ask for access to your location, camera or microphone.

**Sharing and retention.** The game does not send your information to us, ad networks or anyone else. There is no game server or cloud save service. The game keeps a backup in the same app storage to recover from a damaged save. Your save and backup stay on the device until replaced or deleted. Your operating system’s own backup and device transfer settings may also apply.

**Deletion.** On Android, clearing the game’s app data in system settings removes your local save and backup. On Windows, close the game and remove `profile.json`, `profile.json.bak` and any matching `.tmp` files from the game’s user data folder. This deletes your progress and settings. We have no copy to restore.

---

## Yayıncı için teknik inceleme

Yukarıdaki iki metne yayımdan önce gerçek yayıncı adı, iletişim yöntemi ve yürürlük tarihi eklenmeli. Bir destek kanalı açıldığında bu kanaldan gelen bilgilerin kullanım amacı ve saklama süresi ayrıca açıklanmalı. iOS metnine, gerçek pakette doğrulanmış silme ve yedekleme davranışı eklenmeli. Aşağıdaki teknik notlar mağaza sayfasına kopyalanmaz.

0.6.0 kaynaklarında [Ayarlar → Gizlilik](../scripts/ui/menus.gd) yoluyla Türkçe ve İngilizce çevrim dışı özet açılıyor. [Uygulama metni](../scripts/ui/strings.gd) Android kimliğini, kaydı, yerel yedeği ve silmeyi açıklıyor. Yayıncı bilgisi ve bağlantısı bu özette de eksik.

### Kaynak ve veri akışı

| Alan | Gözlem |
|---|---|
| Oyun ve ekran | [Ana sahne](../scripts/main.gd), [giriş](../scripts/screen.gd) ve [dokunma](../scripts/ui/pointer.gd) kodu pencere ölçülerini, güvenli alanı, dokunma, fare ve tuş olaylarını yerelde işler. Hamle geçmişi ve [ipucu araması](../scripts/core/solver.gd) cihaz belleğindedir. Profilde tuş, dokunma akışı veya hamle dizisi yok. |
| Kayıt | [Profil kodu](../scripts/services/profile.gd) `user://profile.json` ve `.bak` kopyasına yazar. Önce `.tmp` oluşturur, geri okur ve doğrular. JSON düz metindir. SHA-256 sağlama toplamı bozulma kontrolü içindir. Kayıt şifreli değildir. Sunucuya veya ortak dosya alanına kopyalama işlevi yok. |
| İçerik | [Bölüm okuyucu](../scripts/core/levels.gd), [sesler](../scripts/services/sound.gd), [iki dil](../scripts/ui/strings.gd), görseller ve lisanslar uygulama içinden yüklenir. Bulmacalar ve vitrinler ağ istemez. |
| Ağ, hesap ve üçüncü taraflar | Oyun sahne ve betiklerinde uzak adres, HTTP istemcisi, soket bağlantısı, WebView, oturum açma, konum, medya alma, reklam kimliği, sosyal paylaşım ya da başka uygulamaya profil aktarma akışı saptanmadı. Geliştiriciye telemetri veya çökme gönderme kodu yok. |
| SDK ve araçlar | Godot, AndroidX ve yerel ses/görsel kaynakları kullanılıyor. Oyun tarafında AdMob, Google Play Billing, StoreKit, analitik ya da çökme raporlama eklentisi yok. Test profilleri, ölçüm araçları ve laboratuvar APK’sı yayın akışından ayrı. İşletim sistemi veya mağazanın kendi tanılama işlemleri bu kod taramasının dışında. |

### Android izin raporu

Başlangıçta `2a2ef08` kaynaklarını ve eski `build/android/KivrimKargo-debug.apk` dosyasını inceledik. 0.5.0 paketinin SHA-256 özeti `11624f8b557627d03670b43e298e4b68a85f2e0ed58fd8e98074786921f6ed3a`. Aynı dosya adı yeni derlemede tekrar kullanılıyor.

Tüm paketlerin kimliği `com.kivrimkargo.game`. Aşağıdaki güncel dosya adları `build/android/` klasörüne göre verilmiştir. **TEST ONLY** paketleri üretim anahtarıyla imzalanmadı.

| İncelenen paket | Sürüm · kod | min / hedef SDK | İstenen izin | Debug | allowBackup | DEX / sınıf |
|---|---|---|---|---|---|---|
| Başlangıç debug APK | 0.5.0 · 5 | 24 / 36 | 0 | Evet | false | 13 / 3.887 |
| `KivrimKargo-debug.apk` | 0.6.0 · 6 | 24 / 36 | 0 | Evet | false | 13 / 3.887 |
| `KivrimKargo-0.6.0-TEST-ONLY.aab` | 0.6.0 · 6 | 24 / 36 | 0 | Hayır | false | 1 / 3.882 |
| `KivrimKargo-0.6.0-TEST-ONLY-universal.apk` | 0.6.0 · 6 | 24 / 36 | 0 | Hayır | false | 1 / 3.882 |

**Manifest denetimi · PASS.** APK’larda Android SDK Build Tools 36.1.0 içindeki `aapt2 dump permissions`, `dump badging` ve `dump xmltree … --file AndroidManifest.xml` çıktıları, AAB’de bundletool 1.18.3 ile `dump manifest --module=base` çıktısı incelendi. [Paket doğrulayıcı](../tools/android_verify.py) bu manifestleri ayrıca denetliyor. Dört pakette de `INTERNET`, `ACCESS_NETWORK_STATE`, `AD_ID`, konum, kamera, `RECORD_AUDIO`, depolama, medya ve faturalandırma izni yok. 0.6.0 debug APK’sında [kabuk üzerinden profilleme](https://developer.android.com/guide/topics/manifest/profileable-element) açık. Test imzalı AAB ve evrensel APK’da bu öğe yok.

AndroidX `ProfileInstallReceiver` üzerindeki [android:permission](https://developer.android.com/guide/topics/manifest/receiver-element) çağrıyı gönderen taraftan `android.permission.DUMP` ister. Oyun bu izni talep etmiyor. `FileProvider` ve `InitializationProvider` dışa kapalı. [Android’in yedekleme açıklamasına](https://developer.android.com/identity/data/autobackup) göre `allowBackup=false` bazı cihazlarda cihazdan cihaza sistem aktarımını önlemeyebilir.

**Cihaz kimliği.** Kurulu Godot 4.7.2 şablonunun `android_source.zip` arşivindeki debug ve release `godot-lib.template_*.aar` dosyalarının `classes.jar` içeriğini inceledik. `Godot` kurucusu `GodotIO` oluşturuyor. Bu sınıfın kurucusu `Settings.Secure.getString` ile `android_id` okuyup `uniqueId` alanında tutuyor. Android 8 ve sonrasında [ANDROID_ID](https://developer.android.com/reference/android/provider/Settings.Secure#ANDROID_ID) imza anahtarı, kullanıcı ve cihaz bileşimine bağlı. Proje betikleri `OS.get_unique_id()` çağırmıyor. Profilde tanımlayıcı alanı bulunmuyor. AndroidX ve Godot içinde kamera veya kimlik ile ilgili bir API adının geçmesi tek başına sunucu aktarımı kanıtı sayılmaz.

**Paket taramasının kapsamı.** Dört paketin tüm DEX dosyalarında ve arşiv yollarında Google Mobile Ads, Google Analytics, Firebase, Crashlytics, Play Billing, Facebook Ads, Unity Ads, AppLovin, Sentry, Bugsnag, AppsFlyer, Adjust, Mixpanel, Segment, Flurry ve Amplitude için bilinen ad alanları aranıp eşleşme bulunmadı. Üç mimaride yalnızca `libgodot_android.so` ve `libc++_shared.so` vardı. Her pakette 162 bölüm vardı. Araç, test veya profil JSON’u görülmedi. Statik tarama, adları değiştirilmiş tüm kodları saptama garantisi vermez. Ağ trafiği kaydı **NOT TESTED**.

### Google Play Data Safety

- [x] [Data Safety tanımına](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en) göre yalnız cihazda kalan profil, tercihler ve Android kimliği için cihaz dışına veri toplama saptanmadı. Başka bir uygulamaya veya üçüncü tarafa paylaşım da saptanmadı. Mevcut taslakta toplama ve paylaşma sorusuna **Hayır** önerilir.
- [x] Hesap oluşturma, reklam, izleme ve sunucu kaydı yok. Ağ aktarımı olmadığı için aktarım şifreleme testi veya bağımsız güvenlik sertifikası beyan edilmedi.
- [ ] Gerçek dağıtım paketiyle tüm SDK’ları, bölgeleri ve etkin sürümleri tekrar denetleyin. Yalnız dahili test kanalına özgü form istisnasını üretim sürümüne uygulamayın.
- [ ] [Google Play kullanıcı verileri politikası](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en) uyarınca Play Console’a herkese açık, giriş veya bölge kısıtı olmayan, ziyaretçilerin düzenleyemediği bir web sayfası girin. PDF kabul edilmez. Oyun içindeki metni veya bağlantıyı aynı politikayla eşleştirin. Veri toplanmasa da politika ve iletişim bilgisi gerekiyor.

### Apple App Privacy

- [x] [Apple’ın toplama ve izleme tanımları](https://developer.apple.com/app-store/app-privacy-details/) uyarınca eldeki oyun koduna göre **Data Not Collected** ve **izleme yok** yanıtları önerilir. Cihaz içinde hesaplanan ilerleme ve rekorlar geliştiriciye gitmiyor.
- [ ] **iOS BUILD BLOCKED.** Kurulu `ios.zip` şablonundaki `PrivacyInfo.xcprivacy` içinde yer tutucular var. Oluşan uygulamanın gizlilik manifesti, izin açıklamaları ve SDK raporu henüz doğrulanmadı. macOS’ta arşivdeki gerçek `Info.plist`, yetkiler, [gerekçe gerektiren API’ler](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api), [SDK imzaları ve manifestleri](https://developer.apple.com/support/third-party-SDK-requirements/) ile Xcode gizlilik raporunu inceleyin. Profil, tanılama, kimlik ve oyun verisi yanıtlarını buna göre sonlandırın.
- [ ] [App Review 5.1.1(i)](https://developer.apple.com/app-store/review/guidelines/#privacy) uyarınca herkese açık politika bağlantısını App Store Connect’e ve uygulama içinde kolay ulaşılır bir yere ekleyin. Çevrim dışı özet tek başına bu bağlantı gerekliliğini karşılamaz.

## İçerik ve yaş derecelendirmesi

**Resmî sonuç yok.** [Google Play IARC süreci](https://support.google.com/googleplay/android-developer/answer/9859655?hl=en), [Apple soru başlıkları](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions/) ve [Apple derecelendirme adımları](https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating/) temel alındı. Aşağıdaki yanıtlar herkese açık kılavuzlardan ve oyundan hazırlanmıştır. Canlı konsolların bölgeye göre değişebilen soruları doldurulmadı.

| Konu | Önerilen yanıt ve dayanak |
|---|---|
| Tür | Tek oyunculu mantık bulmacası. [Kurallar](../scripts/core/rules.gd) paketleri çerçeveye ve işaretli karelere yerleştirmeyi sınar. |
| Şiddet, silah, kan, korku | Yok. Çarpılar ve kısa uyarı sesleri geçersiz hamleyi gösterir. Canlılara zarar verme, dövüş veya korku sahnesi yok. |
| Dil, yetişkin temaları, cinsellik, çıplaklık, madde kullanımı, sağlık | Yok. Metinler teslimat, oyun kuralları ve ayarlarla ilgilidir. Flört, tedavi ve sağlık önerisi yok. |
| Kumar, benzetimli kumar, yarışma, rastgele ödül | Yok. İlk teslimat başına sabit bir pul, her dokuz teslimata bir kart var. Kişisel rekor yerel. Bahis, sıralama ve rastgele kutu yok. |
| Reklam, satın alma, dijital ürün satışı | Hayır. Pul kazanılır ve belirli süslemelere harcanır. Para karşılığı alınamaz veya nakde çevrilemez. |
| İnternet, kullanıcı etkileşimi, konum, kullanıcı içeriği | Hayır. Serbest tarayıcı, ağdan indirilen bölüm, sohbet, sosyal akış, kullanıcı paylaşımı veya konum gösterimi yok. |
| Kişisel veri, ebeveyn denetimi, yaş doğrulaması | Oyuncudan kimlik bilgisi istenmiyor. Android’in yerel kimlik okuması yukarıda açıklanıyor. Oyun içinde yaş doğrulaması veya ebeveyn denetim aracı yok. |
| Çocuklara özgü işlevler | Çocuk profili ve çocuklara özel mod yok. Renkli çizimler ve maskot, hedef kitle değerlendirmesinde dikkate alınmalı. |

Hedef yaş grubunu yayıncı kararlaştırmalı. Çocuklar hedef kitleye dahil edilirse [Google Play Aileler koşulları](https://support.google.com/googleplay/android-developer/answer/9867159?hl=en) ve Apple’ın [Kids Category kuralları](https://developer.apple.com/app-store/review/guidelines/#kids-category) ayrıca değerlendirilir. Resmî anket sonucundan önce mağaza metnine yaş etiketi eklenmemeli.

## Gelir modeli

[Önceki karar](GELIR_MODELI_KARARI.md) korunuyor. 162 bulmaca, ipucu ve geri alma ücretsiz. 162 kazanılabilir pul, altı istasyonun 18 aşamasına 108 ve altı altın plakaya 54 pul olarak yetiyor. Reklam, ödeme SDK’sı, ücretli destekçi paketi ve pul satışı yok. İleride kozmetik bir teklif ancak ayrı onayla ele alınabilir. Böyle bir değişiklikte SDK, veri akışı, ebeveyn denetimi, yaş, ödeme ve mağaza beyanları tekrar incelenmeli.
