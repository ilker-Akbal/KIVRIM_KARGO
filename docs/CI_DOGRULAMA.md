# iOS CI doğrulaması · 0.7.0 (7) · RC1

**CI EXECUTION BLOCKED · IOS CI NOT TESTED.** 16 Aralık 2026’da `git remote -v` boş döndü. GitHub deposu oluşturulmadı, kod gönderilmedi ve ücretli olabilecek bir çalıştırma başlatılmadı. [İş akışı](../.github/workflows/ios-ci.yml) çalışma kopyasında hazır.

## Yerel sonuçlar

| Windows denetimi | Sonuç |
|---|---|
| Ön ayar, proje sürümü, yön, cihaz aileleri, dışa aktarma filtreleri ve opak simge | PASS |
| Godot 4.7.2.stable kurulu ios.zip içindeki Xcode şablonu ve XCFramework platform kayıtları | PASS |
| YAML ayrıştırma ve [GitHub Workflow şeması](https://json.schemastore.org/github-workflow.json) | PASS |
| Yedi yardımcı test · izinler, kimlik kapısı, simülatör seçimi, PNG, ön ayar ve sentetik gizlilik manifesti | PASS |
| Kimliksiz `--preflight` | PASS · Beklenen çıkış kodu 1, açık BLOCKED raporu ve SHA256SUMS, derleme yok |
| Godot ile yerel senaryo provası | PASS · İki sentetik yerleşimde toplam 190 kontrol, 0 hata |
| GitHub Actions, Xcode, iPhone ve iPad simülatörleri | NOT TESTED |

190 kontrol, Windows’ta 720×1564 ve 960×1280 mantıksal yerleşimlerle yapılan ayrı araç provasıdır. Ana oyun regresyon toplamına dahil edilmemelidir. Aynı Godot sürecinde test sahnesi yeniden oluşturuldu. macOS akışı gerçek simülatör sürecini sonlandırıp yeniden açar. Yerel prova simülatör görüntüsü üretmez.

```powershell
python -B tools/ios_project.py --template "$env:APPDATA\Godot\export_templates\4.7.2.stable\ios.zip"
python -B tools/ios_checks.py -v
Godot_v4.7.2-stable_win64_console.exe --headless --fixed-fps 60 --path . -s res://tools/ios_local_tests.gd
```

[Yardımcı testler](../tools/ios_checks.py) için PyYAML gerekir. CI derleme ve simülatör betikleri Python standart kütüphanesini kullanır. [Yerel sürücü](../tools/ios_local_tests.gd) her denemede ayrı test klasörü açar. Kaydedilen 001, ipucu, geri alma ve 002’ye devam akışı, iki dil, kontrast, metin, ses tetikleme, hareket tercihi ve yedi bölümün yerleşimi sınanır.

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
- Manuel çalıştırma, yedi gün saklanacak `ios-0.7.0-rc1-<run_id>-<attempt>` sonuç dosyasını hazırlayabilir. Yalnızca `build/ios/*/evidence/` içindeki durum, ölçümler, ekran görüntüleri ve SHA-256 listeleri alınır. Ön kontrol raporu ve cihaz raporu ayrı klasörlerde olur. Ön kontrol başarısı tek başına derleme kanıtı değildir.
- Kimlik bilgisi içerebilen üretilmiş Xcode projesi, uygulama, imzalama öğeleri ve test kaydı yüklenmez. Yerel bir Mac'te proje `build/ios/sim-*/game/` altında kalır. Barındırılan çalıştırıcının çalışma alanı geçicidir. Cihaz arşivi ve yayın imzalama bu iş akışına dahil değildir.
