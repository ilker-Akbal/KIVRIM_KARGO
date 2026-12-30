# KIVRIM KARGO · Oyuncu gözlem fişi · RC2

**HUMAN PLAYTEST NOT TESTED.** Bu boş formu gönüllünün izniyle doldurun. Ad, iletişim bilgisi, ekran kaydı veya kişisel kayıt dosyası istemeyin. Oyuncu istediği anda bırakabilir.

**Oturum kodu** _____   **Tarih** _____   **Cihaz / ekran** _____   **Dil** _____

**Metin boyutu** _____   **Kontrast** _____   **Hareket** _____   **Ses** _____

[Yerel test APK’sı](../build/android/KivrimKargo-debug.apk) · sürüm 0.7.0 (8) · [SHA-256](../build/SHA256-0.7.0-rc2.txt). Kişisel oyun kaydı bulunmayan ayrı bir test cihazı kullanın. [İki oturumluk plandaki](OYUNCU_TEST_PLANI.md) 107 ve 161 teslimatlı örnekler [ilk](../tests/fixtures/profile-v4-107.json) ve [ikinci](../tests/fixtures/profile-v5-161.json) oturum içindir. APK’da hazır oyuncu kaydı yoktur. Gözlemci, her oturum için yalnızca boş ve ayrı bir Android test ortamında [hazırlık betiğini](../tools/playtest.py) kullanabilir. Normal oyunda ilerleyerek açılan bölümler de kullanılabilir.

Örnek hazırlık komutunu yalnızca oyun hiç kurulmamış, izinli bir test cihazında çalıştırın. İkinci oturum için başka bir boş test ortamında `--completed 161` kullanın. Mevcut kurulumda araç durur. Oyuncunun uygulamasını kaldırmayın veya verisini silmeyin.

```powershell
python -B tools/playtest.py --serial $testCihazi --completed 107 --dedicated-test-device
```

**Oyuncuya okuyun**
«Bir eklem seçip hareket edecek paketleri gösterin. İki yönde nereye ineceklerini anlatın. Karar vermek zorlaşınca ipucu isteyebilir veya geri alabilirsiniz. İstediğiniz zaman durabiliriz.»

**Gözlemci için**

Her bölümde en çok iki dakika ilk tercihi izleyin. Yanlış ekleme dokunma sayısını ve ipucundan sonra yönü nasıl seçtiğini yazın. Sonuç alanında “bitti”, “bıraktı” veya “denenmedi” kullanın. Süre dolduğunda gerekirse sıradaki bölüme geçin.

| Bölüm | Odak | Süre | Yanlış dokunuş | İpucu | Sonuç, gözlem veya kısa alıntı |
|---|---|---|---|---|---|
| 006 | Havadaki yol ve iniş | | | | |
| 014 | Yıldız ve geçici çıkış | | | | |
| 016 | Eklem kısıtı | | | | |
| 037 | Düz yön oku | | | | |
| 054 | Uzun zincir, eklem numarası | | | | |
| 090 | Sol ve sağ önizleme | | | | |
| 108 | Son bağlantı, kart, atlama | | | | |
| 117 | Tek yön ve son paket | | | | |
| 126 | Dar alan ve geri alma | | | | |
| 135 | Farklı son şekiller | | | | |
| 144 | İlk hamlenin etkisi | | | | |
| 153 | Paket grubunu izleme | | | | |
| 162 | İpucundan sonra karar | | | | |

**Rotalar ve albüm** · Son rotaya geri dönebildi mi? Kartı kaydırıp plakayı buldu mu? _____

**Tempo** · Hangi hareket hızlı veya yavaştı? Animasyon kapatılınca ne değişti? _____

**Okunabilirlik ve ses** · Parmakla örtülen alan, kesilen yazı veya anlaşılmayan işaret oldu mu? _____

**Son soru** · «Tek bir şeyi değiştirebilseydiniz neyi seçerdiniz?» _____
