# Copilot orkestrası: kullanım

Kovan'ın yalın akışının ve mimari komitenin GitHub Copilot'a taşınmış hali. İşi sen iş diliyle anlatırsın; şef onu aşamalara böler, her aşamayı sınırı belli bir agent yürütür, karar anlarında sana gelir.

Bu set genel ekiptir: belirli bir ürüne özel uzman içermez, her projede aynı çalışır. Ekipteki herkes kullanabilir; soru sormak, hata bildirmek, test senaryosu çıkarmak ve özellik eklemek aynı ekibin işidir. Her iş sonunda retrosunu yazar; onayladığın dersler sonraki sohbetlere taşınır (bkz. "Retro ve dersler"). UC4 job'larını Spring Batch'e taşımak için ayrı bir iş türü vardır (bkz. "UC4 dönüşümü").

Copilot'u ilk kez kullanıyorsan önce [ILK-GUN.md](ILK-GUN.md) dosyasını izle: kurulum, sohbeti açma, agent seçme, adım adım.

## Kurulum

1. Bu klasördeki `.github/` ve `docs/ai/` klasörlerini çalışacağın reponun köküne kopyala. Repoda zaten `.github/copilot-instructions.md` varsa üzerine yazma; iki dosyayı birleştir.
2. IDE'de Copilot Chat'i aç, agent seçicide `sef`, `kesif`, `komite`, `mimar` ve diğerlerinin göründüğünü kontrol et. JetBrains'te: Copilot Chat panelinde ayarlar simgesi → Customizations.
3. Görünmüyorsa: custom agent, prompt dosyası ve subagent özellikleri IDE eklentisinde önizleme olabilir; eklenti ayarlarından açılmaları gerekebilir. Kurum politikası kapatmışsa "Yedek yol" bölümüne bak.
4. İlk komut: `/repo-tani` (komut çalışmıyorsa `kesif`'i seç ve "`.github/prompts/repo-tani.prompt.md` dosyasındaki görevi yap" yaz). Çıkan `docs/ai/proje-haritasi.md` dosyasını oku, yanlışları düzelt, "Belirsizler"i cevapla. Bütün agent'lar bu dosyaya dayanır; on dakikanı buraya ver.
5. Deneme: `/soru` ile iyi bildiğin bir akışı sor. Atıflar doğru yere gidiyorsa kurulum tamam.
6. İlk gerçek iş (yeni özellik + retro) için adım adım kontrol listesi: [ILK-DENEME.md](ILK-DENEME.md).

## Komutlar

| Komut | Ne zaman | Sonuç |
|---|---|---|
| `/repo-tani` | Başlarken, sonra yapı değiştikçe | `docs/ai/proje-haritasi.md` |
| `/soru <soru>` | "Bu nasıl çalışıyor, nerede, neden" | Atıflı cevap; kod değişmez, cevap bilgi notu olarak kaydedilir |
| `/hata <belirti>` | Bugünkü davranış yanlış | Kök neden, hatayı yeniden üreten test, düzeltme |
| `/ozellik <ihtiyaç>` | Bir endpoint'in arkasına yeni use case | İş kartı, (plan), senaryolar, veri talebi, test, kod |
| `/test-veri <endpoint>` | Kod değişmeyecek; senaryo ve veri lazım | Senaryo tablosu, analistlere veri talebi |
| `/uc4 <job adı>` | UC4'teki bir SQL job'u projeye Spring Batch job'u olarak eklenecek | İş kartı (ifade → step), plan, eşdeğerlik testleri, kod, mutabakat talebi |
| `/komite <soru>` | Mimari fikir almak | Uzman bakışları ve sentez |
| `/java25 <kapsam>` | Sürüm geçişi planı | Envanter, geçiş planı, ADR'ler |
| `/retro [iş]` | Şef retroyu yazmadıysa ya da iş yarıda kaldıysa | `retro.md` ve ders adayları |
| `/ders-bakimi` | Haftada bir ya da on işte bir | Tekrar eden takılmalar, yaramayan dersler, kit önerileri |

Komutlar kısayoldur ve her ortamda çalışmayabilir: IntelliJ'de önizleme özelliğidir; VS Code'da yalnızca Şubat 2027'de kaldırılacak "Local" oturum türünde çalışır. Her zaman çalışan yol, agent seçicide `sef`'i (soru için `kesif`'i, fikir için `komite`'yi) seçip işi düz cümleyle anlatmaktır; türü şef belirler.

## Akış

```
istek → sef → kesif ─────────► [KAPI 1: iş kartı]
                 │   boyut orta / büyük
                 ├─► komite ─► mimar: plan + ADR ─► [KAPI 2: teknik plan]
                 ▼
         test-analisti: senaryolar ─► veri-analisti: veri talebi ─► analistlere
                 ▼
         baz çizgisi: mevcut testler yeşil mi
                 ▼
         test-otomasyon: kabul testi, önce kırmızı, kilit
                 ▼
         yazilimci: testler yeşil olana kadar (en fazla 3 tur)
                 ▼
         mimar: inceleme ───────► [KAPI 3: kabul + ders adayları]
                 ▼
         sef: retro.md ─► kabul ettiğin dersler ─► dersler.md ─► sonraki sohbet
```

| Agent | Rol | Yazabildiği yer | Komut çalıştırır mı |
|---|---|---|---|
| `sef` | Aşamaları sıralar, denetler, kapıda durur, retroyu yazar | `docs/ai/isler/<is>/durum.md`, `teslim.md`, `retro.md`; `docs/ai/dersler.md`, `docs/ai/ders-raporu/` | Test komutu, `git status/diff/hash-object` |
| `kesif` | Kodun gerçekte ne yaptığını çıkarır, iş kartı yazar, soruları cevaplar | `is-karti.md`, `proje-haritasi.md`, `docs/ai/bilgi/` | Hayır |
| `komite` | On beş uzman bakışı ve sentez; danışır | `komite-gorusu.md` | Hayır |
| `mimar` | Teknik plan, ADR, kod incelemesi; karar verir | `teknik-plan.md`, `docs/ai/adr/` | Hayır |
| `test-analisti` | Senaryo tablosu | `test-senaryolari.md` | Hayır |
| `veri-analisti` | Analistlere veri talebi; UC4 işinde mutabakat talebi | `veri-talebi.md`, `mutabakat-talebi.md` | Hayır |
| `test-otomasyon` | Kabul testleri | Onaylı test alanı | Evet |
| `yazilimci` | Kod ve SQL | Onaylı yazma alanı | Evet |

## Kapılarda senden beklenen

- **İş kartı:** kabul ölçütleri işin bittiğini gerçekten tanımlıyor mu? Bunlar onayından sonra değişmez ve testlere dönüşür; en çok dikkat isteyen yer burası. Önerilen ek use case'lerden istediklerini seç. Yazma alanını ve test komutunu kontrol et.
- **Teknik plan:** ADR'lerde seçilen ve seçilmeyen seçenek; başka ekipten gereken iş (şema, parametre, yetki).
- **Kabul:** `teslim.md` içindeki ölçüt ↔ test tablosu, diff, mimar hükmü, "doğrulanamayanlar". Kabul et ya da notunla geri gönder. Şef aynı kapıda bu işten çıkan ders adaylarını sorar: her biri için kabul, düzelt ya da at.

Commit ve push her zaman sende; hiçbir agent yapmaz.

## Retro ve dersler

Her sohbet ekibe bir not bırakır. Amaç, aynı takılmanın ikinci kez yaşanmaması.

1. **İş bitince şef `retro.md` yazar** (iş klasöründe): nerede takılındı, sen neyi düzelttin, hangi aşamalar ilk seferde geçti. İş yarıda kalsa da yazar.
2. **Ders adaylarını sana sorar.** En fazla üç tane, her biri kanıtıyla. Kabul, düzelt ya da at dersin; cevap vermediğin aday "bekliyor" kalır.
3. **Kabul ettiğin ders `docs/ai/dersler.md` dosyasına girer.** Commit ettiğinde ekipteki herkes alır.
4. **Sonraki sohbet dersleri okuyarak başlar.** Şef, işe değen dersleri ilgili agent'ın görevine koyar.

Soru sorduğunda da iz kalır: `kesif` cevabı `docs/ai/bilgi/` altına not olarak yazar ve `dizin.md` dosyasına ekler. Aynı şeyi soran ikinci kişi oradan başlar. Not "doğrulanmadı" diye açılır; cevabın doğru olduğunu söylersen "doğrulandı" olur. Not istemiyorsan sorunun sonuna "kaydetme" yaz.

Örnek bir retro:

```markdown
# taksit-erteleme retro

- Tür, boyut: ozellik, kucuk
- Sonuç: 1 kez geri gönderildi, kabul edildi
- Sayılar: aşama 6, kod turu 2, geri verilen aşama 1, kullanıcıya çıkan soru ve durak 1
- Yüklenen dersler: yok

## Nerede takıldık
| Aşama | Ne oldu | Kanıt |
|---|---|---|
| Kod, 1. tur | Tarih biçimi yanlış: test `20261201` bekliyor, kod `2026-12-01` yazdı | `ErtelemeTest.K2_vadeTarihiKayar` kırmızı |

## Kullanıcı neyi düzeltti
| Kapı ya da soru | Değişiklik |
|---|---|
| İş kartı | K3 eklendi: ertelenen taksitte faiz yeniden hesaplanmaz |
| Kabul | Geri gönderildi: log mesajında kart numarası maskelenmeli |

## Ders adayları
| No | Ders | Kapsam | Kanıt | Nereye | Karar |
|---|---|---|---|---|---|
| D1 | Bu projede tarihler `yyyyMMdd` metni olarak tutulur | test, kod | Kod 1. tur, kırmızı test | proje-haritasi.md | kabul |
| D2 | Log mesajına kart numarası yazan her satırda maskeleme yardımcısı kullanılır | kod | Kabul kapısındaki geri gönderme notu | dersler.md | kabul |
```

**Haftada bir ya da on işte bir dersleri gözden geçir.** `sef`'e "dersleri gözden geçir" de (ya da `/ders-bakimi`). Şef bütün retroları okur ve tek rapor çıkarır: birden çok işte tekrar eden takılmalar, eklendiği halde sorunu önlemeyen dersler, yinelenen dersler, bekleyen adaylar ve kit için öneriler. Hiçbir şeyi kendiliğinden değiştirmez; onayladıklarını uygular.

**Kimin onayı.** Dersi sohbeti yapan kişi kabul eder; `dersler.md` değişikliği o kişinin commit'iyle normal kod incelemesinden geçer. Kod bilmeyen biri de ders önerebilir; ekibin kuralına dönüşmeden önce bir yazılımcı ya da mimar bakar.

**Ekibe ulaşması için** `docs/ai/dersler.md`, `docs/ai/bilgi/` ve işlerin `retro.md` dosyaları repoda olmalı. Commit etmediğin not yalnızca sende kalır.

## İşi nasıl anlatırsın

İyi bir istek üç şeyi söyler: nerede, bugün ne oluyor, ne olmalı.

- Hata: "Taksitlendirme endpoint'inde 100,00 TL üç taksite bölününce taksitler toplamı 99,99 TL çıkıyor. Kalan kuruş son taksite eklenmeli."
- Özellik: "Limit sorgulama endpoint'i kapalı kartlar için de limit dönüyor. Kapalı kartta limit 0 dönmeli, yanıta kart durumu eklenmeli."
- Test-veri: "Ekstre kesim endpoint'inin bugünkü davranışı için senaryoları ve test verisi talebini çıkar. Ay sonu ve tatil günlerine özellikle bak."

Log ya da veri yapıştırırken kişisel veriyi önce maskele.

## UC4 dönüşümü

UC4'teki bir SQL job'unu (çoğunlukla bir PL/SQL bloğu) bu projeye, diğer job'larla aynı biçimde yeni bir Spring Batch job'u olarak eklemek için. Dönüşüm as-is'tir: SQL metni yeniden yazılmaz, veritabanında çalışmaya devam eder; Java yalnızca step'leri sıraya koyar. Kuralların tamamı [uc4-donusum.md](uc4-donusum.md) dosyasındadır.

1. Haritada batch job'ların nasıl kaydedildiği ve tetiklendiği yazmıyorsa önce `/repo-tani`.
2. UC4'teki SQL'i olduğu gibi kopyala, `docs/ai/isler/<JOB_ADI>/original.sql` dosyasına yapıştır ve kaydet. Sohbete yapıştırmak da olur; o zaman metni model dosyaya yazar ve senden UC4'teki metinle karşılaştırmanı ister.
3. `sef`'i seç ve `/uc4 <JOB_ADI>` yaz (komut çalışmıyorsa: "`<JOB_ADI>` UC4 job'unu projeye ekle, SQL iş klasöründe").

```
kesif: ifadeler, step'ler, örnek job, dokunma noktaları ─► [KAPI 1: iş kartı]
   ▼
mimar: teknik plan (+ örnek job'dan ayrılırsa ADR) ─────► [KAPI 2: teknik plan]
   ▼
veri-analisti: mutabakat talebi ─► test ortamında eski ve yeni job yan yana
   ▼
test-otomasyon: SQL eşdeğerliği, bind kaynağı, job yapısı; önce kırmızı, kilit
   ▼
yazilimci ─► mimar: inceleme ────────────────────────────► [KAPI 3: kabul]
```

Kapılarda bakılacaklar:

- **İş kartı.** "İfadeler" tablosunda UC4'teki her ifade var mı, step sınırları `COMMIT`'lerle aynı mı. "Onaylı SQL dönüşümleri" tablosu SQL metnindeki farkların tam listesidir: onayından sonra eşdeğerlik testi bundan kurulur ve tabloda olmayan hiçbir fark kabul edilmez. Örnek job doğru seçilmiş mi, dokunma noktaları eksiksiz mi (job kayıt listesi, ayar, çalıştırma betiği …). Bulgular: yutulan hatalar ve `SYSDATE` gibi zamana bağlı yerler.
- **Teknik plan.** Yeni job'un yeri ve dosya listesi; bir step'in ifadelerinin tek oturumda çalışıp tek commit'le bittiğinin nasıl sağlandığı; örnek job'dan ayrılan her kararın ADR'si.
- **Kabul.** SQL metni farkları, dokunma noktaları, test sonucu, mutabakat talebinin durumu.

Bilmen gerekenler:

- Testler SQL metnini ve job yapısını sınar; job'un aynı veriyi ürettiğini sınamaz. Bunu `mutabakat-talebi.md` ile gösterirsin: test ortamında eski ve yeni job aynı gün, aynı parametreyle koşar, çıktıları karşılaştırılır. Mutabakat koşulana kadar teslimde "Oracle'da çalıştırılmadı" yazar.
- IF, LOOP, CURSOR, EXCEPTION içeren bloklardan yalnızca basit koşul ve döngüler step'lere bölünür; diğerleri olduğu gibi tek step'te çalışır ve iş kartında "bölünmedi" diye görünür. `WHEN OTHERS THEN NULL` gibi hatayı yutan bir blok korunur ama bulguların en üstüne yazılır.
- Başka ekiplerin tablolarını okuma kararları (view, ETL, servis) bu işin kapsamında değildir; `kesif` bulgulara yazar, istersen ayrı bir `/komite` sorusu açarsın.
- Denemek için örnek bir job: [ornek/DEMO_LIBRARY_DAILY_SUMMARY.sql](ornek/DEMO_LIBRARY_DAILY_SUMMARY.sql) (uydurma tablolar). Bir deneme dalında `docs/ai/isler/DEMO_LIBRARY_DAILY_SUMMARY/original.sql` olarak kopyalayıp `/uc4 DEMO_LIBRARY_DAILY_SUMMARY` de; iş kartına kadar git ve çıkan ifade tablosunu kontrol et.

## Bir işe ara verip dönmek

Her işin durumu `docs/ai/isler/<is>/durum.md` içindedir. Yeni bir sohbette `sef`'i seç ve "`<is>` işine devam" de; şef dosyayı okur, kaldığı aşamadan sürer. Uzun işlerde her kapıdan sonra yeni sohbet açmak bağlamı temiz tutar.

## Yedek yol: subagent ya da komutlar çalışmıyorsa

- **Subagent kapalıysa:** şef aşamaları ilgili agent'ın kartını okuyarak kendisi yürütür ve bunu `durum.md` içinde not eder. İstersen aşamaları elle de sürebilirsin: seçiciden agent'ı seç, "`<is>` işinde sıradaki aşamanı yap" de. Her agent girdisini iş klasöründen okur.
- **Prompt dosyaları (`/komut`) kapalıysa:** `sef`'i seç, işi düz cümleyle anlat.
- **Custom agent da kapalıysa:** varsayılan agent modunda "`.github/agents/sef.agent.md` dosyasını oku ve o rolle şu işi yürüt: …" de. `.github/copilot-instructions.md` her durumda yüklenir.

## Bu kurulumun garanti etmedikleri

Kovan'da sınırları orkestratör zorlar. Copilot'ta orkestratör yoktur; aynı kurallar talimat ve denetimle tutulur.

| Kovan'da | Burada | Sonuç |
|---|---|---|
| Yazma alanı motor tarafından zorlanır, ihlal geri alınır | Yazma yetkisi olmayan agent'larda araç listesi gerçekten kısıtlıdır; yazabilenlerde alan talimattır, şef `git status` ile denetler | İhlal engellenmez, yakalanır. Kabulde diff'e bak |
| Kabul testi kilitlenir | Şef `git hash-object` özetlerini kaydeder ve her turda karşılaştırır | Değişiklik engellenmez, yakalanır |
| "Önce kırmızı" ve test sonucu motor tarafından koşulur | Şef test komutunu kendisi koşar | Şefin koştuğundan emin ol; `teslim.md` komut çıktısına dayanmalı |
| Her atıf sistemce denetlenir | Şef atıfları açarak örnekler | Kritik atıfı kendin de aç |
| Belge üreten agent'lar salt okunur | Belge üretenler `docs/ai/` altına yazabilsin diye düzenleme aracı açık; komut çalıştıramazlar | Kod dosyasına yazmamaları talimata bağlı |
| Komite kitap metinlerinden beslenir (RAG) | Kitap metinleri yok; uzman kartları ve modelin genel bilgisi | Görüşler daha genel; alıntı ve bölüm atfı beklenmez |
| Kayıtları orkestratör tutar | Retroyu ve ders adaylarını şef yazar | Şef bir modeldir: retroyu atlayabilir ya da eksik yazabilir. Atladıysa "retro yaz" de; adayı kabul etmeden önce kanıtını oku |

Hakem yine testlerdir, karar yine sendedir: bu ikisi değişmedi.

## Sorun giderme

| Belirti | Olası neden | Ne yap |
|---|---|---|
| Agent seçicide agent'lar yok | Özellik kapalı, dosyalar repo kökünde değil ya da sohbet projenin ayrı bir kopyasında (`New worktree`) açılmış | `.github/agents/` yolunu ve eklenti ayarlarını kontrol et; VS Code'da yeni sohbeti `Current folder` ile aç |
| Dosya yazarken "Allow edits to sensitive files?" ya da "outside of your workspace" diye soruyor | Olası neden: sohbet projenin ayrı bir kopyasında ya da başka bir klasörde çalışıyor; VS Code proje kökünde açılmamış olabilir | Sorudaki dosya yoluna bak. Proje klasörünün dışındaysa reddet, VS Code'u proje kökünde aç ve yeni sohbeti `Current folder` ile başlat. İçindeyse ve dosya `docs/ai/` altındaysa izin ver |
| `/komut` çıkmıyor | Prompt dosyaları kapalı | `sef`'i seçip düz cümleyle anlat |
| Şef aşamayı devretmiyor, kendisi yapıyor | Subagent kapalı | Beklenen yedek davranış; `durum.md`'de notu olmalı |
| Agent proje hakkında yanlış varsayım yapıyor | `proje-haritasi.md` eksik ya da eski | `/repo-tani` ile güncelle |
| Aynı hata iki turdur dönüyor | Kabul testi yanlış olabilir ya da iş kartı eksik | Şefin sunduğu "kabul testine geri gönder" seçeneğini değerlendir |
| Test komutu her seferinde onay istiyor | IDE'nin komut onayı | Normal; onaylı test komutu için kalıcı izin verebilirsin |
| Atıflar yanlış satıra gidiyor | Model satırı tahmin etmiş | Aşamayı "atıfları dosyayı açarak doğrula" notuyla geri gönder |
| UC4 işinde eşdeğerlik testi kırmızı ve fark dönüşüm tablosunda yok | Yazılımcı SQL metnini yeniden yazmış ya da biçimlendirmiş | Testi değil kodu düzelttir. Fark gerçekten gerekiyorsa tabloya eklenmesine sen karar verirsin; şef kilidi açar ve testi yeniletir |
| İş bitti ama `retro.md` yok | Şef retroyu atladı ya da sohbet yarıda kesildi | `sef`'i seç, "`<is>` işinin retrosunu yaz" de |
| Aynı ders yeniden aday olarak geliyor | Ders var ama sorunu önlemiyor | `dersler.md` içindeki "Tekrar" sayısına bak; ders bakımında dersi netleştir ya da kit önerisine çevir |
| Agent bir derse uymuyor | Ders görev metnine girmemiş ya da belirsiz | `durum.md` içindeki "Yüklenen dersler" satırına bak; dersi tek cümlelik, uygulanabilir bir kurala çevir |

## Bakım

- Retrolardaki "Kit önerileri"ni ve ders raporunu izle: bir agent aynı hatayı ikinci kez yaptığında kuralı ilgili karta ya da herkes için geçerliyse `.github/copilot-instructions.md` dosyasına ekle. Kural kısa olsun ve nedenini söylesin. Agent'lar kartlarını kendileri değiştirmez; bu senin işin.
- Repoya özgü kalıplar (SQL dosyası adlandırması, hata kodu düzeni, test yardımcıları) `proje-haritasi.md` içinde durur; kartlara kopyalama.
- Uzman kartları `.github/agents/komite.agent.md` içindedir; bir uzmanın bakışını keskinleştirmek ya da yeni uzman eklemek için orayı düzenle.
- `docs/ai/isler/` klasörünün repoya girip girmeyeceğine ekipçe karar verin. Retroların ve ders bakımının ekipçe işe yaraması için en azından `retro.md` dosyaları, `docs/ai/dersler.md` ve `docs/ai/bilgi/` repoda olmalı. ADR'ler (`docs/ai/adr/`) kalıcı karar kaydıdır, onlar da kalır.
