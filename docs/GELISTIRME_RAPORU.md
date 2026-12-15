# KIVRIM KARGO · Faz 7 · v0.7.0-rc1

**16 Aralık 2026** · Godot 4.7.2 stable · Compatibility · TR/EN · Çevrim dışı

Başlangıç `main` üzerinde temiz `1d96730` idi. Android kimliği `com.kivrimkargo.game` olarak kaldı. Android ve iOS sürümü 0.7.0, yapı numaraları 7. Windows sürüm alanları 0.7.0.0. RC1 eki yalnız aday dosya adlarına ve raporlara girdi.

## Değişiklikler

- [Android paketleme](ANDROID_YAYIN.md) doğrulanmış yükleme sertifikasını denetliyor. [Anahtar aracı](../tools/create_upload_key.ps1) varsayılan olarak yazmıyor. Yeni DEX ve kaynak karşılaştırmaları beklenmeyen SDK veya eksik girdide duruyor.
- [iOS iş akışı](CI_DOGRULAMA.md) doğrulanmış kimliklerle elle başlatılabilecek şekilde hazırlandı. Yalıtılmış test sahnesi normal oyun paketinden ayrı tutuluyor.
- [Gizlilik ve destek](GIZLILIK_VE_IZINLER.md) sayfaları yerel HTTP üzerinde sınandı. [Play görselleri](magaza/README.md) iki dilde sekizer kareye ayrıldı. [Metinler](MAGAZA_METINLERI.md) ve yaş taslakları yenilendi.
- Windows paketi, önceki sürümle oluşturulan kayıtla da sınanabiliyor. [Gönüllü formu](OYUNCU_TEST_FORMU.md) ve sadece temiz test kurulumunu hazırlayan araç eklendi.

## Korunan kapsam

Oyun betiklerinde, sahnelerde, 162 JSON dosyasında ve oyun varlıklarında değişiklik yok. 18 rota, 18 kart, altı istasyon ve 18 aşama, altı plaka, 12 ses efekti korundu. Toplam 162 benzersiz pulun 108’i istasyonlara, 54’ü plakalara yeter. İpucu sınırsız ve ücretsiz. Geri alma ve baştan başlama ücretsiz. Hesap, reklam ve ödeme yok. Kayıt biçimi v5 kaldı.

## Regresyon

Başlangıç ve RC1 ayrı ayrı **2.229.893 kontrol, 0 hata** verdi. Aşağıda tek koşunun dağılımı var. Windows paketinden tekrarlanan arayüz testi ile platform araçları bu sayıya dahil değil.

| Grup | Kontrol | Sonuç |
|---|---:|---|
| [Bulmaca](COZUM_RAPORU.md) | 2.061.143 | 162/162 çözüm, 34.204 durum, 458.644 önizleme, 1.440 hamle. 1.829 ipucu ve tüm eski referanslar eşleşti. |
| Kayıt, ekonomi ve ses | 1.465 | Tam ve 161 teslimatlık v5 profilleri, eski biçimler, yedek kurtarma, ödül ve harcama kontrolleri. |
| Arayüz | 120.263 | 648 yerleşim, tüm çözümlerin ekranda oynatılması, fare ve dokunma. |
| Erişilebilirlik | 30.991 | 1.680 yerleşim, üç yazı boyutu, iki dil, yüksek kontrast, güvenli alan ve klavye. |
| Hareket ve çizim | 15.533 + 498 | Dönüş, geri alma, kapalı animasyon, istasyon ve kart görünümleri. |

Faz 6’nın performans kabul sonuçları ile yeni karşılaştırma [ayrı raporlanıyor](PERFORMANS_RAPORU.md). Çizim kodu veya görsel kalite değişmedi. [Aday kararı ve doğrulanan dosyalar](RELEASE_CANDIDATE_RAPORU.md).
