# iOS CI doğrulaması · 0.7.0 (7) · RC2

**CI EXECUTION BLOCKED · IOS CI NOT TESTED.** 16 ve 30 Aralık 2026’da `git remote -v` boş döndü. GitHub profilinin okunabilmesi bu proje için yazma veya Actions çalıştırma yetkisini göstermiyor. Yerel Git geçmişi korundu. GitHub deposu oluşturulmadı, kod gönderilmedi ve ücretli olabilecek bir çalıştırma başlatılmadı. [İş akışı](../.github/workflows/ios-ci.yml) çalışma kopyasında hazır. Bu projeye ait doğrulanmış Team ID ve Bundle ID sağlanmadı. iOS sürümü 0.7.0 (7) olarak korundu.

## Yerel sonuçlar

| Windows denetimi | Sonuç |
|---|---|
| Ön ayar, proje sürümü, yön, cihaz aileleri, dışa aktarma filtreleri ve opak simge | PASS |
| Kurulu 4.7.2.stable ios.zip içindeki XCFramework platform bilgileri ve arm64 kitaplık girdileri | PASS · Cihaz ve simülatör, Debug ve Release |
| Ortak Xcode şemasının hedef bağlantıları | PARTIAL · Dört hatalı başvuru bellekte düzeltildi. İkinci taramada sıfır değişiklik. Xcode bekliyor. |
| YAML ayrıştırma, erişim kapsamı, sürüm ve indirme denetimleri | PASS · Yardımcı testler yerelde geçti. |
| Yardımcı Python testleri | PASS · 15/15. Hata senaryolarında kontrollü girdiler kullanıldı. |
| Kimliksiz `--preflight` | PASS · Beklenen çıkış kodu 1, açık BLOCKED raporu ve doğrulanan SHA-256, iki cihaz için NOT TESTED |
| Godot ile yerel senaryo provası | PASS · 30 Aralık’ta RC2 ile iki sentetik yerleşimde 190 kontrol, 0 hata. Önceki sonuç tekrarlandı. |
| GitHub Actions, Xcode, iPhone ve iPad simülatörleri | NOT TESTED |

Windows’taki 720×1564 ve 960×1280 mantıksal yerleşimler ayrı araç provasıdır. Test sahnesi aynı Godot sürecinde yeniden oluşturulur. Yerel prova simülatör görüntüsü üretmez. Bu sayılar ana oyun regresyon toplamından ayrı tutulur.

```powershell
python -B tools/ios_project.py --template "$env:APPDATA\Godot\export_templates\4.7.2.stable\ios.zip"
python -B tools/ios_checks.py -v
Godot_v4.7.2-stable_win64_console.exe --headless --fixed-fps 60 --path . -s res://tools/ios_local_tests.gd
```

[Yardımcı testler](../tools/ios_checks.py) için PyYAML gerekir. CI derleme ve simülatör betikleri Python standart kütüphanesini kullanır. [Yerel sürücü](../tools/ios_local_tests.gd) her denemede ayrı test klasörü açar. Kaydedilen 001, ipucu, geri alma ve 002’ye devam akışı, iki dil, kontrast, metin, ses tetikleme, hareket tercihi ve yedi bölümün yerleşimi sınanır.

## RC2’de denetlenen hata yolları

- Godot sıfır koduyla kapansa bile betik ve dışa aktarma hataları, Xcode’da başarısız derleme bildirimi ve eksik proje dosyaları işlemi durdurur. Yardımcı testler bunları sabit işlem çıktılarıyla sınadı. Derleme komutları çalıştırılmadı.
- [Godot 4.7.2 ortak şemasındaki](https://github.com/godotengine/godot/blob/4.7.2-stable/misc/dist/apple_embedded_xcode/godot_apple_embedded.xcodeproj/xcshareddata/xcschemes/godot_apple_embedded.xcscheme#L16) dört `BlueprintIdentifier` değeri `A340BDFEBCA49239A941883D`. [Proje dosyasındaki](https://github.com/godotengine/godot/blob/4.7.2-stable/misc/dist/apple_embedded_xcode/godot_apple_embedded.xcodeproj/project.pbxproj#L124) tek uygulama hedefi `D0BCFE3318AEBDA2004A7AAE`. Bunlar Xcode proje içi başvurularıdır. Kurulu arşiv de aynı farkı gösterdi. Bu farkın gerçek Xcode çalışmasına etkisi henüz ölçülmedi.
- Düzeltme yalnızca geçici çıktıda yapılır. Hedef, ürün ve kapsayıcı eşleşmeli ve tek uygulama hedefi bulunmalıdır. Başka bir nesneye giden veya birden fazla olası hedefi olan bağlantı için işlem durur. Geçerli şemaya yazılmaz. Yüklü Godot şablonu değiştirilmez.
- Xcode’un çözdüğü hedef, platform, mimari, imza ayarları ve sağlanan kimliklerle eşleşme sınanır. Geçersiz hedef ve yanlış SDK örnekleri yerelde reddedildi. Gerçek Xcode sonucu bekleniyor.
- İlk cihazdaki veri veya temizleme hatasının ikinci denemeyi engellemediği, simülatör komutlarına dışarı çıkmadan sınandı. Geçici simülatör kimliklerinin başka aygıtlarla çakışmaması kontrol edilir. Sonuçlar `evidence/iphone/report.json` ve `evidence/ipad/report.json` altında ayrılır. İki cihaz da başarılı olmadan genel sonuç başarılı olamaz.

Gerçek simülatör uygulaması üretildiğinde araç `PrivacyInfo.xcprivacy` içinde izleme, izleme alan adı ve veri toplama beyanı kontrolü yapar. Godot veri toplamıyorsa ilgili diziyi hiç yazmayabilir. Gerekçeli API adları ve kodları kontrol edilip özet rapora alınır. Bu biçim kontrolü Apple'ın gerekçe uygunluğu incelemesini veya son cihaz arşivindeki SDK denetimini karşılamaz. Şimdilik yalnız örnek manifestler sınandı.

## Çalıştırma koşulları

1. Kullanıcı uzak depo ve kod gönderimine açıkça izin verdikten sonra iş akışı güvenilen varsayılan dala alınabilir. [GitHub manuel çalıştırma](https://docs.github.com/en/actions/how-tos/manage-workflow-runs/manually-run-a-workflow) için dosyanın varsayılan dalda olmasını ve çalıştıran kişinin yazma yetkisini gerektirir.
2. Repo yöneticisi bu oyuna ait doğrulanmış `KK_APPLE_TEAM_ID` ve `KK_IOS_BUNDLE_ID` değerlerini GitHub Actions Secrets olarak tanımlar. Ön kontrol yalnızca varlığı ve biçimi sınar. Apple hesabındaki sahiplik ayrıca doğrulanmalı.
3. Yetki ve dakika kotası kontrol edilince Actions bölümünde **iOS simülatörleri** elle başlatılır. Otomatik push, pull request, zamanlama veya yayın tetikleyicisi yoktur.
4. [GitHub çalıştırıcı listesi](https://docs.github.com/en/actions/reference/runners/github-hosted-runners) `macos-26` etiketini arm64 olarak listeliyor. [macOS 26 görüntü envanteri](https://github.com/actions/runner-images/blob/main/images/macos/macos-26-arm64-Readme.md) Xcode 26 sürümlerini içeriyor. Bu repoya ayrılmış çalışan bir makine veya belirli simülatörün kurulu olduğu doğrulanmadı.
5. İş akışı Xcode, iPhoneOS ve iPhoneSimulator SDK sürümlerinin her birinde en az 26 arar. Gerekli model veya iOS 26+ ortamı yoksa rapor cihaz bazında BLOCKED verir. Bir cihazın sonucu diğerine aktarılmaz. [Test akışı ve doğrulama listesi](IOS_DERLEME_HAZIRLIGI.md) ayrı belgelenmiştir.

## Güvenlik ve çıktılar

- Yetki yalnızca `contents: read`. Checkout erişim bilgisini saklamaz. Kullanılan iki resmî araç [checkout](https://github.com/actions/checkout/commit/d23441a48e516b6c34aea4fa41551a30e30af803) ve [upload-artifact](https://github.com/actions/upload-artifact/commit/cf430e030ddbb5b0abf93d22962f4752f3646cd9) tam commit kimliklerine sabitlendi.
- [Godot 4.7.2 stable](https://github.com/godotengine/godot-builds/releases/tag/4.7.2-stable) macOS universal ZIP ve dışa aktarma TPZ dosyalarının SHA-256 değerleri [yayın metaverisinden](https://api.github.com/repos/godotengine/godot-builds/releases/tags/4.7.2-stable) alındı. İş akışı indirme sonrasında iki özeti de doğrular. Bu makinede macOS paketi çalıştırılmadı.
- Kimlikler yalnızca ön kontrol ve derleme adımlarına verilir. Araç bunları alt süreç ortamından çıkarır. Godot’a yalnızca geçici dışa aktarma ayarında iletir. Komut satırları, ham derleme günlükleri ve sırlar CI çıktısına yazılmaz.
- Manuel çalıştırma, yedi gün saklanacak `ios-0.7.0-rc2-<run_id>-<attempt>` sonuç dosyasını hazırlayabilir. Yalnızca `build/ios/*/evidence/` içindeki durum, ölçümler, ekran görüntüleri ve SHA-256 listeleri alınır. Ana rapor normal oyun ve test uygulaması için son tamamlanan adımları, şemada düzeltilen başvuru sayısını ve araç sürümlerini kaydeder. Ön kontrol raporu ve cihaz raporu ayrı klasörlerde olur. Ön kontrol başarısı tek başına derleme kanıtı değildir.
- Kimlik bilgisi içerebilen üretilmiş Xcode projesi, uygulama, imzalama öğeleri ve test kaydı yüklenmez. Yerel bir Mac'te proje `build/ios/sim-*/game/` altında kalır. Barındırılan çalıştırıcının çalışma alanı geçicidir. Cihaz arşivi ve yayın imzalama bu iş akışına dahil değildir.
