# Android yayın doğrulaması · 0.7.0 RC2

**30 Aralık 2026 · ANDROID RELEASE BLOCKED · RELEASE KEY CREATION BLOCKED.** KIVRIM KARGO için doğrulanmış yükleme anahtarı ve yeni anahtar üretme onayı yok. Kalıcı anahtar üretilmedi. Üretim dosyası `build/android/KivrimKargo-0.7.0-rc2.aab` oluşturulmadı. Hiçbir dosya Play Console’a gönderilmedi.

## Bağımsız kabul kararları

| Alan | Durum | Kanıt veya eksik |
|---|---|---|
| A · Kaynak ve oyun | PASS | [Oyun regresyonu](GELISTIRME_RAPORU.md), 162/162 özgün bölüm ve üç paket arasında aynı 221 oyun girdisi. |
| B · AAB teknik kontrolü | PASS · TEST ONLY | Godot 4.7.2, geçici imzalı release AAB, evrensel APK, paket yapısı, manifest, izinler, SDK, DEX, üç ABI, 16 KB hizalama ve imza denetimleri. |
| C · Yükleme anahtarı | BLOCKED | Doğrulanmış özel anahtar kaydı ve bağımsız sertifika SHA-256 değeri eksik. Araçların 17/17 koruma testi geçti. Gerçek anahtar üretimi ve yedekten dönüş NOT TESTED. |
| D · Üretim imzası | BLOCKED | Yükleme anahtarıyla imzalanmış AAB ve Play’in dağıtım imzasıyla yükseltme testi yok. |
| E · Google Play Console | BLOCKED | Uygulama kimliği sahipliği, kullanılabilecek sürüm kodu, hesap erişimi ve paket kabulü NOT VERIFIED. |
| F · Kapalı test | BLOCKED | Hesap türü, açılış tarihi, yayın erişimi ve hesaba uygulanacak test şartları NOT VERIFIED. [Konsol kontrol listesi](MAGAZA_EKSIKLERI.md). |
| G · Fiziksel Android | NOT TESTED | ADB’de bağlı gerçek cihaz yok. API 36 emülatörlerinde 4 KB ve 16 KB testleri geçti. |

[Engelleri kapatma planı](YAYIN_ENGEL_KAPATMA_PLANI.md) gereken bilgileri, yetkileri ve sonraki testleri açıklar.

## Teslim edilen dosyalar

Dosyalar `build/android/` altında. [RC1 arşivinde](../build/archive/0.7.0-rc1/android/) sürüm kodu 7 idi. RC2 manifestinde `com.kivrimkargo.game`, `versionName=0.7.0`, `versionCode=8` kullanıldı. 8, yerel geçmişten seçildi. Önceki tüm Play sürümlerinden büyük olduğu konsolda doğrulanmalı.

| Dosya | Bayt | SHA-256 |
|---|---:|---|
| [KivrimKargo-debug.apk](../build/android/KivrimKargo-debug.apk) | 87.027.979 | `5fcf76d50ffefa896bee0d66968c0d25c92835eb2de2134519d9c61fc54688e6` |
| [KivrimKargo-0.7.0-rc2-TEST-ONLY.aab](../build/android/KivrimKargo-0.7.0-rc2-TEST-ONLY.aab) | 78.948.972 | `eaaf7a32305aa2fec8a31ceeb2df216fd1aa908c4a8e24f0ca7f30a6242f4b85` |
| [KivrimKargo-0.7.0-rc2-TEST-ONLY-universal.apk](../build/android/KivrimKargo-0.7.0-rc2-TEST-ONLY-universal.apk) | 226.630.003 | `6e6819242c0e94bcd8c6dc48fb09949959618314acc6bcdd070d4326a7e5ee25` |

[Paket denetim dosyası](../build/android/KivrimKargo-0.7.0-rc2-TEST-ONLY-checks.json) AAB ve evrensel APK için sertifika parmak izini, dosya boyutlarını, özetleri, sınıf dağılımını ve hizalama sonuçlarını içerir. Aynı klasördeki 0.6.0 dosyaları ve rc2 eki olmayan 0.7.0 test dosyaları önceki paketlerdir. Evrensel APK üç mimarinin kitaplıklarını birlikte taşır. Bu nedenle tek bir cihazın Play üzerinden indireceği boyutu göstermez.

**TEST ONLY paketlerini Play’e göndermeyin.** Her test derlemesinde yeni bir RSA anahtarı ve rastgele parola üretilir. Test anahtarıyla imzalanan AAB’den [bundletool’un evrensel APK modu](https://developer.android.com/tools/bundletool) ile aynı imzalı APK çıkarılır. Anahtar ve bundletool için geçici parola dosyası, çalışma ağacı dışındaki geçici dizinle birlikte silinir. Bu derlemede temizlik doğrulandı. Her yeni derlemede sertifika ve dosya özetleri değişir.

## İmza kararı

Geçerli süreçte dört imzalama değişkeni sağlanmadı. Yerel Godot ön ayarlarında dolu bir release kimliği görülmedi. `python -B tools/android_aab.py --check-upload-key` bu nedenle beklenen çıkış kodu 1 ile durdu. Herhangi bir derleme veya imza denemesi yapmadan eksik kimliği bildirdi. Başka uygulamadan anahtar alınmadı.

[Play App Signing](https://developer.android.com/studio/publish/app-signing) kullanıldığında yayıncı AAB’yi yükleme anahtarıyla imzalar. Google dağıtılan APK’ları uygulama imzalama anahtarıyla imzalar. Projeye aitliği saptamak için **yükleme sertifikasının** SHA-256 değerini Play Console’daki ilgili uygulama kaydıyla karşılaştırın. İlk yayında henüz kayıt yoksa proje sahibinin onayladığı ve bağımsız sakladığı sertifika kaydını kullanın. Anahtarın adı veya sertifikadaki paket adı tek başına yeterli kanıt sağlamaz.

### Güvenli anahtar hazırlığı

[tools/create_upload_key.ps1](../tools/create_upload_key.ps1) Windows PowerShell 5.1+ ve JDK 17 [keytool](https://docs.oracle.com/en/java/javase/17/docs/specs/man/keytool.html) kullanır. Önce mevcut bir yükleme anahtarı veya Play kaydı olup olmadığını doğrulayın. Mevcut anahtar kaybolduysa [Play App Signing yükleme anahtarı sıfırlama](https://developer.android.com/studio/publish/app-signing#reset_upload_key) süreci gerekebilir.

Aşağıdaki iki komut yazma yapmadan ortamı denetler. Hedef olarak Git depoları dışında, yerel sabit NTFS diskte, yalnızca yetkili kişinin eriştiği ve bulut eşitlemesi olmayan bir dizin seçin.

```powershell
$vault = Read-Host 'Mevcut güvenli dizinin tam yolu'
.\tools\create_upload_key.ps1 -Directory $vault
.\tools\create_upload_key.ps1 -Directory $vault -Create -WhatIf
```

İsteğe bağlı `./tools/create_upload_key.ps1 -Directory $vault -CheckPermissions` boş ve geçici bir dosyayla dizin ve dosya erişim kurallarını doğrular, ardından ikisini de kaldırır. Deneme, yalıtılmış NTFS klasöründe geçti. Gerçek kasada ayrıca tekrarlayın.

1. Yeni kalıcı anahtara yalnızca sahibi açıkça izin verdikten sonra ikinci komuttaki `-WhatIf` kaldırılır. Araç ayrıca onay metninin etkileşimli olarak yazılmasını ister. Bu fazda gerçek üretim modu çalıştırılmadı.
2. Etkileşimli bir Windows konsolu kullanın. Parola yöneticisinde en az 20 karakterlik rastgele bir parola üretin. Boşluksuz yazdırılabilir ASCII, büyük ve küçük harf, sayı ve özel karakter kullanın. İki giriş de gizli yapılır. [Keytool’un `-storepass:env` seçeneği](https://docs.oracle.com/en/java/javase/17/docs/specs/man/keytool.html) ile parola yalnızca ilgili alt sürece aktarılır.
3. Araç dizin bağlantılarını ve önceden var olan hedefi reddeder. Yalnızca geçerli kullanıcıya açık bir ara dizinde PKCS#12, RSA 3072 bit, SHA256withRSA ve 10.000 günlük sertifika kullanır. Dizin, hedef hâlâ boşta ise `com.kivrimkargo.game-upload` adıyla taşınır.
4. `upload.p12` özel anahtar deposudur. `upload.cer` herkese açık DER sertifikasıdır. Araç bunun SHA-256 parmak izini gösterir. Anahtar takma adı `kivrim-upload` olur. Dışa aktarılan sertifikanın özeti, anahtar deposundaki özel kaydın parmak iziyle eşleşmeli. Araç ayrıca konu, anahtar uzunluğu, algoritma ve geçerliliği denetler. İki şifreli yedeği ayrı yerlerde, parolayı ayrı bir parola yöneticisinde saklayın. İlk kullanımdan önce geri yükleme yapıp sertifika özetini doğrulayın. Özel anahtarı, parolayı ve yedekleri Git’e veya destek kayıtlarına koymayın.

### Doğrulanmış anahtar sağlandığında

Kimlikleri yalnızca ilgili işlem için güvenli sır yöneticisi üzerinden sağlayın. Kabuk geçmişine açık değer yazmayın. İlk üç ad [Godot Android değişkenleriyle](https://docs.godotengine.org/en/4.7/classes/class_editorexportplatformandroid.html#class-editorexportplatformandroid-property-keystore-release) aynıdır. Dördüncü değer projeye aitlik doğrulaması içindir.

| İşlem değişkeni | İçerik |
|---|---|
| `GODOT_ANDROID_KEYSTORE_RELEASE_PATH` | Tüm Git çalışma ağaçlarının dışındaki yerel anahtar deposunun mutlak yolu |
| `GODOT_ANDROID_KEYSTORE_RELEASE_USER` | Anahtar takma adı |
| `GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD` | Depo ve özel anahtar için ortak parola |
| `KIVRIM_UPLOAD_CERT_SHA256` | Bağımsız kaynaktan onaylanmış yükleme sertifikasının SHA-256 değeri. 64 onaltılık basamak, isteğe bağlı iki nokta ayraçları |

`python -B tools/android_aab.py --check-upload-key` yalnız ilgili kayıt ve parmak izini denetler. Bu ön denetim başarıyla sonuçlandığında ve yetkili kişi üretim imzasına izin verdiğinde `python -B tools/android_aab.py --release` çalıştırın. Bu işlem önce `PrivateKeyEntry` kaydını ve parmak izini denetler. Beklenen değeri aynı anda incelenen rastgele anahtardan türetmeyin. Eksik veya uyuşmayan kayıtta işlem durur. Godot ve Gradle bu değişkenleri almaz. İmzasız ara çıktı [JDK jarsigner](https://docs.oracle.com/en/java/javase/17/docs/specs/man/jarsigner.html) ile imzalanırken parola yalnızca alt işlem ortamına aktarılır. Son paketin sertifikası da bağımsız özetle karşılaştırılır. Bu araç Play’e gönderim yapmaz.

## Paket denetimleri

- **Kimlik ve izinler.** Üç pakette de `com.kivrimkargo.game`, sürüm 0.7.0, kod 8, min SDK 24, compile ve target SDK 36. Yüklemeden önce [hedef API koşulunu](https://developer.android.com/google/play/requirements/target-sdk) tekrar kontrol edin. Manifestlerde talep edilen izin yok. AndroidX alıcısındaki `DUMP` şartı çağırana uygulanır. Release manifestinde hata ayıklama, kabuk profillemesi, otomatik yedekleme ve eski depolama erişimi kapalı. Oyun dikey çalışır.
- **İmza.** AAB için `bundletool validate` ve `jarsigner -verify`, APK’lar için [apksigner verify](https://developer.android.com/tools/apksigner) geçti. Test AAB’si ve evrensel APK aynı sertifikayı taşır. Geçici sertifika SHA-256 değeri `8dfa22468142f598e3c6abe6ca0421d6c92329a6f6eebdb7754bb82bac970f74`. Her iki APK’da v2 ve v3 imzaları doğrulandı. Debug sertifikasının SHA-256 değeri `28bfe518867a6089ac083f0c72717d867847861ad710cfc0e29ccc10e375e0e9`. JDK’nın kendinden imzalı test sertifikası ve zaman damgası uyarıları beklenir.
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

[Kurulum ve kayıt sonuçlarında](YAYIN_HAZIRLIK_RAPORU.md) aynı debug sertifikasıyla 7 → 8 geçişi, farklı test sertifikasıyla güncelleme reddi ve 16 KB emülatörde temiz kurulum ayrı doğrulandı. 16 KB x86_64 ortamında `pageSizeCompat=0` ile 001’in teslimatı, 002’de geri alma ve ilerleme kaydının yeniden açılması geçti. Test APK’sı kurulu debug uygulamasıyla yer değiştiremez. Veriyi korumak için imza farkında kurulumu kaldırmayın, ayrı bir test ortamı kullanın. **PHYSICAL ANDROID NOT TESTED.**

## Tekrarlama

Godot 4.7.2 ve aynı sürümün Android şablonu, Python 3.10+, JDK 17, Android SDK 36 ve Build Tools 36.1.0 kullanıldı. [Godot Android kurulumunu](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_android.html) tamamlayın. SDK standart konumda değilse `ANDROID_HOME` tanımlayın. İlk çalıştırma Gradle bağımlılıklarını ve [Google bundletool 1.18.3](https://github.com/google/bundletool/releases/tag/1.18.3) aracını indirebilir. RC2 için önceki çalışma dizinindeki JAR’ın SHA-256 değeri sabit değerle eşleşti ve araç ayrıca her çağrıdan önce doğruladı. Son dosyalar ikinci kez doğrulandığında sonuçlar teslim edilen JSON ile birebir eşleşti.

```powershell
python -B tests/android_signing_tests.py
python -B tools/android_verify.py --debug --apk build/android/KivrimKargo-debug.apk
python -B tools/android_verify.py --test-only --bundle build/android/KivrimKargo-0.7.0-rc2-TEST-ONLY.aab --apk build/android/KivrimKargo-0.7.0-rc2-TEST-ONLY-universal.apk
```

`python -B tools/android_aab.py --test-only` yalnızca hedef adlar boşsa yeni derleme yapar. Mevcut aday dosyaları korunur. Doğrulanan dosyalar geçici dizinden aynı diskteki hedefe önceden var olan dosyaları değiştirmeden bağlanır. Doğrudan `Android AAB` ön ayarı imzasız ara çıktı verir. Betik yalnızca AAB dışa aktarımı sırasında [AGP 8.10.1](https://developer.android.com/build/releases/agp-8-10-0-release-notes) ile Gradle 8.11.1 kullanır ve kabuk profillemesini kapatır. İşlem sonrasında `config.gradle`, ana manifest, `settings.gradle`, `build.gradle` ve Gradle wrapper yapılandırması Godot’un özgün Android şablonuyla bayt düzeyinde eşleşti. Aynı klasörde paralel dışa aktarma başlatmayın.

17/17 koruma testi geçti. 12 Python testi kimlik, güvenilen sertifika, Git dışında saklama, alt işlem ortamında sırların dışlanması, mod ayrımı, şablonun hata sonrası geri yüklenmesi ve dosya çakışmalarında eski adayın korunmasını sınadı. Beş Windows PowerShell testi yazmasız ön denetimi, `-WhatIf` kipini, erişim kuralları ve temizliği, Git dizinlerinin ve mevcut hedefin reddini doğruladı. Geçici `kivrim_control` ve `ios_smoke` girdileri ayrıca yalıtılmış denemede hem kaynak ön denetiminde hem paket denetiminde reddedildi. Kalıcı anahtar oluşturulmadı.
