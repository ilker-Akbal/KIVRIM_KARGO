# iOS derleme hazırlığı · 0.7.0 (7) · RC2

**16 Aralık 2026 · iOS BUILD BLOCKED.** Windows üzerinde kaynaklar, yerel Godot şablonu ve Python denetimleri sınandı. Xcode çalıştırılmadı. iPhone, iPad, iOS cihazı ve TestFlight sonuçları **NOT TESTED**. İmzasız simülatör uygulaması, IPA, cihaz arşivi ve iOS ekran görüntüsü üretilmedi. iOS’ta önceki 7 numaralı yapı gönderilmediği için sürüm 0.7.0, yapı 7 olarak kaldı. RC2 etiketi yalnız rapor ve test çıktılarında yer alır.

| Denetim | Sonuç | Kanıt veya eksik |
|---|---|---|
| Proje ve dışa aktarma ayarları | PASS | Dikey ekran, Compatibility, iPhone ve iPad, 0.7.0 ve yapı 7. Yalnızca Xcode projesi üretilir. |
| Platform kitaplıkları ve simge | PASS | Yerel 4.7.2.stable/ios.zip içinde hem cihaz hem simülatör için arm64 kayıtları ve kitaplık girdileri var. İki simge ayarı da 1024×1024, 8 bit RGB ve alfasız PNG. |
| Xcode şeması | PARTIAL | Şablonda var olmayan bir hedefe giden dört başvuru bulundu. [Yerel onarım denemesi](CI_DOGRULAMA.md) geçti. Xcode sonucu henüz yok. |
| CI EXECUTION BLOCKED | BLOCKED | Uzak depo ve çalıştırma izni yok. **IOS CI NOT TESTED**. [CI doğrulaması](CI_DOGRULAMA.md) |
| Xcode ve SDK | BLOCKED | Bu makinede macOS, Xcode ve simülatör çalıştırma ortamı yok. |
| Apple kimlikleri | BLOCKED | Bu uygulamaya ayrılan Bundle ID ve ilgili Team ID doğrulanmadı. |
| iPhone · Dynamic Island | NOT TESTED | Ayrı simülatör testi ve TR/EN incelemesi bekliyor. |
| iPad Pro · 13 inç | NOT TESTED | Ayrı simülatör testi, geniş ekran ve gerçek pencere değişimi bekliyor. |
| IOS SIGNING BLOCKED | BLOCKED | Dağıtım kimliği ve özel anahtarı, uyumlu profil ve App Store Connect erişimi doğrulanmadı. |
| IOS SCREENSHOTS BLOCKED | BLOCKED | Gerçek iOS çekimi yok. Mevcut Android görselleri olduğu gibi korundu. |

## Girdiler ve sürümler

[Godot 4.7 iOS yönergesi](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_for_ios.html) macOS, Xcode ve eşleşen dışa aktarma şablonlarını gerektiriyor. Godot simülatörde Compatibility işleyicisini destekliyor. [Ön ayarda](../export_presets.cfg) Team ID ve Bundle ID boş kalır. Kullanıcı Apple Developer hesabından takımına ait 10 karakterli kimliği ve uygulama için kayıtlı benzersiz Bundle ID’yi doğrulamalıdır. Android paket adına dayanarak bir Apple kimliği atanmadı.

[Apple’ın güncel koşullarına](https://developer.apple.com/support/upcoming-requirements/) göre 28 Nisan 2026’dan itibaren yüklemelerde en az Xcode 26 ve iOS/iPadOS 26 SDK, 9 Eylül 2026’dan itibaren de en az iOS 13 dağıtım hedefi isteniyor. [Godot 4.7.2 iOS dışa aktarıcısının varsayılan alt sınırı](https://github.com/godotengine/godot/blob/4.7.2-stable/platform/ios/export/export_plugin.h#L40) 15.0. Araç, gerçek derlemede Info.plist içinden alt sınırı, simülatör platformunu, dikey yönü, iki cihaz ailesini, kimliği ve sürümü kontrol eder.

[Kaynak simge](../assets/brand/ios-1024.png) tam kare. Köşeleri sistem şekillendirir. [Apple’ın simge kılavuzuna](https://developer.apple.com/design/human-interface-guidelines/app-icons) göre açık, koyu ve renkli görünümler gerçek cihazda incelenmeli. Kamera, mikrofon ve fotoğraf kullanım açıklamaları boş, izleme kapalı. Gerçek cihaz arşivinde Info.plist, yetkiler, bağlı bileşenler ve PrivacyInfo.xcprivacy içindeki API gerekçeleri [gizlilik raporuyla](GIZLILIK_VE_IZINLER.md) karşılaştırılmalı.

## Mac üzerinde doğrulama

Yerel hesapta Xcode, iOS 26 veya daha yeni simülatör ortamı, Godot 4.7.2 stable ve şablonu kurulu olmalı. [Xcode bileşenleri](https://developer.apple.com/documentation/xcode/downloading-and-installing-additional-xcode-components) içinden eksik simülatör ortamları kurulabilir. Kimlikleri terminal geçmişine yazmadan güvenli bir kaynaktan `KK_APPLE_TEAM_ID` ve `KK_IOS_BUNDLE_ID` ortam değişkenlerine sağlayın. `GODOT` değişkeni gerekirse çalıştırılabilir dosyanın tam yolunu alır.

```sh
python3 -B tools/ios_project.py --preflight
python3 -B tools/ios_project.py --build --simulate
```

[Derleme betiği](../tools/ios_project.py) yalnızca `build/ios/sim-*/` altında geçici derleme girdilerini hazırlar. Çalışma kopyasındaki ayarlar ve oyun dosyaları değişmez. Normal oyuna ait doğrulanacak Xcode projesi `game/KivrimKargo.xcodeproj` konumuna, ayrı test uygulaması `probe/` altına yazılır. Xcode için `Debug`, `iphonesimulator` ve imzasız derleme kullanılır. Normal uygulamada test sürücüsü yoktur. `--build` tek başına yalnızca normal uygulamayı derler.

RC2, [resmî 4.7.2 sürümünü](https://github.com/godotengine/godot/releases/tag/4.7.2-stable), ortak şemayı, Xcode uygulama hedefini ve Debug yapılandırmasını kontrol eder. `xcodebuild -showBuildSettings` sonucunda takım ve uygulama kimlikleri, imzanın kapalı olması, arm64 ve simülatör platformu doğrulanır. Derlemeden sonra ikili mimarisi `lipo` ile sınanır. Uygulamadaki PCK ile dışa aktarılan PCK bire bir eşleşmelidir. Bu kontrollerden biri başarısız olursa simülatör testi başlatılmaz.

[Simülatör betiği](../tools/ios_simulator.py) her cihaz için yeni bir simülatör açar. Önce normal oyunu başlatıp açılış görüntüsü alır. Ardından o simülatöre özel test uygulamasında 001’i açar, dönüşü geri alır, ücretsiz ipucunun hamle yapmadan doğru eklemi gösterdiğini kontrol eder ve bölümü bir hamlede çözer. Süreci sonlandırıp yeniden başlatır. 001 rekoru, bir pul ve 002’ye geçiş kontrol edilir. Sonraki ekranlarda yalnız bu test oturumunun belleğinde ileri bölümlere erişim açılır. Kullanıcı kayıtları veya gerçek cihazlar kullanılmaz.

İlk açılış ve yeniden açılışın farklı süreçlerde gerçekleştiği doğrulanır. [RenderingServer](https://docs.godotengine.org/en/4.7/classes/class_renderingserver.html#class-renderingserver-method-get-current-rendering-method) üzerinden çalışmakta olan işleyicinin `gl_compatibility` olduğu denetlenir. 001 ve 054 dâhil her çekimde gerçek dil, bölüm, hamle, metin boyutu ve kontrast durumu beklenen değerlerle karşılaştırılır. İki cihazın durumu ve sonuçları ayrı kaydedilir.

## Görüntüler ve elle incelenecek noktalar

[Apple’ın ekran görüntüsü ölçüleri](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/) 6,9 inç iPhone grubu için 1260×2736, 1290×2796 ve 1320×2868 dikey görüntüleri kabul ediyor. 13 inç iPad grubunda 2064×2752 ve 2048×2732 destekleniyor. Betik bu gruplardan aşağıdaki iki hedefi arar. Uygun cihaz bulunamazsa ilgili denemeyi engellenmiş olarak kaydeder.

| Cihaz | Boyut | Dil başına adaylar | Ek denetim |
|---|---|---|---|
| iPhone 16 veya 17 Pro Max | 1320×2868 | 001, 006, 037, 054, 108, 153, 162 | Dynamic Island, üst ve alt güvenli alan |
| iPad Pro 13 inç M4 veya M5 | 2064×2752 | Aynı yedi bölüm | Tahta genişliği, düğmelere erişim ve daralan yerleşim |

Her iki dilde 054 ve 153 ayrıca en büyük metin, yüksek kontrast ve kapalı animasyonla çekilir. `evidence/iphone/` ve `evidence/ipad/` altında `native/` doğrudan simülatör çekimlerini, `candidates/` o anda oyunun çizdiği RGB görüntüyü, `accessibility/` büyük metin örneklerini tutar. [Test sürücüsü](../tools/ios_smoke.gd) simülatörden onay gelene kadar aynı ekranı açık tutar. Mağaza adayı PNG’lerde boyut, CRC, RGB8, alfa bulunmaması ve tekrar kontrol edilir. Yeniden boyutlandırma veya Android görselinden dönüşüm yapılmaz.

Her adayı eşzamanlı simülatör çekimiyle karşılaştırın. Durum çubuğu, Dynamic Island, alt hareket alanı, pano, eklemler, TR/EN satırları ve düğmeler görünür olmalı. Otomasyon metin genişliklerini ve yerleşim sınırlarını ölçer. Dar alan denemesi oyun yerleşimine daha dar bir dikdörtgen verir. iPad pencere yöneticisiyle gerçek yeniden boyutlandırma, sesin dinlenmesi ve parmakla kullanım ayrıca sınanmalı.

## Gerçek cihaz ve dağıtım

[Apple dağıtım profili](https://developer.apple.com/help/account/provisioning-profiles/create-an-app-store-provisioning-profile/) için kayıtlı App ID, eşleşen Apple Distribution sertifikası ve özel anahtarı, geçerli provisioning profile ve uygun hesap rolü gerekiyor. Bunlar doğrulanır ve cihaz arşivine izin verilirse, normal oyunun temiz Xcode dışa aktarımında **Release** yapılandırmasıyla fiziksel iOS arm64 hedefi seçilmeli. Takım, Bundle ID, yetkiler ve profil uyuşması doğrulanıp Xcode Organizer’da arşiv incelenmeli. Ayrı simülatör projesinin test sürücüsü cihaz arşivine girmemeli. CI sertifika kurmaz, arşiv veya IPA oluşturmaz, App Store Connect’te kayıt açmaz ve TestFlight’a gönderim yapmaz.
