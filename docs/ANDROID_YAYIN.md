# Android yayın doğrulaması · 0.6.0

## İmza ve dağıtım

**RELEASE SIGNING BLOCKED.** Projeye ait bir yükleme anahtarı bulunamadı. Godot'un yerel dışa aktarma kimlik bilgileri ve ortamı üretim için yapılandırılmamıştı. Kalıcı anahtar oluşturulmadı, Play Console'a hiçbir dosya gönderilmedi. Üretim adayı `build/android/KivrimKargo-0.6.0.aab` bu nedenle teslim edilmedi.

| Yerel dosya (`build/android/`) | Kullanım |
|---|---|
| `KivrimKargo-debug.apk` | Hata ayıklama. Önceki debug kurulumu ile güncelleme testi için aynı debug imzası gerekir. |
| `KivrimKargo-0.6.0-TEST-ONLY.aab` | Gradle release derlemesi. Geçici test imzasıyla paket doğrulama. |
| `KivrimKargo-0.6.0-TEST-ONLY-universal.apk` | Aynı AAB'den bundletool ile üretilen kurulum testi. |
| `KivrimKargo-0.6.0-TEST-ONLY-checks.json` | AAB ve evrensel APK için bayt boyutu, SHA-256, sertifika özeti, ZIP ve ELF sonuçları. |

Test anahtarı ve parolası her derlemede yeniden üretilir. Özel malzeme paket doğrulamasından önce silinir. Sonraki test paketi farklı sertifika taşır. Aynı paket kimliğine sahip bir kurulumun verilerini korumak için yeni testleri ayrı bir emülatörde yapın.

## Doğrulanan çıktılar

Üç dosyada da ZIP bütünlüğü, 162 bölümün kaynakla birebir eşleşmesi, oyun sahneleri, lisanslar, ABI kümesi ve beklenmeyen test dosyaları denetlendi. AAB için `jarsigner -verify` ve `bundletool validate`, APK'lar için `apksigner verify` ve `zipalign` geçti. AAB ve evrensel APK aynı geçici sertifikayı taşıyor. Kendi kendine imzalanmış test sertifikasının güven zinciri ve zaman damgası bulunmadığına dair JDK uyarısı beklenir. Bunlar mağaza imzası veya mağaza kabulü sağlamaz.

| Dosya | Bayt | SHA-256 |
|---|---:|---|
| Debug APK | 87.027.979 | `39cf05665f58b85b57d7459097b4412ae4c33158cdd999dcf35fbf8d0aa68a0e` |
| TEST ONLY AAB | 78.948.975 | `ba8a50dc6fb22d44755683c22e6b6f11abbfbd1c8a26557cae572da3fc5a3185` |
| TEST ONLY evrensel APK | 226.630.003 | `42205fc95abce00542faff75f25d0b235c15a6d1ed4b9082b743ba73b36a9c96` |

Bu özetler teslim edilen dosyalara aittir. Yeni test anahtarıyla tekrar derleme dosya özetlerini değiştirir. Evrensel APK üç mimarinin kitaplıklarını birlikte taşır. Boyutu Play'de tek bir cihazın indireceği boyutu göstermez.

## Manifest ve sayfa boyutu

[Google Play hedef API kuralı](https://developer.android.com/google/play/requirements/target-sdk) telefon uygulamaları ve güncellemeleri için 31 Ağustos 2026'dan itibaren en az API 36 istiyor. Üretilen manifestlerde `com.kivrimkargo.game` kimliği, `0.6.0` sürümü, `6` sürüm kodu, min SDK 24, compile ve target SDK 36 doğrulandı. İstenen Android izni yok. AndroidX ProfileInstallReceiver üzerindeki DUMP şartı alıcıyı çağıranın iznini sınırlar, uygulamaya bu izni vermez. Release manifestinde debug, kabuk profillemesi, eski depolama erişimi ve yedekleme kapalı. Oyun dikey çalışır.

[Resmî 16 KB kılavuzu](https://developer.android.com/guide/practices/page-sizes) hedef API 35 ve üstü için 64 bit cihazlarda 16 KB desteğini koşul olarak tanımlar. Aşağıdaki statik kontroller geçti.

1. [bundletool](https://developer.android.com/tools/bundletool) ile AAB yapısı, manifesti ve `PAGE_ALIGNMENT_16K` isteği incelenir.
2. Üç pakette de `libgodot_android.so` ve `libc++_shared.so` dosyalarının tüm ELF PT_LOAD segmentlerinin hizalaması ve dosya/sanal adres uyumu denetlenir. arm64-v8a ve x86_64 için alt sınır 16384, 32 bit armeabi-v7a için 4096 bayttır.
3. APK üzerinde `zipalign -c -P 16 4` çalıştırılır. Sıkıştırılmamış .so dosyalarının ZIP içindeki veri başlangıçları ayrıca ölçülür. Evrensel APK'daki altı kütüphane de 16 KB sınırında başlıyor. Debug APK'da altı kütüphane de sıkıştırılmış. Bu yüzden debug APK için ZIP başlangıç hizası uygulanmaz.

Fiziksel telefon testi bu statik incelemenin dışındadır. Emülatör ve cihaz çalışmaları [yayın hazırlık raporunda](YAYIN_HAZIRLIK_RAPORU.md) ayrıca değerlendirilir.

**Araç zinciri.** İlk denemede Godot 4.7.2'nin Android Gradle Plugin (AGP) 8.6.1 şablonu API 36 için uyarı verdi. [Android Studio uyumluluk tablosu](https://developer.android.com/studio/releases#api-level-support) API 36 için en az AGP 8.9.1 gösteriyor. Son AAB'nin derlemesinde [AGP 8.10.1](https://developer.android.com/build/releases/past-releases/agp-8-10-0-release-notes) seçildi. Bu sürüm API 36'yı, şablonun Gradle 8.11.1 sürümünü ve JDK 17'yi destekliyor. Paketlere gömülü `app-metadata.properties` kayıtlarında AAB ve evrensel APK için 8.10.1 doğrulandı. Bu değişiklik, önceki derlemeye göre araç zinciri uyarısını giderdi. Debug APK'nın SHA-256 özeti değişmedi.

İlk AAB 78.951.421 bayttı. Son AAB 2.446 bayt küçüldü. Evrensel APK boyutu aynı kaldı. ZIP girdilerinin CRC karşılaştırmasında her iki derlemede de altı yerel kitaplık aynıydı. Android derleme kayıtları, DEX ve başlangıç profilleri değişti. Godot şablonunun beş dosyasının SHA-256 özetleri işlem öncesi ve sonrasında resmî `android_source.zip` ile karşılaştırıldı. `config.gradle`, ana manifest, `settings.gradle`, `build.gradle` ve Gradle wrapper yapılandırması birebir eşleşti. Ayrı bir hata denemesinde de geçici değişiklikler geri alındı.

## Tekrarlama

Godot 4.7.2, aynı sürümün Android şablonları, Python 3.10+, JDK 17 araçları, Android SDK 36 ve Build Tools 36.1.0 kullanıldı. Godot'ta JDK ve SDK konumları ayarlı olmalıdır. SDK farklı bir konumdaysa `ANDROID_HOME` kullanın. [Godot Android kurulum yönergesi](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html) ve [Gradle şablonu](https://docs.godotengine.org/en/4.7/tutorials/export/android_gradle_build.html) önkoşulları açıklar.

```powershell
python -B tools/android_aab.py --test-only
python -B tools/android_verify.py --test-only --bundle build/android/KivrimKargo-0.6.0-TEST-ONLY.aab --apk build/android/KivrimKargo-0.6.0-TEST-ONLY-universal.apk
python -B tools/android_verify.py --debug --apk build/android/KivrimKargo-debug.apk
```

İlk derleme Gradle bağımlılıklarına ve [Google bundletool 1.18.3](https://github.com/google/bundletool/releases/tag/1.18.3) indirmesine ihtiyaç duyabilir. Betik JAR dosyasının SHA-256 değerini çalıştırmadan önce denetler. Oyunun çalışma anında bu araçlara veya ağa ihtiyacı yoktur.

`Android AAB` ön ayarı imzasız bir ara çıktı üretir. Betik yalnızca AAB derlemesi süresince `android/build/config.gradle` içinde AGP 8.10.1'i seçer ve `src/main/AndroidManifest.xml` içinden kabuk profillemesini etkinleştiren `<profileable>` öğesini çıkarır. İki dosyayı işlem bitiminde bayt düzeyinde geri yükler. İlk kurulumda Godot'un şablonu kurmak için istediği ek derleme geçici bir dizinde yapılır. Doğrudan ön ayar üzerinden çalıştırılan Godot dışa aktarımı bu değişiklikleri ve imzalama adımlarını içermez. Betik çalışırken aynı klasörde ikinci bir dışa aktarma veya performans ölçümü başlatmayın.

İleride proje sahibi [Play App Signing](https://developer.android.com/studio/publish/app-signing) için doğru yükleme anahtarını sağladığında güvenli işlem ortamına [Godot'un üç değişkenini](https://docs.godotengine.org/en/4.7/classes/class_editorexportplatformandroid.html#class-editorexportplatformandroid-property-keystore-release) tanımlayın. Adları `GODOT_ANDROID_KEYSTORE_RELEASE_PATH`, `GODOT_ANDROID_KEYSTORE_RELEASE_USER` ve `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD`. Anahtar dosyasını çalışma ağacının dışında tutun. Tek parola hem anahtar hem depo için geçerlidir. `python -B tools/android_aab.py --release` imzasız ara çıktıyı JDK jarsigner ile imzalar. Parola komut satırında görünmez. Godot ve Gradle alt süreçlerine bu kimlik bilgileri aktarılmaz. Üretim modu Play'e yükleme yapmaz.
