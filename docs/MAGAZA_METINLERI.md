# KIVRIM KARGO · Mağaza metinleri · 0.7.0

**16 Aralık 2026 · PARTIAL** · Türkçe ve İngilizce metinler iki mağaza için hazırlandı. Mağaza hesaplarına girilmedi. iOS metinleri, gerçek iOS sürümündeki özellikler doğrulandıktan sonra kullanılmalı.

| Alan | Google Play | App Store |
|---|---|---|
| 1 · Ad | 30 karakter | 2–30 karakter |
| 2 · Alt başlık | — | 30 karakter |
| 3 · Kısa açıklama | 80 karakter | — |
| 4 · Açıklama ve ana özellikler | 4.000 karakter | 4.000 karakter, düz metin |
| 5 · Tanıtım | — | 170 karakter |
| 6 · Anahtar kelimeler | Ayrı alan yok | 100 bayt, virgüller dahil |
| 7 · Destek | Destek sayfası için | Destek sayfası için |
| 8 · Sürüm notları | Dil başına 500 Unicode karakteri | Güncellemede 4.000 karakter |

[Google Play liste alanları ve iletişim](https://support.google.com/googleplay/android-developer/answer/9859152?hl=en) ile [sürüm notları](https://support.google.com/googleplay/android-developer/answer/9859348?hl=en) için ortak sürüm notunu 500 karakterle sınırladık. Büyük harfler [oyunun kendi adının](../project.godot) parçasıdır. Başlığa veya kısa açıklamaya fiyat, sıralama ya da arama terimleri eklemeyin. [Google Play meta veri kuralları](https://support.google.com/googleplay/android-developer/answer/9898842?hl=en) geçerlidir.

Apple'ın [ad ve alt başlık](https://developer.apple.com/help/app-store-connect/reference/app-information/app-information/) ile [sürüm alanları](https://developer.apple.com/help/app-store-connect/reference/app-information/platform-version-information/) belgelerini esas aldık. İlk App Store sürümünde yenilik alanı açılmaz. [Ürün sayfası rehberindeki](https://developer.apple.com/app-store/product-page/) 100 karakterin yanında anahtar kelimeler için 100 UTF-8 bayt sınırını da uyguluyoruz.

### Yayın öncesi eksik alanlar

| Alan | Durum | Yerel hazırlık |
|---|---|---|
| Google Play destek e-postası | BLOCKED | Yayıncının adı ve doğrulanmış destek e-postası bekleniyor. |
| App Store destek URL’si | BLOCKED | [TR destek](../public/tr/support/index.html) ve [EN support](../public/en/support/index.html) gerçek iletişim bilgileriyle yayımlanmalı. |
| Google Play ve App Store gizlilik URL’si | BLOCKED | [TR gizlilik](../public/tr/privacy/index.html) ve [EN privacy](../public/en/privacy/index.html) için doğrulanmış, herkese açık adres yok. |

Yayıncı ve iletişim bilgilerini ekledikten sonra her dili [gizlilik kontrol listesindeki](GIZLILIK_VE_IZINLER.md) koşullara göre doğrulayın. Yerel dosya yollarını veya test sunucusunun adresini mağaza alanlarına girmeyin.

Proje kökünde `python -B tools/check_copy.py` iki dilde 16 metin alanını denetler. Satır sonları birer karakter sayılır. Destek metni için ölçüm bilgi amaçlıdır. Betik ayrıca marka adını proje ayarlarıyla karşılaştırır ve açıklamalardaki temel özellikleri arar. Yerel kontrol web adreslerini veya mağaza onayını doğrulamaz.

## TR · Türkçe

### 1 · Uygulama adı

```text
KIVRIM KARGO
```

### 2 · App Store alt başlığı

```text
Paket zincirini kıvır
```

### 3 · Google Play kısa açıklaması

```text
Paket zincirini kıvır, her paketi çerçeveye sığdır. 162 çevrim dışı bulmaca.
```

### 4 · Açıklama ve ana özellikler

```text
Son paket için bir kare eksik. Zinciri biraz açsan hepsi sığar mı?

Sarı bir ekleme dokun. Önce sola ve sağa dönünce paketlerin nereye ineceğine bak. Yönünü seçtiğinde eklemden sonraki paketler birlikte havalanıp 90 derece döner. Bir engelin üzerinden geçebilirsin ama üstüne inemezsin.

Bütün paketleri yeşil çerçeveye sığdır. Yıldızlı kareyi son pakete ayır. Yanında bir ok varsa sondan bir önceki paket de okun olduğu kareye gelmeli.

• Sabah Postası’ndan Kutup Işıkları’na uzanan 18 posta rotasında 162 farklı bulmaca çöz.
• Süre sınırı olmadan düşün. İstediğin kadar ipucu al, hamlelerini geri al veya baştan başla. Hepsi ücretsiz.
• Her rotanın dokuz teslimatını bitir, albümün için resimli bir kart kazan. Toplam 18 kart var.
• Her bölümü ilk kez tamamladığında bir pul kazan. Pullarınla 6 istasyonu üçer aşamada geliştir ve son rotalara ait 6 altın plakayı vitrinine ekle.
• Bir bulmacayı yeniden açıp daha az hamleyle bitirmeyi dene.

İnternet bağlantısı veya hesap gerekmez. İlerlemen cihazında saklanır. Reklam ve uygulama içi satın alma yoktur.

Türkçe veya İngilizce oyna. Üç metin boyutundan birini seçebilir, yüksek kontrastı açabilir ve animasyonları kapatabilirsin.
```

### 5 · App Store tanıtım metni

```text
Çan Avlusu’ndan Turna Gölü’ne doğru yola çık. Bir sonraki dönüşü önizle, teslimatlarını tamamla ve resimli kartlarını albümünde biriktir.
```

### 6 · App Store anahtar kelimeleri

```text
mantık,paket,posta,teslimat,geometri,döndürme,katlama,çevrim dışı,zeka
```

### 7 · Destek sayfası

```text
Paketler çerçevede olduğu hâlde teslimat bitmedi mi? Son paketin yıldızda olduğuna bak. Yıldızın yanında bir ok varsa önceki paket o karede olmalı. İpucu düğmesi bir hamle önerir. Dönüşü sen yaparsın.

İlerlemen cihazında saklanır. Sorun giderirken uygulama verilerini silme. Yardım isterken bölüm numarasını, oyun sürümünü ve sorundan hemen önce yaptığın hamleyi belirt. Kayıt dosyanı veya kişisel bilgilerini gönderme.
```

### 8 · Sürüm notları

```text
Eski kayıtların bu sürümle uyumluluğunu denetledik. 162 bulmaca ve 18 rota aynı kaldı. Kayıt ve gizlilik bilgilerini Ayarlar → Gizlilik bölümünden çevrim dışı okuyabilirsin.
```

## EN · English

### 1 · App name

```text
KIVRIM KARGO
```

### 2 · App Store subtitle

```text
Fold a chain of parcels
```

### 3 · Google Play short description

```text
Fold linked parcels to fit the frame in 162 offline puzzles.
```

### 4 · Description and key features

```text
You’re one square short of fitting the last parcel. What if you unfold the chain a little first?

Tap a yellow joint to preview where the parcels would land after a left or right turn. Pick a direction and every parcel beyond the joint lifts up and turns 90 degrees. You can swing over a block as long as you land clear of it.

Fit every parcel inside the green frame. Save the star for the last parcel. If there’s an arrow beside the star, the parcel just before it belongs on the arrow.

• Solve 162 different puzzles across 18 mail routes, from Morning Mail to Aurora.
• Take your time. There’s no timer. Hints, undo and restarts are free and unlimited.
• Collect 18 illustrated cards in your Delivery Album. Finish all nine deliveries on a route to earn its card.
• Earn a stamp the first time you solve each puzzle. Spend your stamps on three upgrades at each of 6 stations and 6 gold plaques from the final routes.
• Replay a puzzle and see if you can finish in fewer moves.

Play offline without an account. Progress stays on your device. There are no ads or in-app purchases.

Play in English or Turkish. Choose from three text sizes, turn on high contrast or switch off animations.
```

### 5 · App Store promotional text

```text
Follow the mail route from Bell Court to Crane Lake. Preview your next turn, finish each delivery and fill your album with illustrated cards.
```

### 6 · App Store keywords

```text
puzzle,logic,mail,delivery,geometry,rotate,spatial,offline,postcard,stamp
```

### 7 · Support page

```text
All the parcels fit but the delivery is still open? Check that the last parcel sits on the star. If there’s an arrow, place the parcel just before it on that square. Tap Hint for a suggested move, then choose the direction yourself.

Your progress is stored on this device. Keep the app data intact while troubleshooting. If you need help, include the level number, game version and the last move you made before the problem. Please leave out personal details and save files.
```

### 8 · Release notes

```text
We checked compatibility with earlier saves. All 162 puzzles and 18 routes are unchanged. Open Settings → Privacy to read how the game handles your save, even when you’re offline.
```
