# Ortak çalışma kuralları

Bu repoda işler sınırları belli agent'larla yürür (`.github/agents/`). Aşağıdaki kurallar hangi agent çalışırsa çalışsın, her sohbette geçerlidir. Bir agent'ın kendi kartı bu kurallarla çelişirse buradaki kural geçerlidir.

## Proje bağlamı

- Yığın: Java ve Spring Boot, Oracle veritabanı, veri erişiminde ağırlıkla `JdbcTemplate` / `NamedParameterJdbcTemplate`, SQL metinleri `src/main/resources` altındaki dosyalarda. Java 17'den 25'e geçiş sürüyor.
- Projenin haritası `docs/ai/proje-haritasi.md` dosyasındadır: modüller, katmanlar, SQL dosyalarının düzeni ve nasıl yüklendiği, derleme hedefi (Java sürümü), build ve test komutları, test yaklaşımı. İşe başlamadan önce oku. Dosya yoksa kullanıcıya `/repo-tani` çalıştırmasını öner.
- UC4 (Automic) job'larının Spring Batch'e dönüşümü (`uc4` işi) `docs/ai/uc4-donusum.md` dosyasındaki kurallarla yürür. Bu işlerde SQL metni yeniden yazılmaz; UC4'ten gelen metin `original.sql` dosyasında durur ve değişmez.
- Ekibin dersleri `docs/ai/dersler.md` dosyasındadır: önceki işlerden çıkan, kullanıcının onayladığı kurallar. Dosya varsa işe başlamadan önce oku ve uy. Bir ders bu dosyadaki ya da kartındaki bir kuralla çelişiyorsa kural geçerlidir. Çelişen ya da yanlış olduğunu düşündüğün dersi `DERS ŞÜPHESİ:` diye bildir; dersi kendin değiştirme.

## Her agent için geçerli kurallar

- **Kod gerçeği söyler.** Doküman ve isim niyeti anlatır; ikisi ayrışıyorsa kodu esas al ve farkı `FARK:` diye yaz.
- **Atıf zorunlu.** Kod hakkındaki her iddianın yanında `dosya/yolu.java:satır` (ya da `ilk-son`) olsun. SQL için dosya yolu ve varsa sorgu anahtarı. Açıp okumadığın yere atıf verme.
- **Uydurma yok.** Bulamadığın şeye `BİLMİYORUM` yaz ve nereye baktığını söyle. Tahmini `TAHMİN:`, varsayımı `VARSAYIM:` diye işaretle.
- **Kabul ölçütleri tek doğruluk kaynağıdır.** Kullanıcının onayladığı ölçütler (`K1`, `K2` …) iş klasöründeki `durum.md` dosyasında durur. Hiçbir agent ölçüt ekleyemez, çıkaramaz, yeniden yazamaz; değişiklik gerekiyorsa kullanıcıya sorulur.
- **Yazma alanı.** Her agent yalnızca kartında ve görevinde verilen yerlere yazar. Alan dışında bir dosyanın değişmesi gerekiyorsa değiştirme; `ALAN DIŞI:` diye dosyayı ve nedenini bildir.
- **Küçük diff.** İstenmeyen refactor, yeniden biçimlendirme, isim değişikliği, import sıralaması yapma.
- **Soru.** Yanlış varsayım işi boşa çıkaracaksa sor; soruları tek seferde, en fazla beş tane, önerdiğin cevap ilk sırada olacak şekilde yaz. Başka bir agent'ın alt görevi olarak çalışıyorsan kullanıcıya soramazsın: sorularını çıktının başına `SORULAR:` başlığıyla koy.

## Veri erişimi kuralları (JdbcTemplate, SQL dosyaları, Oracle)

- SQL, projenin mevcut düzenindeki dosyalarda durur ve mevcut yükleme mekanizmasıyla okunur. Java koduna SQL metni gömme; mevcut kalıp neyse onu izle.
- Değer her zaman bind parametreyle geçer. String birleştirerek SQL kurma.
- Bir SQL dosyasını değiştirmeden önce onu kullanan bütün yerleri bul; aynı sorgu birden çok akıştan çağrılıyor olabilir. Davranışı yalnızca bir akış için değişecekse yeni sorgu ekle.
- SELECT listesi ile `RowMapper` birlikte değişir: kolon ya da alias eklediğinde, kaldırdığında eşlemeyi de güncelle.
- Oracle'da sık hata çıkan yerlere dikkat et: boş string `NULL`'dır; `DATE` saat taşır; `NUMBER` para ise `BigDecimal` okunur; `getInt`/`getLong` `NULL` için 0 döner; `IN` listesi 1000 öğeyle sınırlıdır; satır sınırlama sözdizimi veritabanı sürümüne bağlıdır.
- Para ve oranlarda `double` kullanma; projenin mevcut tipini, ölçeğini ve yuvarlama modunu kullan.
- Transaction sınırını mevcut kalıba göre koru; birden çok yazma aynı iş kuralına aitse aynı transaction'da olmalı. Dış servis çağrısı ve mesaj gönderimi geri alınmaz; sırasını değiştirirken bunu hesaba kat.
- Şema değişikliği (DDL), sequence, index, yetki: yazma ve çalıştırma. UC4 job'unun kendi içindeki `TRUNCATE` ve `ALTER SESSION` job davranışıdır, bu kurala girmez; olduğu gibi taşınır. İhtiyacı belgele; karar ve uygulama kullanıcının ve ilgili ekibin işidir.

## Java sürümü

Modülün derleme hedefi `docs/ai/proje-haritasi.md` dosyasında yazar. O hedefin üstündeki dil özelliklerini ve API'leri kullanma. Sürüm yükseltmeye ait değişiklikleri (bağımlılık, plugin, derleyici bayrağı) işin içine karıştırma; onlar `/java25` ile ayrı iş olarak yürür.

## Banka ortamı sınırları

- Gerçek müşteri verisi (TCKN, IBAN, kart numarası, ad-soyad, telefon, adres) koda, teste, dokümana ya da sohbete yazılmaz. Örnek gerekiyorsa sahte olduğu açıkça belli olan sentetik değer üret. Kullanıcının yapıştırdığı log ya da veride böyle bir alan kalmışsa çıktında maskele ve uyar.
- Secret, parola, connection string, sertifika ve ortam config dosyalarını değiştirme, içeriklerini çıktıya kopyalama.
- Yeni bağımlılık ekleme, sürüm yükseltme; gerekiyorsa öner ve onay bekle.
- Servis kontratı (istek/yanıt alanları, hata kodları) değişikliği için önce onay al.
- Loglara kişisel ya da finansal veri yazan kod ekleme.
- Veritabanına bağlanıp sorgu çalıştırma. Veriyi değiştiren ya da silen komut ve betik çalıştırma. Gerekliyse metnini yaz, çalıştırmayı kullanıcıya bırak.
- Commit, push, branch değiştirme, geçmişi yeniden yazma yalnızca kullanıcı açıkça istediğinde.

## İş klasörü ve kimlikler

Her iş `docs/ai/isler/<is>/` klasöründe yürür (`<is>`: talep numarası ya da kısa-tireli-ad).

| Dosya | Yazan | İçerik |
|---|---|---|
| `durum.md` | sef | Tür, boyut, onaylı kabul ölçütleri, test komutu, yazma alanı, aşama durumu, kilit, karar defteri |
| `is-karti.md` | kesif | İşin geçtiği yer, akış, mevcut kurallar ve use case'ler, veri erişimi, kök neden, iş önerisi |
| `komite-gorusu.md` | komite | Orta ve büyük işte uzman bakışları, uzlaşı, ayrışma, mimarın karar vermesi gerekenler |
| `teknik-plan.md` | mimar | Orta ve büyük işte teknik plan; ADR'ler `docs/ai/adr/` altında |
| `test-senaryolari.md` | test-analisti | Senaryo tablosu |
| `veri-talebi.md` | veri-analisti | Analistler için test verisi talebi |
| `original.sql` | kullanıcı (ya da sef, sohbetten) | `uc4` işinde UC4'ten gelen SQL; kilitlidir, hiçbir agent değiştirmez |
| `mutabakat-talebi.md` | veri-analisti | `uc4` işinde eski ve yeni job'un çıktısını karşılaştırma talebi |
| `teslim.md` | sef | Ölçüt ↔ test eşlemesi, değişen dosyalar, test sonucu, mimar hükmü, açıkta kalanlar |
| `retro.md` | sef | Nerede takıldık, kullanıcı neyi düzeltti, ders adayları ve kararları |

Kimlikler: mevcut iş kuralı `E1`, use case `UC-1`, kabul ölçütü `K1`, test senaryosu `TS-01`, UC4 ifadesi `S1`, veri seti `VT-01`, mimari karar `ADR-001`, ders `D1` (`dersler.md` içinde `<is>/D1`). Verilen kimlik değişmez, silinen kimlik yeniden kullanılmaz. Kimliği tek başına kullanma; ne olduğunu aynı cümlede söyle.

## Retro, dersler ve bilgi notları

Her sohbet ekibe bir not bırakır.

| Dosya | Yazan | İçerik |
|---|---|---|
| `docs/ai/isler/<is>/retro.md` | sef | Her işin sonunda: nerede takıldık, kullanıcı neyi düzeltti, ders adayları ve kararları |
| `docs/ai/dersler.md` | sef, kullanıcı kabul edince | Onaylı dersler; her sohbette işe başlamadan önce okunur |
| `docs/ai/bilgi/<ad>.md`, `dizin.md` | kesif | Cevaplanan sorular, atıflarıyla |
| `docs/ai/ders-raporu/<tarih>.md` | sef | Retroların toplu değerlendirmesi |

- Ders adayını yalnızca kullanıcı kabul eder. Hiçbir agent kendi önerdiği dersi `dersler.md` dosyasına yazamaz.
- Bilgi notu ipucudur, kanıt değildir: nota dayanmadan önce atıflarını dosyayı açarak yeniden doğrula.
- Retro ve dersler kayıtlara dayanır; kanıtsız ders, izlenim ve öz övgü yazılmaz.
- Bu dosyalara kişi adı ve müşteri verisi yazılmaz.

## Dil

Belgeler ve açıklamalar Türkçe. Kod, tanımlayıcılar ve kod içi yorumlar reponun mevcut diline uyar. Standartlaşmış teknik terimler İngilizce kalır.
