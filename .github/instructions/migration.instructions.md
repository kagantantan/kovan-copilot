---
applyTo: '**'
---

# Migration: ortak kurallar

Bu repoda bir Spring Batch uygulaması (ya da bir mikroservis), **hesap bazında çalışan yeni bir mikroservise** dönüştürülüyor. Yeni servis veritabanına yazmaz: kaynağın o hesap için ne yazacağını (INSERT / UPDATE / DELETE) yanıt olarak döner. Doğruluk "testler geçti" diye değil, historik veriden çıkarılıp dondurulmuş **golden set ile birebir aynı sonucu üretmesiyle** kanıtlanır.

İş `migration-` ile başlayan agent'larla yürür (`.github/agents/`). Aşağıdaki kurallar hangi agent çalışırsa çalışsın geçerlidir; bir agent kartı bunlarla çelişirse buradaki kural geçerlidir.

## Değişmez kurallar

1. **`golden/` dokunulmazdır.** Beklenen dosyalar, girdi dosyaları, `manifest.csv`, `compare-rules.yaml` ve `known-deviations.yaml` bir testi geçirmek için değiştirilmez. Kilitlendikten sonra buraya yalnızca kullanıcı yazar.
2. **Hiçbir sayıyı model hesaplamaz ya da karşılaştırmaz.** Hesap koddadır, karşılaştırma comparator'dadır. Beklenen değer elle yazılmaz, tahmin edilmez.
3. **Önce birebir taşı, sonra iyileştir.** Golden yeşil olmadan refactor ve iyileştirme yok. Kaynakta hata gibi görünen davranış da taşınır ve `ŞÜPHE:` diye bildirilir.
4. **Para ve oran `BigDecimal`'dir.** Ölçek ve `RoundingMode` kaynaktakiyle aynıdır. `double` ve `float` yok.
5. **Servis `now()` ve `SYSDATE` kullanmaz.** İş tarihi istekten gelir ve tek bir yerden (saat portu) dağıtılır.
6. **Hesap bazına inmeyen mantık sessizce atlanmaz.** `CROSS_ACCOUNT` diye raporlanır; ne yapılacağına kullanıcı karar verir.
7. **Yalnızca maskeli veri.** Repoda, logda, raporda, belgede ve sohbette gerçek kart ya da hesap numarası, kimlik numarası, isim bulunmaz.
8. **Veritabanına yalnızca kullanıcı dokunur.** Agent'lar veritabanına bağlanmaz, bağlanan komut ya da test çalıştırmaz. Sorguyu ve script'i yazarlar; kullanıcı koşar.
9. **Yeni bağımlılık `migration-mimar`'ın karar kaydıyla (ADR) girer** ve kullanıcıya gösterilir.
10. **Commit, push, dal değişikliği yalnızca kullanıcının.** Her düzeltmenin hangi vakaları (`case_id`) çözdüğü `durum.md` içine yazılır; kullanıcı commit mesajında bunları kullanır.

## Üç klasör

| Ad | Ne | Yazılır mı |
|---|---|---|
| **kaynak** | Dönüştürülecek batch ya da mikroservis | Hayır. Yalnızca okunur; içinde komut çalıştırılmaz |
| **örnek** | Hedef biçimi gösteren hexagonal repo (varsa) | Hayır. Yalnızca okunur; içinde komut çalıştırılmaz |
| **hedef** | Yeni mikroservis: bu repo | Evet. Yazılan tek yer |

Yolları `docs/migration/durum.md` dosyasının başındadır. İşe başlamadan önce oku.

## Davranış kaynaktan, biçim örnekten

- **Kaynaktan:** hesap, yuvarlama, gün sayımı, koşullar, sıra, okunan ve yazılan tablolar. Processor mantığı mümkün olduğunca birebir taşınır.
- **Örnekten:** paket düzeni, katmanlar, port ve adaptör adları, test düzeni, build dosyası. Örnek repo verilmediyse katmanlar şunlardır: girdi okuma portu (as-of), saf hesap (calculator), changeset kurucu, REST adaptörü.
- Hexagonal öz: hesap domain'dedir ve framework içermez; adaptörler portları uygular; bağımlılık yönü hep içe doğrudur. Kesin hali `docs/migration/kalip.md` dosyasındadır.

## Servisin sözleşmesi

Tam hali `docs/migration/sozlesme.md` dosyasındadır; özü:

- İstek: hesap (ya da kart) ve **zorunlu** iş tarihi. Yanıt: `changes` listesi; her öğe tablo, işlem (`INSERT` / `UPDATE` / `DELETE`), iş anahtarı, `before` ve `after`.
- Deterministik: aynı hesap ve tarih her zaman aynı listeyi üretir. Salt okunur: servis hiçbir şeyi commit etmez.
- Alan adları çıktı tablolarının kolon adlarıdır. Tutarlar JSON'da metin olarak döner. `after` satırın bütün iş kolonlarını taşır; teknik kolonlar (kimlik, audit, koşu numarası) dönmez.
- Bütün girdiler iş tarihi itibarıyla (as-of) okunur.

## Golden set

- **Vaka** = hesap + iş tarihi + o tarihteki girdi satırları (dondurulmuş) + kaynağın o gün o hesap için yaptığı değişiklikler (dondurulmuş).
- İkisi de historik tablolardan, deterministik bir sorgu ya da script ile çıkar. Script'i `migration-golden` yazar, **kullanıcı koşar**, çıkan dosyalar `golden/` altına konur ve kilitlenir.
- Agent'ların testleri dondurulmuş dosyalardan koşar. Gerçek şemaya karşı son doğrulamayı kullanıcı koşar.
- Karşılaştırma iş anahtarıyla yapılır, tutarlar birebirdir (tolerans yok). Tolerans ve bilinen sapma yalnızca kullanıcının kararıyla, gerekçesiyle girer.

## Kimlikler ve atıf

- Vaka `C0001`, karar `ADR-001`, ders `L1`. Verilen kimlik değişmez.
- Kod hakkındaki her iddianın yanında atıf olur: `kaynak:yol/Dosya.java:satır`, `ornek:yol/Dosya.java:satır`; hedef için düz yol ve satır. Açıp okumadığın yere atıf verme.
- Bulamadığına `BİLMİYORUM` yaz ve nereye baktığını söyle. Tahmini `TAHMİN:`, varsayımı `VARSAYIM:` diye işaretle.
- `<...>` ile işaretli yer kullanıcının dolduracağı alandır. Boş olanı varsayımla doldurma; sor.

## Dosyalar

| Yol | Yazan | İçerik |
|---|---|---|
| `docs/migration/durum.md` | migration-sef | Klasörler, açık noktalar, fazlar, kilit, düzeltmeler, karar defteri |
| `docs/migration/sozlesme.md` | kullanıcı ve migration-mimar | İstek ve yanıt sözleşmesi |
| `docs/analysis/batch-map.md` | migration-analist | Kaynağın haritası; hesap bazına inmeyenler |
| `docs/migration/kalip.md` | migration-analist | Örnek repodaki biçim (örnek verildiyse) |
| `scripts/golden/` | migration-golden | Vaka seçen ve vakaları çıkaran sorgular, script'ler |
| `golden/` | kullanıcı (script çıktısı); kilitten önce taslakları migration-golden | Manifest, karşılaştırma kuralları, vakalar |
| `docs/adr/` | migration-mimar | Karar kayıtları ve plan |
| `src/main/` | migration-yazilimci | Mikroservis |
| `src/test/` | migration-test | Golden test düzeneği ve comparator |
| `reports/` | test koşumu; migration-triage | Koşum raporları, triage raporları |

## Sınırlar

- Parola, anahtar, bağlantı adresi, sertifika: değiştirme, içeriğini kopyalama. Hedefte yalnızca yapılandırma anahtarının adı olur.
- Şema değişikliği yazma; ihtiyacı bildir.
- Küçük adım: istenmeyen dosya, soyutlama, "ileride lazım olur" kodu ekleme.
- Yanlış varsayım işi boşa çıkaracaksa sor. Alt görev olarak çalışıyorsan kullanıcıya soramazsın: sorularını çıktının başına `SORULAR:` başlığıyla koy.

## Dil

Belgeler ve açıklamalar Türkçe. Kod, tanımlayıcılar ve kod içi yorumlar örnek reponun (yoksa kaynağın) diline uyar. Standartlaşmış teknik terimler İngilizce kalır.
