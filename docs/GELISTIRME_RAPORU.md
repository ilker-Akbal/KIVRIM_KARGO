# KIVRIM KARGO · Faz 8 · v0.7.0-rc2

**30 Aralık 2026** · Godot 4.7.2 stable · Compatibility · TR/EN · Çevrim dışı

Başlangıç `main` üzerinde temiz `6d3b49b` idi. Android kimliği `com.kivrimkargo.game` olarak kaldı. Android 0.7.0 sürümünün arşiv kodu 7’den 8’e yükseltildi. iOS 0.7.0 (7) korundu. Windows sürüm alanları 0.7.0.0. RC2 eki yalnız aday dosya adlarına ve raporlara girdi.

## Değişiklikler

- [A/B çalışması](FAZ8_PERFORMANS_KOK_NEDEN.md) arşiv APK’larının kimliğini, 36 eski turun ham sürelerini ve 24 yeni turun senaryo olaylarını doğruladı. Sıfır ve tek çizim, konuk Android zamanlayıcısı ve ana bilgisayar sayaçları ayrı ölçüldü. RC1’e özgü kararlı bir oyun gerilemesi bulunamadı. **PERFORMANCE PARTIAL**.
- [Android araçlarında](ANDROID_YAYIN.md) anahtar yolu, izinler ve sertifika eşleştirme kontrolleri sıkılaştırıldı. RC1 paketleri korumalı arşive ayrıldı. Windows ZIP’inde kayıt geçişi ve Android’de aynı imzayla 7 → 8 güncelleme doğrulandı.
- [iOS CI hazırlığında](CI_DOGRULAMA.md) dört Xcode şema başvurusunun denetimi, simülatör ve şablon doğrulamaları genişletildi. Yerel 15 yardımcı test ve 190 Godot kontrolü geçti. macOS üzerinde gerçek derleme yapılmadı.
- [Web ve mağaza](MAGAZA_EKSIKLERI.md) için doğrulanmamış alanları belirleyen denetim, yerel web önizleme arşivi ve 18 görselden oluşan Play klasörü hazırlandı. [Oyuncu gözlem fişinde](OYUNCU_TEST_FORMU.md) sürüm ve paket özeti bağlantısı güncellendi.

## Korunan kapsam

Oyun betiklerinde, sahnelerde, 162 JSON dosyasında ve oyun varlıklarında değişiklik yok. 18 rota, 18 kart, altı istasyon ve 18 aşama, altı plaka, 12 ses efekti korundu. Toplam 162 benzersiz pulun 108’i istasyonlara, 54’ü plakalara yeter. İpucu sınırsız ve ücretsiz. Geri alma ve baştan başlama ücretsiz. Hesap, reklam ve ödeme yok. Kayıt biçimi v5 kaldı.

## Regresyon

RC1’deki sonuç RC2’de yeniden üretildi. Altı grubun toplamı **2.229.893 kontrol, 0 hata** verdi. Aşağıda tek koşunun dağılımı var. Windows paketinden tekrarlanan arayüz testi ile platform araçları bu sayıya dahil değil.

| Grup | Kontrol | Sonuç |
|---|---:|---|
| [Bulmaca](COZUM_RAPORU.md) | 2.061.143 | 162/162 çözüm, 34.204 durum, 458.644 önizleme, 1.440 hamle. 1.829 ipucu ve tüm eski referanslar eşleşti. |
| Kayıt, ekonomi ve ses | 1.465 | Tam ve 161 teslimatlık v5 profilleri, eski biçimler, yedek kurtarma, ödül ve harcama kontrolleri. |
| Arayüz | 120.263 | 648 yerleşim, tüm çözümlerin ekranda oynatılması, fare ve dokunma. |
| Erişilebilirlik | 30.991 | 1.680 yerleşim, üç yazı boyutu, iki dil, yüksek kontrast, güvenli alan ve klavye. |
| Hareket ve çizim | 15.533 + 498 | Dönüş, geri alma, kapalı animasyon, istasyon ve kart görünümleri. |

Faz 6 ve Faz 7 sonuçları ile yeni karşılaştırma [ayrı raporlanıyor](PERFORMANS_RAPORU.md). Çizim kodu veya görsel kalite değişmedi. [Aday kararı ve doğrulanan dosyalar](RELEASE_CANDIDATE_RAPORU.md).

[Doğrulama, izin ve hesap adımları](YAYIN_ENGEL_KAPATMA_PLANI.md) tek listede verildi. Git gönderimi, kalıcı anahtar, harici yayın veya mağazaya yükleme yapılmadı.
