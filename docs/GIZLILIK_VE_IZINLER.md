# KIVRIM KARGO · Gizlilik, izinler ve içerik · 0.7.0

**30 Aralık 2026 · RC2 · PARTIAL.** Gizlilik ve destek metinlerinin güncel kopyaları aşağıdaki dört HTML dosyasında. RC1’den bu yana içerik değişmedi. Site yayımlanmadı ve mağazalara beyanda bulunulmadı.

| Sayfa | Türkçe | English | Yayın durumu |
|---|---|---|---|
| Gizlilik | [Gizlilik politikası](../public/tr/privacy/index.html) | [Privacy policy](../public/en/privacy/index.html) | PUBLIC PRIVACY URL BLOCKED |
| Destek | [Oyuncu desteği](../public/tr/support/index.html) | [Player support](../public/en/support/index.html) | PUBLIC SUPPORT URL BLOCKED |

**IN-APP PUBLIC PRIVACY LINK BLOCKED.** Gerçek adres doğrulanmadığından uygulamaya harici bağlantı eklenmedi. [Ayarlar → Gizlilik](../scripts/ui/menus.gd) çevrim dışı çalışır. RC2’de Android API 36 emülatöründe [Türkçe](ekranlar/v8/privacyTR.png) ve [İngilizce](ekranlar/v8/privacyEN.png) ekranları açıldı. Özetin içerik tarihi 15 Aralık, HTML taslaklarının tarihi 16 Aralık 2026.

### Yayımdan önce

1. Yayıncının doğrulanmış adı, destek e-postası, gizlilik iletişimi ve yürürlük tarihini her iki dile ekleyin. Destek talepleri ve barındırma günlükleri için uygulanacak veri işleme ve saklama koşullarını gerçek hizmete göre açıklayın. Kişisel kayıt dosyası talep etmeyin.
2. Sayfalarda doğrulanmış Android ve Windows davranışı anlatılıyor. iOS desteği duyurulmadan önce gerçek paketteki silme, yedekleme ve izinleri ekleyin.
3. Yayıncı onayından sonra [barındırma hazırlığını](MAGAZA_EKSIKLERI.md) uygulayın. Her dilde gizlilik ve destek sayfasının giriş gerektirmeden açıldığını ve bağlantıların aynı dili koruduğunu sınayın. [Mağaza alanlarına](MAGAZA_METINLERI.md) gerçek URL’leri girin. Yerel deneme adresi kullanmayın.
4. Doğrulanmış politika adresiyle isteğe bağlı uygulama bağlantısını ekleyin. İnternetsizken yine yerel metin açılmalı. Dil yönlendirmesi ve hata davranışını ayrıca sınayın.

## Yerel web kontrolü

**RC2 statik denetimi · PASS.** `python -B tools/check_public.py --static` iki dilde yerel gezinmeyi, sayfa kaynaklarını, Android kimliği ve yedek açıklamalarını denetledi. İki dilin menüleri kendi gizlilik ve destek sayfalarını açıyor. Dil seçici aynı konunun karşı dildeki sayfasına gidiyor.

**RC2 yerel HTTP · PASS.** Tarayıcıdan bağımsız olarak geçici yerel sunucu üzerinden dört sayfa, CSS ve SVG istendi. Altı yanıt da 200 döndü. MIME türleri doğru, gövdeler önizleme ZIP’indeki karşılıklarıyla aynıydı. `Content-Security-Policy`, `X-Content-Type-Options`, `Referrer-Policy` ve `Permissions-Policy` başlıkları altı yanıtta da kontrol edildi. Sunucu kapatıldı.

**SUPPORT CONTACT BLOCKED · PUBLIC URL BLOCKED.** Yayıncı, destek ve gizlilik kanalları ile herkese açık adresler eksik. `--require-metadata` bu nedenle 2 koduyla durdu. [Yayın öncesi kontrol listesi](MAGAZA_EKSIKLERI.md) her alanın hangi sayfada beklendiğini ve yerel önizleme arşivini açıklar.

[Denetim betiği](../tools/check_public.py) tarayıcı kipinde yalnız `127.0.0.1` üzerinde geçici bir sunucu başlatır ve çıkarken kapatır. Python ortamında Playwright 1.57.0 ve tarayıcıları kurulu olmalı. Proje kökünde `python -B tools/check_public.py --all` üç motoru çalıştırır. Parametresiz çalıştırıldığında Chromium kullanılır. 30 Aralık 2026’da RC2 ile üç motor da yeniden çalıştırıldı. Tablodaki RC1 sonuçları her üçünde de tekrarlandı.

| Motor | HTTP sayfası | Yerleşim | Bağlantı | En düşük ölçülen metin kontrastı |
|---|---:|---:|---:|---:|
| Chromium 143.0.7499.4 | 4 | 40 | 40 | 6,43∶1 |
| WebKit 26.0 | 4 | 40 | 40 | 6,43∶1 |
| Firefox 144.0.2 | 4 | 40 | 40 | 6,43∶1 |

- 320×568, 390×844, 844×390, 768×1024 ve 1280×900 görünüm alanlarında %100 ve %200 metin boyutlarıyla **120 yerleşim** denendi. Yatay taşma ile bağlantıların çakışması ve 44 × 44 CSS pikselinden küçük kalması denetlendi.
- JavaScript sayfalarda kapalıydı. Tarayıcı testi dil geçişini, gizlilik ve destek bağlantılarını, bölüm hedeflerini, bağlantı adlarını, başlık ağacını, sayfa dilini, görseli ve alternatif metin alanını kontrol etti. Başka bir kaynağa istek veya çerez gözlenmedi. Chromium’da sekme sırası, görünür odak ve içeriğe atlama da sınandı.
- Bunlar tarayıcıdaki otomatik kontrollerdir. Gerçek telefon, ekran okuyucu ve herkese açık site üzerinden erişim **NOT TESTED**. WebKit denemesi iOS uygulama testi yerine geçmez.

## Yayıncı için teknik inceleme

### Kaynak ve veri akışı

| Alan | Gözlem |
|---|---|
| Oyun ve ekran | [Ana sahne](../scripts/main.gd), [giriş](../scripts/screen.gd) ve [dokunma](../scripts/ui/pointer.gd) kodu pencere ölçülerini, güvenli alanı, dokunma, fare ve tuş olaylarını yerelde işler. Hamle geçmişi ve [ipucu araması](../scripts/core/solver.gd) cihaz belleğindedir. Profilde tuş, dokunma akışı veya hamle dizisi yok. |
| Kayıt | [Profil kodu](../scripts/services/profile.gd) `user://profile.json` ve `.bak` kopyasına yazar. Önce `.tmp` oluşturur, geri okur ve doğrular. JSON düz metindir. SHA-256 sağlama toplamı bozulma kontrolü içindir. Kayıt şifreli değildir. Sunucuya veya ortak dosya alanına kopyalama işlevi yok. |
| İçerik | [Bölüm okuyucu](../scripts/core/levels.gd), [sesler](../scripts/services/sound.gd), [iki dil](../scripts/ui/strings.gd), görseller ve lisanslar uygulama içinden yüklenir. Bulmacalar ve vitrinler ağ istemez. |
| Ağ, hesap ve üçüncü taraflar | Oyun sahne ve betiklerinde uzak adres, HTTP istemcisi, soket bağlantısı, WebView, oturum açma, konum, medya alma, reklam kimliği, sosyal paylaşım ya da başka uygulamaya profil aktarma akışı saptanmadı. Geliştiriciye telemetri veya çökme gönderme kodu yok. |
| SDK ve araçlar | Godot, AndroidX ve yerel ses/görsel kaynakları kullanılıyor. Oyun tarafında AdMob, Google Play Billing, StoreKit, analitik ya da çökme raporlama eklentisi yok. Test profilleri, ölçüm araçları ve laboratuvar APK’sı yayın akışından ayrı. İşletim sistemi veya mağazanın kendi tanılama işlemleri bu kod taramasının dışında. |

**Kayıt silme.** [Profil kodu](../scripts/services/profile.gd) ana dosyayı okuyamazsa aynı dizindeki `profile.json.bak` kopyasını dener. Yalnız ana dosyayı silmek ilerlemeyi sıfırlamayabilir. Windows için [Godot’un varsayılan kullanıcı dizini](https://docs.godotengine.org/en/stable/tutorials/io/data_paths.html) ve proje adı esas alındı. HTML’de ana dosya, yedek ve iki geçici ad açıkça yazılı. Android’de [uygulama verilerini temizlemek](https://support.google.com/android/answer/7431795?hl=en) kayıt ve yedeği kaldırır. Önbellek ayrı tutulur. Gerçek kullanıcı kaydına dokunulmadı.

### Android izin raporu · RC1 karşılaştırma verisi

RC1’de `1d96730` kaynakları, önceki APK ve test AAB’si incelendi. Aşağıdaki ölçüm RC1 öncesi başlangıç ve RC1 paketlerine aittir. Dosya adları sonraki sürümlerde tekrar kullanılabilir. RC2 paket denetimi, imza ve izin sonuçları [Android yayın raporunda](ANDROID_YAYIN.md) ayrı değerlendirilir.

Tüm paketlerin kimliği `com.kivrimkargo.game`. Dosya adları ilk üretildikleri `build/android/` klasörüne göre verilmiştir. **TEST ONLY** paketleri üretim anahtarıyla imzalanmadı.

| İncelenen paket | Sürüm · kod | min / hedef SDK | İstenen izin | Debug | allowBackup | DEX / sınıf |
|---|---|---|---|---|---|---|
| Başlangıç debug APK | 0.6.0 · 6 | 24 / 36 | 0 | Evet | false | 13 / 3.887 |
| `KivrimKargo-debug.apk` | 0.7.0 · 7 | 24 / 36 | 0 | Evet | false | 13 / 3.887 |
| `KivrimKargo-0.7.0-TEST-ONLY.aab` | 0.7.0 · 7 | 24 / 36 | 0 | Hayır | false | 1 / 3.882 |
| `KivrimKargo-0.7.0-TEST-ONLY-universal.apk` | 0.7.0 · 7 | 24 / 36 | 0 | Hayır | false | 1 / 3.882 |

**Manifest denetimi · PASS.** APK’larda Android SDK Build Tools 36.1.0 içindeki `aapt2 dump permissions`, `dump badging` ve `dump xmltree … --file AndroidManifest.xml` çıktıları, AAB’de bundletool 1.18.3 ile `dump manifest --module=base` çıktısı incelendi. [Paket doğrulayıcı](../tools/android_verify.py) bu manifestleri ayrıca denetliyor. 0.7.0 paketlerinin hiçbirinde `INTERNET`, `ACCESS_NETWORK_STATE`, `AD_ID`, konum, kamera, `RECORD_AUDIO`, depolama, medya ve faturalandırma izni yok. 0.7.0 debug APK’sında [kabuk üzerinden profilleme](https://developer.android.com/guide/topics/manifest/profileable-element) açık. Test imzalı AAB ve evrensel APK’da bu öğe yok.

AndroidX `ProfileInstallReceiver` üzerindeki [android:permission](https://developer.android.com/guide/topics/manifest/receiver-element) çağrıyı gönderen taraftan `android.permission.DUMP` ister. Oyun bu izni talep etmiyor. `FileProvider` ve `InitializationProvider` dışa kapalı. [Android’in yedekleme açıklamasına](https://developer.android.com/identity/data/autobackup) göre `allowBackup=false` bazı cihazlarda cihazdan cihaza sistem aktarımını önlemeyebilir.

**Cihaz kimliği.** Kurulu Godot 4.7.2 şablonunun `android_source.zip` arşivindeki debug ve release `godot-lib.template_*.aar` dosyalarının `classes.jar` içeriğini inceledik. `Godot` kurucusu `GodotIO` oluşturuyor. Bu sınıfın kurucusu `Settings.Secure.getString` ile `android_id` okuyup `uniqueId` alanında tutuyor. Android 8 ve sonrasında [ANDROID_ID](https://developer.android.com/reference/android/provider/Settings.Secure#ANDROID_ID) imza anahtarı, kullanıcı ve cihaz bileşimine bağlı. Proje betikleri `OS.get_unique_id()` çağırmıyor. Profilde tanımlayıcı alanı bulunmuyor. AndroidX ve Godot içinde kamera veya kimlik ile ilgili bir API adının geçmesi tek başına sunucu aktarımı kanıtı sayılmaz.

**Paket taramasının kapsamı.** Tablodaki paketlerin tüm DEX dosyalarında ve arşiv yollarında Google Mobile Ads, Google Analytics, Firebase, Crashlytics, Play Billing, Facebook Ads, Unity Ads, AppLovin, Sentry, Bugsnag, AppsFlyer, Adjust, Mixpanel, Segment, Flurry ve Amplitude için bilinen ad alanları aranıp eşleşme bulunmadı. Üç mimaride yalnızca `libgodot_android.so` ve `libc++_shared.so` vardı. Her pakette 162 bölüm vardı. Araç, test veya profil JSON’u görülmedi. Statik tarama, adları değiştirilmiş tüm kodları saptama garantisi vermez. Ağ trafiği kaydı **NOT TESTED**.

### Google Play Data Safety

- [x] [Data Safety tanımına](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en) göre yalnız cihazda kalan profil, tercihler ve Android kimliği için cihaz dışına veri toplama saptanmadı. Başka bir uygulamaya veya üçüncü tarafa paylaşım da saptanmadı. Mevcut taslakta toplama ve paylaşma sorusuna **Hayır** önerilir.
- [x] Hesap oluşturma, reklam, izleme ve sunucu kaydı yok. Ağ aktarımı olmadığı için aktarım şifreleme testi veya bağımsız güvenlik sertifikası beyan edilmedi.
- [ ] Gerçek dağıtım paketiyle tüm SDK’ları, bölgeleri ve etkin sürümleri tekrar denetleyin. Yalnız dahili test kanalına özgü form istisnasını üretim sürümüne uygulamayın.
- [ ] [Google Play kullanıcı verileri politikası](https://support.google.com/googleplay/android-developer/answer/10144311?hl=en) uyarınca Play Console’a herkese açık, giriş veya bölge kısıtı olmayan, ziyaretçilerin düzenleyemediği bir web sayfası girin. PDF kabul edilmez. Oyun içindeki metni veya bağlantıyı aynı politikayla eşleştirin. Veri toplanmasa da politika ve iletişim bilgisi gerekiyor.

### Apple App Privacy

- [x] [Apple’ın toplama ve izleme tanımları](https://developer.apple.com/app-store/app-privacy-details/) uyarınca eldeki oyun koduna göre **Data Not Collected** ve **izleme yok** yanıtları önerilir. Cihaz içinde hesaplanan ilerleme ve rekorlar geliştiriciye gitmiyor.
- [ ] **iOS BUILD BLOCKED.** [iOS ön ayarında](../export_presets.cfg) izleme kapalı, kamera, mikrofon ve fotoğraf izin açıklamaları boş. Godot 4.7.2 `ios.zip` şablonundaki `PrivacyInfo.xcprivacy` henüz `NSPrivacyAccessedAPITypes` için `$priv_api_types`, izleme için `$priv_tracking`, veri toplama için `$priv_collection` şablon alanlarını içeriyor. Bu değerlerden son API listesi çıkarılamaz. Oluşan uygulamanın gizlilik manifesti, izin açıklamaları ve SDK raporu henüz doğrulanmadı. macOS’ta arşivdeki gerçek `Info.plist`, yetkiler, [gerekçe gerektiren API’ler](https://developer.apple.com/documentation/bundleresources/describing-use-of-required-reason-api), [SDK imzaları ve manifestleri](https://developer.apple.com/support/third-party-SDK-requirements/) ile Xcode gizlilik raporunu inceleyin. Profil, tanılama, kimlik ve oyun verisi yanıtlarını buna göre sonlandırın.
- [ ] [App Review 5.1.1(i)](https://developer.apple.com/app-store/review/guidelines/#privacy) uyarınca herkese açık politika bağlantısını App Store Connect’e ve uygulama içinde kolay ulaşılır bir yere ekleyin. Çevrim dışı özet tek başına bu bağlantı gerekliliğini karşılamaz.

## İçerik ve yaş derecelendirmesi

**AGE RATING NOT SUBMITTED.** Aşağıdakiler yayıncının resmî anketi doldururken gözden geçireceği önerilerdir. Hedef yaş seçilmedi. Canlı mağaza anketleri ve bölgesel sonuçlar doğrulanmadı. Oyunun [kuralları](../scripts/core/rules.gd), [metinleri](../scripts/ui/strings.gd), [ödül hesabı](../scripts/services/profile.gd), [sesleri](../scripts/services/sound.gd) ve [oyunda çekilen Android görselleri](magaza/README.md) incelendi. Ana menü, bulmaca, engel, rota, istasyon, kart, plaka ve sonuç sahneleri değerlendirmeye dahil.

### Google Play · IARC soru taslağı

[Google Play içerik derecelendirmesi](https://support.google.com/googleplay/android-developer/answer/9859655?hl=en) sürecinde yayıncı geçerli bir iletişim adresiyle oyun kategorisini seçmeli. Aşağıdaki başlıklar canlı formun birebir kopyası değildir.

| Soru | Öneri | Dayanak |
|---|---|---|
| Hangi tür içerik sunuluyor? | Oyun · mantık bulmacası | Tek oyuncu paket zincirini kıvırarak hedefe yerleştiriyor. |
| Şiddet, kan, korku veya tehdit var mı? | Hayır | Çarpılar ve uyarı sesleri geçersiz inişi gösteriyor. Karakterlere zarar verilmiyor. |
| Cinsellik, çıplaklık, yetişkin dili, madde kullanımı veya ayrımcı içerik var mı? | Hayır | Görsellerde paketler, posta istasyonları ve manzaralar bulunuyor. Metinler teslimat ve oyun kurallarını anlatıyor. |
| Kumar, bahse girme veya rastgele ödül var mı? | Hayır | Her ilk teslimat bir pul verir. Her rota tamamlandığında belirli bir kart açılır. Pulu nakde çevirme yok. |
| Reklam veya gerçek parayla dijital ürün satın alma var mı? | Hayır | Vitrin ve istasyonlar yalnız oyunla kazanılan pulları kullanıyor. |
| Kullanıcılar içerik, mesaj veya gerçek konum paylaşabilir mi? | Hayır | Hesap, sohbet, kullanıcı üretimi içerik ve sosyal ağ yok. |
| Sınırsız web erişimi veya ağdan ek içerik sunuluyor mu? | Hayır | 162 bölüm, çizimler ve ipucu araması cihazda. Oyun içinde tarayıcı yok. |

### Apple · Age Rating soru taslağı

[Apple soru başlıkları](https://developer.apple.com/help/app-store-connect/reference/app-information/age-ratings-values-and-definitions/) ve [derecelendirme adımları](https://developer.apple.com/help/app-store-connect/manage-app-information/set-an-app-age-rating/) esas alındı. Sıklık sorularında “Yok”, özellik sorularında “Hayır” öneriliyor.

| Soru grubu | Önerilen yanıt ve gözlem |
|---|---|
| Ebeveyn denetimi veya yaş doğrulaması? | Hayır. Metin boyutu ve yüksek kontrast erişilebilirlik ayarlarıdır. |
| Web, kullanıcı içeriği, sosyal akış, sohbet, konum paylaşımı veya reklam? | Hayır. Sosyal ağın yaşa göre kısıtlanması sorusu uygulanamaz. |
| Kaba dil ve mizah, korku, alkol, tütün, uyuşturucu, flört? | Yok. Paket maskotu ve çevre çizimleri posta temasını izliyor. |
| Tıbbi bilgi, tedavi, sağlık veya yaşam tarzı önerileri? | Yok. İpuçları yalnızca bir dönüş önerir. |
| Yetişkin temaları, cinsel içerik veya çıplaklık? | Yok. |
| Çizgi film veya gerçekçi şiddet, ağır şiddet ya da silah? | Yok. |
| Kumar, benzetimli kumar, yarışma veya rastgele içerik kutusu? | Yok. Kişisel hamle rekoru cihazda tutuluyor. Başka oyunculara karşı sıralama, bahis veya rastgele satış yok. |

### Çocuklar hedef kitleye dahil edilirse

Oyunda çocuk profili ve çocuklara özgü mod yok. Renkli çizimler ve maskot [hedef kitle seçiminde](https://support.google.com/googleplay/android-developer/answer/9867159?hl=en) yine de dikkate alınmalı. Bu seçim resmî içerik derecelendirmesinden ayrıdır.

- Google Play’de çocukları içeren herhangi bir yaş grubu seçildiğinde [Families koşulları](https://support.google.com/googleplay/android-developer/answer/9893335?hl=en) uygulanır. İçeriğin, görsellerin ve bağlı API/SDK’ların seçilen yaşlara uygunluğu ayrıca incelenmeli. Android kimliğinin yerel okuması, çocukların cihaz verileri ve gizlilik beyanı birlikte değerlendirilmeli.
- Yalnız çocuklara yönelik kullanımda çocuk hizmetlerine uygun olmayan API/SDK’lar kullanılmamalı. Karma kitlede böyle bir SDK için tarafsız yaş ekranı ve çocukların verilerini toplamama koşulları kontrol edilmeli. Mevcut sürümde reklam ve konum izni yok. İleride reklam eklenirse çocuklara ve yaşı bilinmeyen kişilere gösterimler için ailelere uygun onaylı SDK ve içerik kuralları yeniden değerlendirilmeli.
- Apple [Kids Category kurallarını](https://developer.apple.com/app-store/review/guidelines/#kids-category) ayrıca inceleyin. Bu kategori seçilirse dış bağlantıların ebeveyn denetimi, analitik ve reklam koşullarını gözden geçirin. Resmî sonuçtan önce mağaza metnine yaş etiketi eklemeyin.

## Gelir modeli

[Önceki karar](GELIR_MODELI_KARARI.md) korunuyor. 162 bulmaca, ipucu ve geri alma ücretsiz. 162 kazanılabilir pul, altı istasyonun 18 aşamasına 108 ve altı altın plakaya 54 pul olarak yetiyor. Reklam, ödeme SDK’sı, ücretli destekçi paketi ve pul satışı yok. İleride kozmetik bir teklif ancak ayrı onayla ele alınabilir. Böyle bir değişiklikte SDK, veri akışı, ebeveyn denetimi, yaş, ödeme ve mağaza beyanları tekrar incelenmeli.
