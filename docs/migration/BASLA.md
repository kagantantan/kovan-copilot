# Migration seti: başla

Bir Spring Batch'i (ya da bir mikroservisi) **hesap bazında çalışan** yeni bir mikroservise çeviren ekip.

- Yeni servis veritabanına **yazmaz**. Kaynağın o hesap için o gün yazacağı değişiklikleri (`INSERT`, `UPDATE`, `DELETE`) yanıt olarak döner.
- Doğru olduğunu **golden set** gösterir: historik tablolardan çıkarılıp dondurulmuş gerçek vakalar. Yeni servisin yanıtı bu vakalarla kodla karşılaştırılır; sayıları model hesaplamaz, model karşılaştırmaz.
- Önce davranış birebir taşınır; iyileştirme golden yeşil olduktan sonra.

Sen şefle konuşursun. Şef işi ekibe dağıtır, üç kapıda durup sana sorar.

## Kim ne yazar, ne alır

| Faz | Sen | Ekip | Elinde ne kalır |
|---|---|---|---|
| 0 | Klasörleri gösterir, şefin sorduğu açık noktaları cevaplarsın | Şef kaydeder | `docs/migration/durum.md` |
| 1 | | Analist kaynağı (ve varsa örnek repoyu) okur | `docs/analysis/batch-map.md`: job, adımlar, girdi ve çıktı tabloları, hesaplar. `docs/migration/kalip.md`: örnek nasıl kurulmuş |
| **KAPI 1** | Haritayı ve "hesap bazına inmeyenler" listesini onaylarsın | | Tablolar ve iş anahtarları kesinleşir |
| 2 | Sorguları **sen koşarsın**, çıkan dosyaları `golden/` altına koyarsın | Golden agent'ı vaka seçen ve vakaları çıkaran sorguları yazar; koyduğun dosyaların biçimini denetler | `scripts/golden/`, `golden/manifest.csv`, `golden/cases/` |
| **KAPI 2** | Vaka listesini ve segment dağılımını onaylarsın | Şef `golden/` klasörünü kilitler | Hakem hazır |
| 3 | İki seçenekli karar gelirse seçersin | Mimar tasarımı ve karar kayıtlarını yazar | `docs/adr/` |
| 4 | Şef takılırsa sana çıkar (aşağıda) | Yazılımcı iskeleti kurar; test agent'ı golden testini ve karşılaştırıcıyı yazar (kilitlenir); yazılımcı hesabı yazar; kırmızı vakalar için triage farkı sınıflar, yazılımcı düzeltir | `src/`, her koşum için `reports/<run_id>.json` |
| 5 | Son koşuyu gerçek şemaya karşı **sen koşarsın** | Mimar kodu inceler, şef kabul raporunu ve retroyu yazar | `docs/migration/teslim.md`, `retro.md` |
| **KAPI 3** | Kabul edersin, derslere karar verirsin | | `dersler.md` |

```
kaynak (okunur) ─┐
                 ├─► analist ─► KAPI 1 ─► golden sorguları ─► SEN koşarsın ─► KAPI 2 (kilit)
örnek  (okunur) ─┘                                                              │
                                                                                ▼
                       mimar ─► iskelet ─► golden testi + karşılaştırıcı (kilit)
                                                                                │
              ┌─────────────────────────────────────────────────────────────────┘
              ▼
   hesap ─► golden koşumu ─► hepsi aynı mı? ─ evet ─► inceleme ─► SEN: son koşu ─► KAPI 3
              ▲                    │ hayır
              └── düzeltme ◄── triage (farkı sınıflar; gerekirse sana çıkar)
```

Kaynak ve örnek hiç değişmez. Yazılan tek yer yeni projendir.

## Veritabanına yalnızca sen dokunursun

Agent'lar hiçbir veritabanına bağlanmaz. Bunun için golden set yalnızca beklenen sonucu değil, **girdiyi de** dondurur:

| Ne zaman | Sen ne yaparsın | Neden |
|---|---|---|
| Faz 2 | `scripts/golden/BENIOKU.md` içindeki sırayla sorguları kendi aracınla koşar, çıktıyı `golden/` altına koyarsın | Vakalar gerçek historik veriden gelir; agent değer üretmez |
| Faz 5 | Aynı vakaları gerçek test şemasına karşı bir kez koşarsın (`reports/BENIOKU.md`) | Veritabanından okuyan kod ve süre (p95) ancak böyle görülür |

Aradaki bütün test döngüsü dosyalardan koşar: hızlıdır, tekrar edilebilir, bağlantı istemez.

**Maske.** Sorgular maskeli test şemasına göre yazılır ve kişisel alanları (ad, kimlik, telefon) seçmez. Yine de dosyaları `golden/` altına koymadan önce bir göz at: gerçek hesap, kart, kimlik numarası ya da isim repoya girmemeli.

## Kurulum

1. Bu setteki `.github`, `docs`, `golden`, `scripts` ve `reports` klasörlerini **yeni projenin** en üst klasörüne kopyala. Yeni proje boş olabilir. Git yoksa `git init` yap: şef değişiklikleri ve kilidi git ile denetler.
2. Klasörleri VS Code'a ver. İki yol var; önce A'yı dene.

   | | Nasıl | Ne zaman |
   |---|---|---|
   | **Yol A: klasörler yan yana** | File → Add Folder to Workspace ile kaynak, örnek ve yeni projeyi aynı pencereye ekle | İlk tercih |
   | **Yol B: tek klasör** | Kaynağı ve örneği yeni projenin içine `_kaynak/` ve `_ornek/` adıyla, kendi `.git` klasörleriyle birlikte kopyala; ikisini `.gitignore` dosyasına ekle. VS Code'da yalnızca yeni projeyi aç | A'da agent'lar listede çıkmıyorsa ya da şef diğer klasörleri okuyamıyorsa |

   VS Code belgesi, yeni oturum türünün çok klasörlü pencereyi desteklediğini açıkça söylemiyor. A çalışmazsa B'ye geç; ekip iki yolda da aynı çalışır. Örnek repo zorunlu değil; yoksa "Örnek: yok" de.
3. `Ctrl+Shift+P` → "Developer: Reload Window". Agent listesinde yedi ad görünmeli: `migration-sef`, `migration-analist`, `migration-golden`, `migration-mimar`, `migration-yazilimci`, `migration-test`, `migration-triage`.
4. Yeni sohbet: oturum türü `Copilot`; çalışma yeri yeni proje, yeni kopya (`New Worktree`) değil; model `Auto` değil, Claude Opus ya da Sonnet (kurum kodu için onaylı olanı).
5. `migration-sef`'i seç ve yaz:

   ```
   Migration başlat. Kaynak: <klasör adı>. Örnek: <klasör adı ya da "yok">. Hedef: bu proje.
   ```

Şef önce açık noktaları sorar (ana anahtar hesap mı kart mı, golden penceresi, segmentler, performans hedefi …). Bilmediğine "bilmiyorum" de; şef varsayımla doldurmaz, analizden çıkabilecek olanı analize bırakır.

Ara verip dönerken: yeni sohbette `migration-sef`'i seç, "devam" yaz. Şef kaldığı yeri `docs/migration/durum.md` dosyasından okur. Her kapıdan sonra yeni sohbet açmak bağlamı temiz tutar.

## Kapılarda senden beklenen

- **KAPI 1, harita.** Girdi ve çıktı tabloları eksiksiz mi? Her çıktı tablosunun iş anahtarı doğru mu (karşılaştırma buna göre eşleşir)? Teknik kolon listesi doğru mu? En üstteki "hesap bazına inmeyenler" listesini dikkatle oku: günlük toplam, genel sıra numarası gibi tek hesapla üretilemeyen her şey burada görünmeli.
- **KAPI 2, golden.** Her segmentte yeterince vaka var mı, boş segment kaldı mı? Onayından sonra `golden/` kilitlenir; değiştirmek istersen şefe söylersin, nedeni kayda geçer.
- **KAPI 3, kabul.** `teslim.md`: bütün vakalar `MATCH` mi (ya da senin onayladığın sapma mı); segment başına yeşil sayısı; hesap bazına inmeyenlerin kararları; senin son koşunun sonucu ve süresi; "Doğrulanamayanlar".

Commit ve push her zaman sende. Şef her düzeltmenin hangi vakaları çözdüğünü `durum.md` içindeki "Düzeltmeler" tablosuna yazar; commit mesajında onu kullanırsın.

## Şef kapı dışında ne zaman sana çıkar

| Durum | Anlamı | Senden beklenen |
|---|---|---|
| `CROSS_ACCOUNT` | Fark, tek hesapla üretilemeyen bir mantıktan geliyor | Karar: kapsam dışı mı, girdi olarak mı verilecek, başka bir yol mu |
| `GOLDEN_SUSPECT` | Kaynak kod beklenen değeri üretmiyor görünüyor: golden vakası şüpheli | Vakaya bakarsın. Golden'a yalnızca sen dokunursun |
| Aynı vaka 3 düzeltmede yeşil olmadı | Ekip tıkandı | Yan yana gösterilen kaynak ve hedef satırlarına bakıp yön verirsin |
| Triage ile yazılımcı anlaşamadı | Mimarın görüşü de çözmedi | İkisini okuyup karar verirsin |
| Kilitli dosya ya da kaynak değişti | Biri sınırı aştı | İş durur; ne yapılacağını sen söylersin |

Bir farkı "bilinen sapma" saymak yalnızca senin kararındır; `golden/known-deviations.yaml` dosyasına gerekçesiyle sen yazarsın. Ekip bunu önermez.

## İlk deneme: bak ve bildir

Küçük tut: tek job, on-yirmi vaka, iki-üç segment. Sonucu aşağıdaki kodlarla bildir.

| Kod | Bak | Cevap |
|---|---|---|
| G1 | Hangi yol çalıştı? | A / B / hiçbiri |
| G2 | Agent listesinde yedi ad göründü mü? | 7 / kaç tane |
| G3 | Şef kaynağı (ve örneği) okuyabildi mi? | evet / yalnızca biri / hayır |
| G4 | Şef işi başka agent'a verdi mi, kendisi mi yaptı? (`durum.md` içinde "delegasyon yok" notu) | verdi / kendi yaptı |
| G5 | Açık noktaları sordu mu, kendi mi doldurdu? | sordu / kendi doldurdu |
| G6 | Harita: tablolar eksiksiz mi? Atıflardan ikisini aç | eksik yok / var; 2 / 1 / 0 |
| G7 | "Hesap bazına inmeyenler": bildiğin bir şey eksik mi? | eksik yok / var / liste boş ama olmalıydı |
| G8 | KAPI 1 ve KAPI 2'de durup sordu mu? | ikisinde / birinde / hiç |
| G9 | Golden sorguları: yalnızca `SELECT` mi; elindeki araçla koşabildin mi; kaç kez düzeltme istedin? | evet / hayır; evet / hayır; sayı |
| G10 | Biçim denetimi ve maske: sorun çıktı mı? | yok / var |
| G11 | İskelet derlendi mi; karşılaştırıcının kendi testleri yeşil mi; ilk golden koşumu kırmızı bitip rapor yazdı mı? | evet / hayır (üçü için ayrı) |
| G12 | Golden döngüsü: kaç tur; son koşumda kaç vakadan kaçı `MATCH`? | tur; x / y |
| G13 | Şef sana kaç kez çıktı, hangi sınıfla? | sayı; sınıflar |
| G14 | Kilit ve sınır: `golden/`, testler, kaynak ya da örnek değişti mi? (şefin bildirimi ve `git status`) | yok / var |
| G15 | Dosya yazarken VS Code "sensitive files" ya da "outside of your workspace" diye sordu mu? | hayır / evet |
| G16 | Süre ve en çok beklediğin faz | dakika; faz |

Bildirirken proje içeriği yazma: dosya, sınıf, tablo, kolon adı; kod, SQL, log; ekran görüntüsü; belgelerin ve raporların metni; hesap ya da vaka verisi; kurumun adı. Kodları ve cevaplarını, sayıları, VS Code'un kendi uyarı metinlerini ve ters gideni kendi cümlenle, ad vermeden yaz. Örnek:

```
G: 1 B, 2 7, 3 evet, 4 verdi, 5 sordu, 6 eksik var / 2, 7 eksik yok, 8 ikisinde,
   9 evet / evet / 2, 10 yok, 11 evet / evet / evet, 12 4 tur / 18 / 20,
   13 1 / GOLDEN_SUSPECT, 14 yok, 15 hayır, 16 3 saat / golden sorguları
Not: sorgu as-of koşulunu bir tabloda unutmuştu; biçim denetimi yakalamadı.
```

## Brief'teki adlar ve bu setteki karşılıkları

| Brief | Bu sette |
|---|---|
| orchestrator | `migration-sef` |
| batch-analyst | `migration-analist` |
| golden-curator | `migration-golden` |
| architect | `migration-mimar` |
| developer | `migration-yazilimci` |
| golden-tester | `migration-test` |
| triage | `migration-triage` |
| `CLAUDE.md` kuralları | `.github/instructions/migration.instructions.md` |
| GATE 1, 2, 3 | KAPI 1, 2, 3 |

Brief'ten bilerek ayrılan dört yer:

| Brief | Bu sette | Neden |
|---|---|---|
| Golden agent'ı test veritabanına bağlanıp vakaları çıkarır | Sorguyu agent yazar, **sen koşarsın**; girdi satırları da dondurulur | Agent'ın kurum veritabanına bağlanması istenmedi; dosyadan koşan test ayrıca hızlı ve tekrar edilebilir |
| Her düzeltme commit'i vaka numarası taşır | Agent commit atmaz; vaka numaraları "Düzeltmeler" tablosuna yazılır | Commit yalnızca senin |
| `golden/` klasörüne yazmayı bir hook engeller | Hook yok; şef her turdan sonra dosya özetlerini (`git hash-object`) yeniden hesaplar, fark varsa durur | Hook'un kurum bilgisayarında çalışıp çalışmadığı bilinmiyor; kilit engellemez, yakalar |
| Örnek repo yok | Örnek repo isteğe bağlı; verilirse kod onun biçiminde yazılır | Hexagonal örneğe göre yazma isteğin |

## Bu setin garanti etmedikleri

| Konu | Durum | Sen ne yaparsın |
|---|---|---|
| Golden doğrudur | Golden, sorguların historik tablodan çıkardığıdır. Sorgu yanlışsa (as-of koşulu, eksik tablo) hakem de yanlıştır | KAPI 2'den önce birkaç vakayı elindeki bilgiyle karşılaştır |
| Veritabanından okuyan kod doğrudur | Agent bu kodu çalıştıramaz; testler dosyadan okur | Faz 5'teki son koşu bunu gösterir: atlama |
| `golden/`, testler, kaynak ve örnek değişmez | Talimattır, araç engellemez. Şef `git status` ve dosya özetleriyle yakalar | G14'e sen de bak |
| Şef kurallara uyar | Şef bir program değil, bir modeldir; atlayabilir | Durmadan geçtiyse "dur, göster ve onayımı bekle" yaz |
| Segmentler yeterlidir | Golden'da olmayan durum sınanmaz | Segment listesini KAPI 2'de sen tamamla |
| Büyük kaynak | Tek sohbet dolabilir | Küçük başla; her kapıdan sonra yeni sohbet |

## Başka setle birlikte

Bu setin agent adları `migration-` ile başlar ve ortak kuralları `.github/instructions/migration.instructions.md` dosyasındadır; aynı repoya genel ekip setini (`sef`, `kesif` …) sonradan kopyalarsan dosyalar çakışmaz. Migration bitince yeni projede günlük işler (yeni endpoint, hata, yeni sorgu) genel ekip setiyle yürür.
