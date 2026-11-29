# Copilot orkestrası: kullanım

Kovan'ın yalın akışının ve mimari komitenin GitHub Copilot'a taşınmış hali. İşi sen iş diliyle anlatırsın; şef onu aşamalara böler, her aşamayı sınırı belli bir agent yürütür, karar anlarında sana gelir.

Copilot'u ilk kez kullanıyorsan önce [ILK-GUN.md](ILK-GUN.md) dosyasını izle: kurulum, sohbeti açma, agent seçme, adım adım.

## Kurulum

1. Bu klasördeki `.github/` ve `docs/ai/` klasörlerini çalışacağın reponun köküne kopyala. Repoda zaten `.github/copilot-instructions.md` varsa üzerine yazma; iki dosyayı birleştir.
2. IDE'de Copilot Chat'i aç, agent seçicide `sef`, `kesif`, `komite`, `mimar` ve diğerlerinin göründüğünü kontrol et. JetBrains'te: Copilot Chat panelinde ayarlar simgesi → Customizations.
3. Görünmüyorsa: custom agent, prompt dosyası ve subagent özellikleri IDE eklentisinde önizleme olabilir; eklenti ayarlarından açılmaları gerekebilir. Kurum politikası kapatmışsa "Yedek yol" bölümüne bak.
4. İlk komut: `/repo-tani` (komut çalışmıyorsa `kesif`'i seç ve "`.github/prompts/repo-tani.prompt.md` dosyasındaki görevi yap" yaz). Çıkan `docs/ai/proje-haritasi.md` dosyasını oku, yanlışları düzelt, "Belirsizler"i cevapla. Bütün agent'lar bu dosyaya dayanır; on dakikanı buraya ver.
5. Deneme: `/soru` ile iyi bildiğin bir akışı sor. Atıflar doğru yere gidiyorsa kurulum tamam.

## Komutlar

| Komut | Ne zaman | Sonuç |
|---|---|---|
| `/repo-tani` | Başlarken, sonra yapı değiştikçe | `docs/ai/proje-haritasi.md` |
| `/soru <soru>` | "Bu nasıl çalışıyor, nerede, neden" | Atıflı cevap; dosya değişmez |
| `/hata <belirti>` | Bugünkü davranış yanlış | Kök neden, hatayı yeniden üreten test, düzeltme |
| `/ozellik <ihtiyaç>` | Bir endpoint'in arkasına yeni use case | İş kartı, (plan), senaryolar, veri talebi, test, kod |
| `/test-veri <endpoint>` | Kod değişmeyecek; senaryo ve veri lazım | Senaryo tablosu, analistlere veri talebi |
| `/komite <soru>` | Mimari fikir almak | Uzman bakışları ve sentez |
| `/java25 <kapsam>` | Sürüm geçişi planı | Envanter, geçiş planı, ADR'ler |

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
         mimar: inceleme ───────► [KAPI 3: kabul]
```

| Agent | Rol | Yazabildiği yer | Komut çalıştırır mı |
|---|---|---|---|
| `sef` | Aşamaları sıralar, denetler, kapıda durur | `docs/ai/isler/<is>/durum.md`, `teslim.md` | Test komutu, `git status/diff/hash-object` |
| `kesif` | Kodun gerçekte ne yaptığını çıkarır, iş kartı yazar | `is-karti.md`, `proje-haritasi.md` | Hayır |
| `komite` | On beş uzman bakışı ve sentez; danışır | `komite-gorusu.md` | Hayır |
| `mimar` | Teknik plan, ADR, kod incelemesi; karar verir | `teknik-plan.md`, `docs/ai/adr/` | Hayır |
| `test-analisti` | Senaryo tablosu | `test-senaryolari.md` | Hayır |
| `veri-analisti` | Analistlere veri talebi | `veri-talebi.md` | Hayır |
| `test-otomasyon` | Kabul testleri | Onaylı test alanı | Evet |
| `yazilimci` | Kod ve SQL | Onaylı yazma alanı | Evet |

## Kapılarda senden beklenen

- **İş kartı:** kabul ölçütleri işin bittiğini gerçekten tanımlıyor mu? Bunlar onayından sonra değişmez ve testlere dönüşür; en çok dikkat isteyen yer burası. Önerilen ek use case'lerden istediklerini seç. Yazma alanını ve test komutunu kontrol et.
- **Teknik plan:** ADR'lerde seçilen ve seçilmeyen seçenek; başka ekipten gereken iş (şema, parametre, yetki).
- **Kabul:** `teslim.md` içindeki ölçüt ↔ test tablosu, diff, mimar hükmü, "doğrulanamayanlar". Kabul et ya da notunla geri gönder.

Commit ve push her zaman sende; hiçbir agent yapmaz.

## İşi nasıl anlatırsın

İyi bir istek üç şeyi söyler: nerede, bugün ne oluyor, ne olmalı.

- Hata: "Taksitlendirme endpoint'inde 100,00 TL üç taksite bölününce taksitler toplamı 99,99 TL çıkıyor. Kalan kuruş son taksite eklenmeli."
- Özellik: "Limit sorgulama endpoint'i kapalı kartlar için de limit dönüyor. Kapalı kartta limit 0 dönmeli, yanıta kart durumu eklenmeli."
- Test-veri: "Ekstre kesim endpoint'inin bugünkü davranışı için senaryoları ve test verisi talebini çıkar. Ay sonu ve tatil günlerine özellikle bak."

Log ya da veri yapıştırırken kişisel veriyi önce maskele.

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

Hakem yine testlerdir, karar yine sendedir: bu ikisi değişmedi.

## Sorun giderme

| Belirti | Olası neden | Ne yap |
|---|---|---|
| Agent seçicide agent'lar yok | Özellik kapalı ya da dosyalar repo kökünde değil | `.github/agents/` yolunu ve eklenti ayarlarını kontrol et |
| `/komut` çıkmıyor | Prompt dosyaları kapalı | `sef`'i seçip düz cümleyle anlat |
| Şef aşamayı devretmiyor, kendisi yapıyor | Subagent kapalı | Beklenen yedek davranış; `durum.md`'de notu olmalı |
| Agent proje hakkında yanlış varsayım yapıyor | `proje-haritasi.md` eksik ya da eski | `/repo-tani` ile güncelle |
| Aynı hata iki turdur dönüyor | Kabul testi yanlış olabilir ya da iş kartı eksik | Şefin sunduğu "kabul testine geri gönder" seçeneğini değerlendir |
| Test komutu her seferinde onay istiyor | IDE'nin komut onayı | Normal; onaylı test komutu için kalıcı izin verebilirsin |
| Atıflar yanlış satıra gidiyor | Model satırı tahmin etmiş | Aşamayı "atıfları dosyayı açarak doğrula" notuyla geri gönder |

## Bakım

- Bir agent aynı hatayı ikinci kez yaptığında kuralı ilgili karta ya da herkes için geçerliyse `.github/copilot-instructions.md` dosyasına ekle. Kural kısa olsun ve nedenini söylesin.
- Repoya özgü kalıplar (SQL dosyası adlandırması, hata kodu düzeni, test yardımcıları) `proje-haritasi.md` içinde durur; kartlara kopyalama.
- Uzman kartları `.github/agents/komite.agent.md` içindedir; bir uzmanın bakışını keskinleştirmek ya da yeni uzman eklemek için orayı düzenle.
- `docs/ai/isler/` klasörünün repoya girip girmeyeceğine ekipçe karar verin. Girmeyecekse `.gitignore`'a ekle; ADR'ler (`docs/ai/adr/`) kalıcı karar kaydıdır, repoda kalması anlamlıdır.
