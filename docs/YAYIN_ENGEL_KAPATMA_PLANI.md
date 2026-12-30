# KIVRIM KARGO · RC2 yayın engelleri

**30 Aralık 2026 · Yerel aday.** [Doğrulanan adımlar ve paketler](RELEASE_CANDIDATE_RAPORU.md) ayrı rapordadır. Bu liste yükleme, yayın, hesap açma, CI başlatma veya anahtar oluşturma izni vermez. Kimlikleri doğru projenin sahibi doğrulamalı. Parolalar, anahtar dosyaları ve sertifika özel anahtarları rapora veya sohbete yazılmamalı.

## Android

| Durum | Eksik | Kullanıcı bilgisi ve onay | Yapılacak işlem | Kapatma testi |
|---|---|---|---|---|
| BLOCKED | Projeye ait Android yükleme anahtarı | Varsa mevcut anahtarın güvenli yolu, takma adı, sır yöneticisi kaydı ve bağımsız kaynaktan doğrulanmış sertifika SHA-256 değeri. Yeni anahtar için açık onay gerekir. | Önce Play Console’daki **yükleme** sertifikasını kontrol edin. Mevcut anahtar kayıpsa uygun sıfırlama sürecini izleyin. Konsolda bir yükleme sertifikası kayıtlı değilse ve yeni anahtar kararı verildiyse [anahtar aracının](ANDROID_YAYIN.md) yazmasız izin denetimini çalıştırın. Onaydan sonra iki şifreli yedek hazırlayın. | Yedekten okunabilen özel kayıt ve sabitlenmiş sertifika ile `python -B tools/android_aab.py --check-upload-key`. Uyuşmayan sertifikada işlem durmalı. |
| BLOCKED | Üretim imzalı AAB | Proje sahibinin üretim anahtarını kullanma yetkisi gerekiyor. | [Dört işlem değişkenini](ANDROID_YAYIN.md) ayarlayıp `python -B tools/android_aab.py --release` çalıştırın. Geçici anahtarı veya TEST ONLY paketini kullanmayın. | Gerçek `KivrimKargo-0.7.0-rc2.aab` üzerinde bundletool, jarsigner, dış sertifika özeti, paket kimliği, sürüm 0.7.0 (8), SDK, DEX, üç ABI, 16 KB ve izinler. Yeni paketin SHA-256 değerini ayrıca kaydedin. |
| BLOCKED | Play Console kabulü ve dağıtım imzası | Uygulama kaydı, paket adı sahipliği, kullanılmış en yüksek kod ve yetkili rol. Kayıt oluşturma ve yükleme için ayrı açık izin gerekir. | `com.kivrimkargo.game` ve 8’in uygunluğunu konsolda doğrulayın. Gerekirse daha yüksek kodla yeniden derleyin. Play App Signing yapılandırmasını doğrulayın. | İzinli test kanalında paket işleme sonucu, Play tarafından imzalanmış APK ile temiz kurulum ve aynı dağıtım imzasıyla kayıtlı sürümden güncelleme. |
| BLOCKED | Hesaba özel kapalı test şartı | Hesap türü, açılış tarihi, üretim erişimi ve test kanalı onayı. | [Hesap koşullarını](https://support.google.com/googleplay/android-developer/answer/14151465?hl=en) kontrol edin. 13 Kasım 2023’ten sonra açılmış kişisel hesaplarda ilgili şart uygulanıyorsa 12 veya daha fazla kişinin kesintisiz 14 günlük katılımını ve geri bildirimlerini izleyin. | Dashboard’da erişim ve katılım koşullarını, gerekiyorsa üretim erişimi başvurusunun sonucunu doğrulayın. Yerel testler bu adımı tamamlamaz. |

## Performans ve gerçek kullanım

| Durum | Eksik | Kullanıcı bilgisi ve onay | Yapılacak işlem | Kapatma testi |
|---|---|---|---|---|
| PARTIAL | Kararlı kare süreleri | Yerel A/B tekrarına ek izin gerekmiyor. Yalıtılmış test makinesi ve hedef telefon modelleri yararlı. | [A/B yöntemini](FAZ8_PERFORMANS_KOK_NEDEN.md) aynı ekran, güç ve sürücü ayarlarında tekrarlayın. Menü süresini, grafik iş parçacığını, K/Q kontrollerini ve boş sahneyi ayrı izleyin. | Her çözünürlükte üç soğuk ve üç sıcak normal turda ≥58 FPS ve p95 ≤20 ms. Her menü ve stres sonucunu ayrıca değerlendirin. Kontrol süresini oyun süresinden çıkarmayın. |
| NOT TESTED | Fiziksel Android ve ARM64 | İzinli, test için ayrılmış Android telefonu, tercihen bir 16 KB cihaz. Başkasına ait veriyi değiştirme yetkisi yok. | Model, Android sürümü, RAM, ekran, GPU ve sayfa boyutunu kaydedin. 001, 054, 153’te giriş, ok, zincir, önizleme, kıvrım, ipucu, geri alma, rota, albüm ve sesi deneyin. | İmzayı, açılışı, kayıt ve yeniden açmayı, yön değişimini ve ısınma sonrası kare sürelerini ölçün. İmza uyuşmazlığında durun. Veriyi temizlemeyin. |
| NOT TESTED | Gönüllü gözlemleri | Gönüllü rızası ve test cihazı gerekiyor. Katılımcıyla iletişim için ayrıca yetki alın. | [Gözlem fişini](OYUNCU_TEST_FORMU.md) ayrı kayıtlarla uygulayın. 006, 014, 037, 054, 090, 108, 153, 162 öncelikli. | Dokunma hatası, ipucu anlaşılırlığı, bırakılan adımlar, animasyon ve gezinme gözlemleri. Yalnız gerçekleşen oturumları kaydedin. |

## Apple

| Durum | Eksik | Kullanıcı bilgisi ve onay | Yapılacak işlem | Kapatma testi |
|---|---|---|---|---|
| BLOCKED | Apple uygulama kimliği | Bu oyuna ait Team ID, benzersiz Bundle ID ve App ID kayıt yetkisi. Yeni App ID için açık onay gerekir. | Apple Developer hesabındaki App ID kaydını ve takım üyeliğini karşılaştırın. Doğrulanmış değerleri güvenli ortamda `KK_APPLE_TEAM_ID` ve `KK_IOS_BUNDLE_ID` olarak sağlayın. | Mac’te `python3 -B tools/ios_project.py --preflight`, Xcode ve iki SDK 26+. Biçim kontrolü Apple kaydının sahipliğini ispatlamaz. |
| BLOCKED | macOS derleme ortamı | Yerel Mac erişimi veya yetkili GitHub deposu, gönderim, Secrets değişikliği ve manuel CI başlatma onayı. | [CI yönergesini](CI_DOGRULAMA.md) izleyin. Yerel Mac seçeneğinde GitHub gerekmez. Uzak akış için güvenilen dal ve Actions yetkisi gerekir. | Godot ve şablon 4.7.2, dışa aktarım, doğru Xcode hedefi, şema, imzasız simülatör uygulaması ve gizlilik manifesti doğrulanmalı. |
| NOT TESTED | iPhone ve iPad simülatörleri, gerçek mağaza görselleri | Yetkili Mac üzerinde iki uyumlu simülatör ve iOS çalışma ortamı gerekiyor. | `python3 -B tools/ios_project.py --build --simulate`. [iOS çekim planıyla](IOS_DERLEME_HAZIRLIGI.md) iPhone ve 13 inç iPad sonuçlarını ayrı inceleyin. | 001 ve 054 dahil yedi bölüm, TR/EN, ipucu, geri alma, kayıt ve açılış, güvenli alan, metin, iPad boyutlandırma. Her PNG’nin kaynağı, rengi, çözünürlüğü ve taşmaları kontrol edilmeli. |
| BLOCKED | Gerçek iOS imzası ve arşivi | Dağıtım sertifikası, özel anahtara güvenli erişim, eşleşen provisioning profile, App Store Connect rolü ve imzalama yetkisi. | Xcode’da yalnız normal uygulamanın arm64 Release arşivini oluşturun. App Privacy ve SDK beyanlarını arşiv üzerinden inceleyin. | Organizer doğrulaması ve imza, yetki, gömülü profil ve sürüm eşleşmesi. TestFlight ve App Store gönderimi ayrıca onay gerektirir. |
| NOT TESTED | Fiziksel iPhone ve iPad | Test cihazları ve izinli cihaz dağıtımı gerekiyor. | Kayıt dönüşü, hoparlör, dokunma, güvenli alan, ısınma ve çoklu pencere testlerini cihaz bazında yürütün. | Her model için donanım, sürüm, test adımları ve bulguları ayrı kaydedin. |

## Kamuya açık bilgiler

| Durum | Eksik | Kullanıcı bilgisi ve onay | Yapılacak işlem | Kapatma testi |
|---|---|---|---|---|
| BLOCKED | Yayıncı kimliği ve iletişim | Mağazada gösterilecek ad, destek e-postası, gizlilik iletişim kanalı ve yayımlama izni. | [Dört sayfayı](MAGAZA_EKSIKLERI.md) doğrulanmış bilgilerle doldurun. Destek ve barındırma hizmetlerinin gerçek veri davranışını ekleyin. | `python -B tools/check_public.py --require-metadata` ve `--all`. İzinli destek kanalı üzerinden fiilî erişim doğrulanmalı. |
| BLOCKED | Dört HTTPS adresi ve oyun içi isteğe bağlı bağlantı | Alan adı, sağlayıcı, TR/EN yolları ve dağıtım onayı. | Taslak ibarelerini tamamlanınca kaldırın. Yalnız kamuya açık statik dosyaları yayınlayın. Doğrulama sonrası mağaza alanlarını ve oyun içi bağlantıyı ekleyin. | Dış ağdan oturumsuz HTTPS, doğru MIME, dil geçişleri, mobil görünüm ve çevrim dışı geri dönüş. Oyun internet olmadan açılmalı. |
| BLOCKED | Yaş, Veri güvenliği ve App Privacy beyanları | Yayıncının hedef yaş kararı, dağıtım bölgeleri, yetkili hesap ve beyan onayı. | [IARC ve Apple taslaklarını](GIZLILIK_VE_IZINLER.md) gerçek imzalı paketlerle karşılaştırın. Çocuklar hedeflenirse Families ve varsa Kids Category şartlarını ayrıca doğrulayın. | Mağaza anket sonuçları, destek ve politika alanları, reklam ve ödeme beyanları, son mağaza önizlemeleri kayıt altına alınmalı. |

Son yayın kararı için kalan bulguları aynı adayın [test sonuçları](RELEASE_CANDIDATE_RAPORU.md) ile birlikte inceleyin. Her mağazaya gönderim ayrı bir kullanıcı kararıdır.
