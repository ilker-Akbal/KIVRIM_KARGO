# Android yayın doğrulaması · 0.7.0 RC1

**16 Aralık 2026 · RELEASE SIGNING BLOCKED.** `com.kivrimkargo.game` için doğrulanmış yükleme anahtarı bulunmadı. İmzalama altyapısı hazır. Kalıcı anahtar oluşturulmadı, Play Console’a yükleme yapılmadı. Üretim çıktısı `build/android/KivrimKargo-0.7.0.aab` yok.

| Kontrol | Sonuç |
|---|---|
| Godot 4.7.2 Gradle release derlemesi ve geçici test imzası | PASS |
| AAB yapısı, sertifika, manifest, SDK, DEX, kaynaklar, ABI ve 16 KB hizalama | PASS |
| Aynı AAB’den türetilen evrensel APK ve debug APK kontrolleri | PASS |
| İmzalama araçları için yalıtılmış testler | PASS · 12/12 |
| Gerçek yükleme anahtarıyla imzalama ve mevcut Play sertifikasıyla eşleştirme | BLOCKED |
| Kalıcı anahtar üretimi ve bu anahtarın yedekten kurtarılması | NOT TESTED · Sahip onayı yok |

## Teslim edilen dosyalar

Dosyalar `build/android/` altında. RC1 yalnızca adayın rapor adıdır. Manifestte `versionName=0.7.0` ve `versionCode=7` kullanılır.

| Dosya | Bayt | SHA-256 |
|---|---:|---|
| `KivrimKargo-debug.apk` | 87.027.979 | `fe4471721adcf1f9aee48aad12c1f449aa2ed302a3403d89be048dda3e2c9ed3` |
| `KivrimKargo-0.7.0-TEST-ONLY.aab` | 78.948.965 | `ced9734a09944064143a1d048cb06b462f83da3eff9638666e7374130c5a3182` |
| `KivrimKargo-0.7.0-TEST-ONLY-universal.apk` | 226.630.003 | `84ce0cacc3b2ddb2ef221b970e2270193cd2f3747a0824019e6ae945ec7b1cb2` |

`KivrimKargo-0.7.0-TEST-ONLY-checks.json` AAB ve evrensel APK için sertifika parmak izini, dosya boyutlarını, özetleri, sınıf dağılımını ve hizalama sonuçlarını içerir. Aynı klasörde kalan 0.6.0 dosyaları önceki sürüme aittir. Evrensel APK üç mimarinin kitaplıklarını birlikte taşır. Bu nedenle tek bir cihazın Play üzerinden indireceği boyutu göstermez.

**TEST ONLY paketlerini Play’e göndermeyin.** Her test derlemesinde yeni bir RSA anahtarı ve rastgele parola üretilir. Test anahtarıyla imzalanan AAB’den [bundletool’un evrensel APK modu](https://developer.android.com/tools/bundletool) ile aynı imzalı APK çıkarılır. Anahtar ve bundletool için geçici parola dosyası, çalışma ağacı dışındaki geçici dizinle birlikte silinir. Bu derlemede temizlik doğrulandı. Her yeni derlemede sertifika ve dosya özetleri değişir.

## İmza kararı

Proje çalışma ağacı, Godot ön ayarları, yerel `export_credentials.cfg`, Android kullanıcı dizinindeki keystore dosyaları ve üç Godot release değişkeninin varlığı denetlendi. Debug haricinde kullanılabilir anahtar ve release kimlik bilgileri bulunamadı. Godot editöründe JDK ve Android SDK yolları yapılandırılmıştı. Kimlik bilgileri eksikken `--release` dışa aktarımdan önce durdu. Başka bir projeden anahtar alınmadı.

[Play App Signing](https://developer.android.com/studio/publish/app-signing) kullanıldığında yayıncı AAB’yi yükleme anahtarıyla imzalar. Google dağıtılan APK’ları uygulama imzalama anahtarıyla imzalar. Projeye aitliği saptamak için **yükleme sertifikasının** SHA-256 değerini Play Console’daki ilgili uygulama kaydıyla karşılaştırın. İlk yayında henüz kayıt yoksa proje sahibinin onayladığı ve bağımsız sakladığı sertifika kaydını kullanın. Anahtarın adı veya sertifikadaki paket adı tek başına yeterli kanıt sağlamaz.

### Güvenli anahtar hazırlığı

[tools/create_upload_key.ps1](../tools/create_upload_key.ps1) Windows PowerShell 5.1+ ve JDK 17 [keytool](https://docs.oracle.com/en/java/javase/17/docs/specs/man/keytool.html) kullanır. Önce mevcut bir yükleme anahtarı veya Play kaydı olup olmadığını doğrulayın. Mevcut anahtar kaybolduysa [Play App Signing yükleme anahtarı sıfırlama](https://developer.android.com/studio/publish/app-signing#reset_upload_key) süreci gerekebilir.

Aşağıdaki iki komut yazma yapmadan ortamı denetler. Hedef olarak Git depoları dışında, yerel sabit NTFS diskte, yalnızca yetkili kişinin eriştiği ve bulut eşitlemesi olmayan bir dizin seçin.

```powershell
$vault = Read-Host 'Mevcut güvenli dizinin tam yolu'
.\tools\create_upload_key.ps1 -Directory $vault
.\tools\create_upload_key.ps1 -Directory $vault -Create -WhatIf
```

1. Yeni kalıcı anahtara yalnızca sahibi açıkça izin verdikten sonra ikinci komuttaki `-WhatIf` kaldırılır. Araç ayrıca onay metninin etkileşimli olarak yazılmasını ister. Bu fazda gerçek üretim modu çalıştırılmadı.
2. Parola yöneticisinde en az 20 karakterlik rastgele bir parola üretin. Boşluksuz yazdırılabilir ASCII, büyük ve küçük harf, sayı ve özel karakter kullanın. İki giriş de gizli yapılır. [Keytool’un `-storepass:env` seçeneği](https://docs.oracle.com/en/java/javase/17/docs/specs/man/keytool.html) ile parola yalnızca ilgili alt sürece aktarılır.
3. Araç dizin bağlantılarını ve önceden var olan hedefi reddeder. Yalnızca geçerli kullanıcıya açık bir ara dizinde PKCS#12, RSA 3072 bit, SHA256withRSA ve 10.000 günlük sertifika kullanır. Dizin, hedef hâlâ boşta ise `com.kivrimkargo.game-upload` adıyla taşınır.
4. `upload.p12` özel anahtar deposudur. `upload.cer` herkese açık DER sertifikasıdır. Araç bunun SHA-256 parmak izini gösterir. Anahtar takma adı `kivrim-upload` olur. İki şifreli yedeği ayrı yerlerde, parolayı ayrı bir parola yöneticisinde saklayın. İlk kullanımdan önce geri yükleme yapıp sertifika özetini doğrulayın. Özel anahtarı, parolayı ve yedekleri Git’e veya destek kayıtlarına koymayın.

### Doğrulanmış anahtar sağlandığında

Kimlikleri yalnızca ilgili işlem için güvenli sır yöneticisi üzerinden sağlayın. Kabuk geçmişine açık değer yazmayın. İlk üç ad [Godot Android değişkenleriyle](https://docs.godotengine.org/en/4.7/classes/class_editorexportplatformandroid.html#class-editorexportplatformandroid-property-keystore-release) aynıdır. Dördüncü değer projeye aitlik doğrulaması içindir.

| İşlem değişkeni | İçerik |
|---|---|
| `GODOT_ANDROID_KEYSTORE_RELEASE_PATH` | Çalışma ağacı dışındaki anahtar deposunun mutlak yolu |
| `GODOT_ANDROID_KEYSTORE_RELEASE_USER` | Anahtar takma adı |
| `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD` | Depo ve özel anahtar için ortak parola |
| `KIVRIM_UPLOAD_CERT_SHA256` | Bağımsız kaynaktan onaylanmış yükleme sertifikasının SHA-256 değeri. 64 onaltılık basamak, isteğe bağlı iki nokta ayraçları |

`python -B tools/android_aab.py --release` önce `PrivateKeyEntry` kaydını ve parmak izini denetler. Beklenen değeri aynı anda incelenen rastgele anahtardan türetmeyin. Eksik veya uyuşmayan kayıtta işlem durur. Godot ve Gradle bu değişkenleri almaz. İmzasız ara çıktı [JDK jarsigner](https://docs.oracle.com/en/java/javase/17/docs/specs/man/jarsigner.html) ile imzalanırken parola yalnızca alt işlem ortamına aktarılır. Son paketin sertifikası da bağımsız özetle karşılaştırılır. Bu araç Play’e gönderim yapmaz.

## Paket denetimleri

- **Kimlik ve izinler.** Üç pakette de `com.kivrimkargo.game`, sürüm 0.7.0, kod 7, min SDK 24, compile ve target SDK 36. [Google Play hedef API koşulu](https://developer.android.com/google/play/requirements/target-sdk) telefon uygulamaları ve güncellemelerinde 31 Ağustos 2026’dan itibaren API 36’yı gerektiriyor. Manifestlerde talep edilen izin yok. AndroidX alıcısındaki `DUMP` şartı çağırana uygulanır. Release manifestinde hata ayıklama, kabuk profillemesi, otomatik yedekleme ve eski depolama erişimi kapalı. Oyun dikey çalışır.
- **İmza.** AAB için `bundletool validate` ve `jarsigner -verify`, APK’lar için [apksigner verify](https://developer.android.com/tools/apksigner) geçti. Test AAB’si ve evrensel APK aynı sertifikayı taşır. Debug sertifikası farklıdır. JDK’nın kendinden imzalı test sertifikası ve zaman damgası uyarıları beklenir.
- **Oyun kaynakları.** Üç paketin 221 oyun girdisi ad ve içerik bazında eşleşti. 162/162 JSON dosyası, ses bankası, simge ve lisanslar kaynakla birebir aynı. 20 derlenmiş betik ve iki sahne için yönlendirmeler, ayrıca üç içe aktarımın hedefleri bulundu. ZIP bütünlüğü doğrulandı. Test sahnesi, kullanıcı profili veya anahtar dosyası bulunmadı.
- **DEX ve SDK.** AAB ve evrensel APK birer DEX dosyasında aynı 3.882 sınıfı içerir. Debug APK’da 13 DEX ve 3.887 sınıf bulunur. [DEX 037 biçimine](https://source.android.com/docs/core/runtime/dex-format) göre başlık, Adler-32, SHA-1, tablo sınırları, sınıf tanımları, yinelenen adlar ve Godot giriş sınıfları denetlendi. Android, AndroidX, Godot, Kotlin, ek açıklama kitaplıkları ve tek `com.google.common.util.concurrent.ListenableFuture` sınıfı görüldü. Bilinen reklam veya analitik SDK’sı saptanmadı. Statik sınıf incelemesi cihaz üzerindeki bütün ağ davranışlarını kanıtlamaz.
- **AAB ve APK karşılaştırması.** DEX, altı yerel kitaplık ve Android başlangıç profillerinin SHA-256 değerleri eşleşti. `baseline.prof` ve `baseline.profm`, bundletool tarafından paket üst verisinden APK’nın `assets/dexopt/` dizinine taşınır. Bunlar oyun girdilerinden ayrı denetlenir.

### 16 KB ve mimariler

[Android sayfa boyutu kılavuzuna](https://developer.android.com/guide/practices/page-sizes) göre AAB’de `PAGE_ALIGNMENT_16K` isteği ve sıkıştırmasız yerel APK kitaplığı ayarı denetlendi. Her mimaride `libgodot_android.so` ve `libc++_shared.so` var. Her kitaplığın üç ELF PT_LOAD segmenti için boyut, makine türü, dosya konumu ve sanal adres uyumu geçti.

| Mimari | ELF segment hizası | Evrensel APK |
|---|---:|---|
| arm64-v8a | 16.384 bayt | İki kitaplık 16 KB sınırında |
| x86_64 | 16.384 bayt | İki kitaplık 16 KB sınırında |
| armeabi-v7a | 4.096 bayt, 32 bit | İki kitaplık 16 KB sınırında |

İki APK da [zipalign](https://developer.android.com/tools/zipalign) ile `-c -P 16 4` denetimini geçti. Evrensel APK’daki altı sıkıştırmasız kitaplığın veri başlangıçları ayrıca ölçüldü. Debug APK’daki altı kitaplık sıkıştırılmış olduğundan ZIP başlangıç hizası koşulu bunlara uygulanmaz.

### Kurulum ve kayıt sınırı

API 34 emülatöründe aynı debug imzasıyla kod 6’dan 7’ye güncelleme geçti. Farklı imzalı evrensel APK ile güncelleme reddedildi ve kayıt ile yedek değişmedi. Ayrı bir API 36 x86_64 emülatöründe 16 KB sayfa boyutu ve `pageSizeCompat=0` ile evrensel APK kuruldu. 001 ipucu ve çözüm, 002 geri alma, kapatıp yeniden açma doğrulandı. [Aday raporunda](RELEASE_CANDIDATE_RAPORU.md) test kapsamı ve kalan kısıtlar yer alır. Gerçek kullanıcı kayıtları üzerinde deneme yapılmadı. **PHYSICAL ANDROID NOT TESTED.**

## Tekrarlama

Godot 4.7.2 ve aynı sürümün Android şablonu, Python 3.10+, JDK 17, Android SDK 36 ve Build Tools 36.1.0 kullanıldı. [Godot Android kurulumunu](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html) tamamlayın. SDK standart konumda değilse `ANDROID_HOME` tanımlayın. İlk çalıştırma Gradle bağımlılıklarını ve [Google bundletool 1.18.3](https://github.com/google/bundletool/releases/tag/1.18.3) aracını indirebilir. JAR özeti çalıştırılmadan önce sabit SHA-256 değeriyle karşılaştırılır.

```powershell
python -B tests/android_signing_tests.py
python -B tools/android_verify.py --debug --apk build/android/KivrimKargo-debug.apk
python -B tools/android_verify.py --test-only --bundle build/android/KivrimKargo-0.7.0-TEST-ONLY.aab --apk build/android/KivrimKargo-0.7.0-TEST-ONLY-universal.apk
```

`python -B tools/android_aab.py --test-only` yeniden derler ve başarılı denetimden sonra aynı sürümün TEST ONLY dosyalarını değiştirir. Önce doğrulanmış kopyaları ayırın. Doğrudan `Android AAB` ön ayarı imzasız ara çıktı verir. Betik yalnızca AAB dışa aktarımı sırasında [AGP 8.10.1](https://developer.android.com/build/releases/agp-8-10-0-release-notes) ile Gradle 8.11.1 kullanır ve kabuk profillemesini kapatır. İşlem sonrasında `config.gradle`, ana manifest, `settings.gradle`, `build.gradle` ve Gradle wrapper yapılandırması Godot’un özgün Android şablonuyla bayt düzeyinde eşleşti. Aynı klasörde paralel dışa aktarma başlatmayın.

12/12 güvenlik testi geçti. Sekiz Python testi kimlik eksikliği, sertifika eşleştirme, çocuk işlem ortamı, dosya adlandırma, mod ayrımı ve hatada şablon kurtarmayı kapsar. Dört Windows PowerShell testi yazmasız ön denetimi, `-WhatIf` kipini, Git çalışma ağacının ve mevcut hedefin reddedilmesini kontrol eder. Testler üretim anahtarı oluşturmaz.
