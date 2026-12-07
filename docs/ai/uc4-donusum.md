# UC4 dönüşümü

UC4 (Automic) job'unun SQL'ini (çoğunlukla bir PL/SQL anonim bloğu: `DECLARE … BEGIN … END;`) bu repodaki Spring Batch projesine, projedeki diğer job'larla aynı biçimde yeni bir job olarak eklemenin kuralları. Şef bu işi `uc4` türüyle yürütür; `kesif`, `mimar`, `veri-analisti`, `test-otomasyon` ve `yazilimci` bu işte bu dosyayı okur. Şef, aşamaya değen bölümü görev metnine koyar.

Ortak kurallar (`.github/copilot-instructions.md`) burada da geçerlidir. Bu dosya onlarla çelişirse ortak kural geçerlidir; tek istisna aşağıda "Job'un kendi DDL'i" maddesidir.

## Neden bu kadar katı

Dönüşüm **as-is**'tir: yeni job'un veritabanında bıraktığı sonuç, UC4 job'unun bıraktığıyla aynı olmalı. Bu job'lar risk ve finans tablolarını yükler; dönüşümün doğru olduğu, iki job'un çıktısı karşılaştırılarak kanıtlanır. Sorgular yüzlerce satırdır: değişen bir join koşulu ya da düşen bir kolon kod incelemesinde görünmez, haftalar sonra raporda ortaya çıkar. Bu yüzden SQL metni yeniden yazılacak bir şey değil, olduğu gibi taşınacak bir şeydir. İyileştirme fikirleri değerlidir; yeri kod değil, iş kartındaki bulgulardır.

## Asıl kaynak: `original.sql`

- UC4'teki metin `docs/ai/isler/<is>/original.sql` dosyasında durur. Kullanıcı koyar; hiçbir agent değiştirmez. Şef işin başında dosyayı kilit tablosuna yazar.
- Atıflar bu dosyanın satırlarına verilir: `original.sql:40-398`.
- Kullanıcı SQL'i sohbete yapıştırdıysa şef metni bu dosyaya yazar ve iş kartı kapısında kullanıcıdan satır sayısını, ilk ve son satırı UC4'teki metinle karşılaştırmasını ister. Model eliyle kopyalanan metin doğrulanmadan işe devam edilmez.
- Dosyada eksik ya da kesilmiş görünen yer (kapanmayan blok, yarım ifade) varsa iş durur ve sorulur.

## Temel ilke: SQL veritabanında kalır

- `INSERT … SELECT`, `MERGE`, `UPDATE`, `DELETE` tek ifade olarak kalır ve Oracle'da çalışır. Satırları Java'ya çekip reader / processor / writer ile işleme. Bu ifadeler çoğunlukla paralel ve direct-path çalışır (`/*+ APPEND PARALLEL(16) */`); satır satır işleme aynı işi saatlerce uzatır.
- SQL metni SQL dosyasına karakteri karakterine kopyalanır. İzin verilen tek değişiklik, aşağıda "Değişkenler" bölümündeki bind dönüşümleridir; her biri iş kartında listelenir ve kullanıcı onaylar.
- Yeniden biçimlendirme, alias değiştirme, hint ekleme ya da çıkarma, `SELECT *` açma, "gereksiz" görünen koşulu silme, hata gibi görünen yeri düzeltme: hiçbiri yapılmaz. Şüpheli her nokta iş kartında `ŞÜPHE:` olarak yazılır.
- Chunk tabanlı step yalnızca kullanıcı açıkça isterse yazılır; o durumda ayrı bir ADR'dir.
- **Job'un kendi DDL'i.** Job'un içindeki `TRUNCATE` ve `ALTER SESSION` job davranışıdır, şema değişikliği sayılmaz; olduğu gibi taşınır. `CREATE`, `ALTER TABLE`, `DROP`, `GRANT` görürsen dur ve sor.

## Projenin biçimi: örnek job

"Aynı biçimde" demek, yeni job'u okuyan birinin onu projedeki diğer job'lardan ayıramaması demektir.

- **Örnek job.** Projede yeni job'a en çok benzeyen mevcut job'u seç (aynı veri kaynağı, set tabanlı SQL, tasklet). Paket yapısı, sınıf adları ve son ekleri, config yazımı, SQL dosyalarının yeri ve nasıl yüklendiği, DataSource seçimi (`@Qualifier`), ayarların yeri, loglama, testler: hepsinde örnek job'u izle.
- **Dokunma noktaları.** Örnek job'un adını (job adı, bean adı, sınıf adı, SQL klasörü, ayar anahtarı) bütün repoda ara. Geçtiği her yer yeni job için bir dokunma noktasıdır: job kayıt listesi, enum ya da sabit, `application.yml` / properties, çalıştırma betiği, UC4'ün çağırdığı komut, test, doküman. Bir dokunma noktasının atlanması, derlenen ama çalışmayan bir job demektir.
- **Hazır yardımcılar.** Projede SQL dosyası çalıştıran bir tasklet, temel sınıf ya da yardımcı varsa onu kullan; yenisini yazma. Yeni bağımlılık ekleme.
- **Çakışma.** Örnek job'un kalıbı bu dosyadaki bir kurala uymuyorsa (en sık: "Bağlantı ve oturum") sessizce birini seçme. `mimar` iki seçenekli bir ADR yazar, plan kapısında kullanıcı seçer.
- Projede örnek alınacak job yoksa bunu iş kartında söyle; `mimar` yapıyı ADR ile önerir.

## Step sınırları

- Her `COMMIT` bir step'i kapatır. İki `COMMIT` arasındaki ifadeler tek step'tir ve sırayla çalışır.
- En baştaki, DML'den önce gelen değişken atamaları ilk step'te toplanır (örnek job'da parametre hazırlama adımı nasıl adlandırılıyorsa öyle).
- `TRUNCATE` DDL'dir ve kendiliğinden commit eder. `DELETE`'e çevirme.
- Son `COMMIT`'ten sonra ifade kalıyorsa onları son step'e koy, step sonunda commit et ve iş kartına `ŞÜPHE:` olarak yaz: orijinalde açık `COMMIT` yok.
- Step adı projedeki adlandırmayı izler; yoksa fiil + hedef tablo: `truncateStgLibraryDailySummaryStep`, `loadStgLibraryDailySummaryStep`.
- Akış düzdür: `start → next → next`. Bir step hata alırsa job FAILED olur ve sonraki step'ler çalışmaz; önceki step'lerin commit ettiği veri yerinde kalır. PL/SQL bloğunun davranışı da budur.

## Bağlantı ve oturum

Dönüşümün en kolay yanlış yapılan yeri burasıdır.

Bir step'in bütün ifadeleri **tek bir Oracle oturumunda** çalışmalı ve step sonunda bir kez commit edilmeli. Sebebi: `ALTER SESSION ENABLE PARALLEL DML` ve benzeri ayarlar, global temporary table içeriği ve paket değişkenleri oturuma aittir. Ayar bir bağlantıda açılıp `INSERT` havuzdan gelen başka bir bağlantıda çalışırsa hata vermez; sessizce seri çalışır ve job saatlerce sürer.

- Bağlantıyı iş verisi DataSource'undan al, `autoCommit`'i kapat, bütün ifadeleri o bağlantıda çalıştır, sonunda `commit`, hatada `rollback` yap.
- Step'in transaction manager'ı çoğu projede batch metadata veritabanınınkidir; iş verisi ifadelerinin onun üzerinden commit edileceğini varsayma. Projede bunu çözen bir kalıp varsa (ör. iş verisi için ayrı transaction manager) onu kullan ve atıfla göster.
- Paralel DML açıldıysa (ister `ALTER SESSION ENABLE PARALLEL DML` ile, ister bunu yapan bir paket prosedürüyle, ör. `…PKG_MAINT.ENABLE_PARALLEL_DML`), açan çağrı ile DML aynı bağlantıda çalışır ve commit'ten sonra `finally` içinde `ALTER SESSION DISABLE PARALLEL DML` çalıştırılır: bağlantı havuza döner ve ayar bir sonraki kullanıcıya taşınır.
- Batch metadata ile iş verisi ayrı DataSource'lardır. XA / dağıtık transaction kurma.

Projede eşdeğer bir yardımcı yoksa tasklet iskeleti (Java 8 söz dizimi; Batch 4 ve 5'te aynıdır):

```java
public RepeatStatus execute(StepContribution contribution, ChunkContext chunkContext) throws Exception {
    Connection con = dataSource.getConnection();          // iş verisi DataSource'u
    boolean parallelDml = false;
    try {
        con.setAutoCommit(false);
        // suppressClose=true: template bağlantıyı kapatmaz, hepsi aynı oturumda çalışır
        NamedParameterJdbcTemplate jdbc =
                new NamedParameterJdbcTemplate(new SingleConnectionDataSource(con, true));

        jdbc.getJdbcOperations().execute("ALTER SESSION ENABLE PARALLEL DML");
        parallelDml = true;
        int rows = jdbc.update(sql, params);              // sql: projenin SQL yükleme mekanizmasıyla okunur

        con.commit();
        contribution.incrementWriteCount(rows);
        return RepeatStatus.FINISHED;
    } catch (Exception e) {
        con.rollback();
        throw e;
    } finally {
        if (parallelDml) {
            try (Statement st = con.createStatement()) {
                st.execute("ALTER SESSION DISABLE PARALLEL DML");
            } catch (SQLException e) {
                log.warn("Paralel DML kapatılamadı", e);
            }
        }
        con.setAutoCommit(true);
        con.close();
    }
}
```

`NamedParameterJdbcTemplate` liste parametresini (`IN (:LISTE)`) eleman sayısı kadar `?` olarak açar; bind'ları elle `?`'ye çevirme.

## Değişkenler

PL/SQL değişkenleri SQL içinde aynı adla, büyük harfle adlandırılmış bind olur: `L_RUN_DATE → :L_RUN_DATE`.

| PL/SQL'de | Spring Batch'te |
|---|---|
| Sabit atama: `L_SRC := 'WEB';` | Ayar (projenin ayar düzeninde), varsayılanı aynı sabit |
| Hesaplanan: `L_RUN := PKG.GET_RUN_DATE(…);` | İlk step'te `SELECT <ifade> FROM DUAL` çalışır, sonuç job'un execution context'ine yazılır |
| `SELECT … INTO L_X FROM …` | Bulunduğu sıradaki step'te sorgu çalışır, sonuç execution context'e yazılır |
| Liste: `L_LIST sys.odcivarchar2list := sys.odcivarchar2list('A','B');` | Ayarda virgülle ayrılmış liste |

- **DATE tipli değişkenleri `CAST(:AD AS DATE)` olarak bağla.** JDBC tarihi `TIMESTAMP` olarak gönderir; Oracle DATE kolonunu TIMESTAMP'e çevirerek karşılaştırır, index ve partition eleme devre dışı kalabilir. CAST bunu önler ve sonucu değiştirmez.
- **Liste kullanımı:** `( SELECT column_value FROM TABLE(L_LIST) )` alt sorgusu `(:L_LIST)` olur. Liste 1000 elemandan uzunsa Oracle `IN` sınırına takılır; dur ve sor.
- **Yeniden çalıştırma:** hesaplanan bir değişkenle aynı adda job parametresi verilmişse hesaplama yapılmaz, parametre kullanılır (geçmiş tarihli çalıştırma: `L_RUN_DATE=20261128`). Projedeki job'ların parametre geleneği farklıysa onu izle; bu davranışı "Önerilen ek use case'ler"e yaz, ölçüt yapmaya kullanıcı karar verir.
- **Yalnızca `DECLARE`'de tanımlı adları değiştir.** Aynı ad bir kolon adı da olabilir: önünde alias varsa (`T.L_RUN_DATE`), string sabitinin ya da yorumun içindeyse dokunma.
- `%ROWTYPE`, record ve cursor tipindeki değişkenler bind'a çevrilemez; bunları "Kontrol akışı" kurallarıyla ele al.

Her dönüşüm iş kartındaki "Onaylı SQL dönüşümleri" tablosuna girer; tabloda olmayan hiçbir fark kabul edilmez.

## Prosedür ve fonksiyon çağrıları

- SQL içindeki fonksiyon çağrıları olduğu gibi kalır.
- Tek başına çağrılan prosedür, bulunduğu sıradaki step'te `BEGIN PKG.PROC(:A, :B); END;` olarak çağrılır. İçini Java'ya çevirme, SQL'ini açıp kopyalama.
- OUT parametresi sonradan kullanılıyorsa sonucu execution context'e yaz.
- Prosedürün kaynağı repoda varsa oku ve iş kartına yaz: hangi tablolara dokunuyor, içinde `COMMIT` ya da `ROLLBACK` var mı (varsa step'in transaction sınırı değişir), başka hangi rutinleri çağırıyor. Görmediysen `BİLMİYORUM: kaynak görülmedi` yaz; içeriğini adından tahmin etme.
- `DBMS_OUTPUT.PUT_LINE` log satırına çevrilir. `DBMS_STATS` gibi çağrılar olduğu gibi kalır.

## Kontrol akışı (IF, LOOP, CURSOR, EXCEPTION)

Tercih sırasıyla:

1. **Bir ifadenin çalışıp çalışmayacağına karar veren koşul** (`IF L_COUNT > 0 THEN INSERT … END IF;`): koşulu Java'da değerlendir (tasklet içinde ya da `JobExecutionDecider` ile). SQL değişmez.
2. **Sabit bir liste ya da tarih aralığı üzerinde aynı set tabanlı ifadeyi çalıştıran döngü:** tasklet içinde Java döngüsü, her turda bind değişir. `COMMIT`'in döngünün içinde mi dışında mı olduğunu koru.
3. **Bunların dışındaki her şey** (satır satır DML yapan cursor döngüsü, `BULK COLLECT` / `FORALL`, `EXECUTE IMMEDIATE` ile dinamik SQL, `GOTO`, iç içe bloklar): bloğu `DECLARE`'iyle birlikte hiç değiştirmeden tek step'te çalıştır. İş kartında "bölünmedi" diye belirt, nedenini ve ayrı bir iyileştirme önerisini yaz.

`EXCEPTION` blokları davranışın parçasıdır. `WHEN OTHERS THEN NULL` ya da hatayı loglayıp devam eden bir handler "hata olsa da job başarılı biter" demektir. As-is dönüşümde bu davranış korunur ama bulguların en üstüne yazılır. Hiçbir dal sessizce atılmaz.

## Dokunma ama bildir

Bunlar iş kartında `ŞÜPHE:` olarak yazılır, kod ve SQL değişmez:

- Sorgu içinde `SYSDATE` / `SYSTIMESTAMP`: job başka bir gün yeniden çalışırsa sonuç değişir.
- Adında `UAT`, `TEST`, `TMP`, `SNAP`, `BKP` geçen nesneler.
- DB link (`@LINK`) üzerinden erişilen tablolar.
- Yalnızca `GROUP BY`'da geçip `SELECT` listesinde olmayan kolonlar.
- Kolon listesi olmayan `INSERT`, `SELECT *`.
- Başka ekiplerin şemalarından okuma, başka şemalara yazma ya da truncate. Veri sahipliği kararı (view, ETL, servis) bu işin kapsamında değildir; gerekiyorsa ayrı bir `danisma` işidir.
- Kod içine gömülü sabit tarih ve tutarlar.

## Çalışma zamanı

- UC4 job'u bir işlem olarak çağırır ve çıkış koduna bakar. Job başarısızsa işlem sıfırdan farklı kodla bitmeli. Projedeki job'lar bunu nasıl yapıyorsa (ortak `main`, çalıştırma betiği) yeni job da öyle çalışır.
- Her step tek transaction olduğu için başarısız job kaldığı step'ten yeniden başlatılabilir. Aynı günün yeniden çalıştırılması için job parametrelerini projedeki diğer job'lar gibi kur.
- Kullanıcı adı, parola, bağlantı adresi koda ya da repoya yazılmaz.

## İş kartı (uc4)

`kesif` bu işte `is-karti.md` dosyasını şu biçimde yazar. Atıflar `original.sql` satırlarına ve repodaki dosyalara verilir.

```markdown
# <is> iş kartı (uc4)

## Özet
Job ne yapıyor, iş diliyle üç-beş cümle; kaç ifade, kaç step, hangi tablolara yazıyor.

## İstek
Kullanıcının sözleriyle. Kaynak SQL: original.sql (<satır sayısı> satır; kaynak: dosya | sohbet).

## İfadeler
| ID | Satırlar | Tür | Hedef | Step |
|---|---|---|---|---|
| S1 | original.sql:13 | atama (liste) | L_BRANCH_LIST | parametre step'i |
Tür: atama / SELECT INTO / DML / TRUNCATE / prosedür çağrısı / ALTER SESSION / COMMIT / kontrol akışı. Orijinaldeki her ifade tam bir kez yer alır.

## Step'ler
| Step | İfadeler | Ne yapar | Oturum ayarı (paralel DML vb.) |

## Değişkenler
| Ad | Tip | Değerini nereden alır | Dönüşüm | Job parametresiyle ezilebilir mi |

## Onaylı SQL dönüşümleri
| No | Dosya (önerilen) | original.sql satırı | Eski metin | Yeni metin | Neden |
Bu tablo SQL metnindeki farkların tam listesidir; eşdeğerlik testi bundan kurulur.

## Tablolar
| Tablo | Okuma / yazma / truncate | İfadeler | Not (DB link, başka şema) |

## Rutinler
| Rutin | Nerede çağrılıyor | Kaynağı görüldü mü (atıf) | İçinde COMMIT var mı |

## Örnek job ve dokunma noktaları
- Örnek job: <ad>, neden bu (atıf).
| Dokunma noktası | Örnek job için (dosya:satır) | Yeni job için ne yapılacak |

## Bulgular
`ŞÜPHE:` maddeleri, yutulan hatalar, bölünmeyen bloklar. En kritik olan en üstte.

## Bilinmeyenler

## İş önerisi
- Tür: uc4
- Boyut: kucuk (tek step, kontrol akışı yok) | orta | buyuk (kontrol akışı ya da prosedür içi COMMIT var, birden çok hedef)
- Kabul ölçütleri: aşağıdaki şablondan, bu job için doldurulmuş.
- Yazma alanı: yeni job'un paketi ve SQL klasörü; dokunma noktalarındaki dosyalar tek tek.
- Test alanı: yeni testlerin klasörü.
- Test komutu: projenin haritasındaki komuttan, bu işi kapsayan en dar hali; ayrıca derleme.

## Önerilen ek use case'ler
Örnek: geçmiş tarihle yeniden çalıştırma, kaldığı step'ten yeniden başlatma, liste ayarının ortam bazında değişmesi.
```

### Kabul ölçütü şablonu

`kesif` bunları bu job'a göre doldurur; kullanıcı kapıda değiştirebilir.

- K1: `original.sql` içindeki her ifade, sırası korunarak bir step'e eşlenir; step'ler şu sırayla çalışır: … (adlarıyla).
- K2: Her SQL dosyası, `original.sql` içindeki karşılığıyla aynıdır; fark yalnızca "Onaylı SQL dönüşümleri" tablosundaki satırlardır.
- K3: SQL dosyalarındaki her bind'ın bir kaynağı vardır: ayar, önceki step'in sonucu ya da job parametresi.
- K4: Job, projedeki diğer job'lar gibi kaydedilir ve çalıştırılır: dokunma noktaları tablosundaki her satır işlenmiştir.
- K5: Bir step'in ifadeleri tek oturumda çalışır ve step sonunda bir kez commit edilir; paralel DML açılmışsa step sonunda kapatılır.

## Teknik plan (uc4)

`mimar` planı `teknik-plan.md` dosyasına şu başlıklarla yazar:

- **Yerleşim:** modül ve paket; yeni modül mü, mevcut modülün içine mi (örnek job nerede duruyorsa).
- **Dosyalar:** eklenecek ve değişecek her dosya; sorumluluğu; örnek job'daki karşılığı (atıfla).
- **Step → kod eşlemesi:** her step için sınıf ya da bean, kullanılan yardımcı, çalıştırdığı SQL dosyaları sırasıyla.
- **SQL dosyaları:** ad, sıra, `original.sql` satır aralığı.
- **Değişkenler:** her değişkenin ayar anahtarı ya da execution context anahtarı; job parametresi adı.
- **Oturum ve transaction:** K5 nasıl sağlanıyor; örnek job'un kalıbından ayrılıyorsa ADR.
- **DataSource:** hangi bean (`@Qualifier`), neden.
- **Çalıştırma:** UC4'ün çağıracağı komut ya da betik, parametreler, çıkış kodu, yeniden başlatma.
- **Test stratejisi:** aşağıdaki testlerden hangisi hangi ölçütü sınar; projenin test kalıbıyla sınanamayan ölçüt.
- **Başka ekipten gereken iş:** grant, BATCH_* tabloları, UC4 job tanımının değişmesi.

ADR yalnızca örnek job'dan ya da bu dosyadaki bir kuraldan ayrılan kararlar içindir (oturum kalıbı, bölünmeyen blok, chunk). Örnek job'a uyan bir yerleşim ADR değildir.

## Testler (uc4)

`test-otomasyon` projenin test çatısıyla şunları yazar. Hiçbiri veritabanına bağlanmaz.

- **SQL eşdeğerliği (K2).** `original.sql` test kaynaklarına kopyalanır (test alanında, ör. `src/test/resources/uc4/<is>/original.sql`). Her SQL dosyası için iş kartındaki satır aralığı `original.sql`'den kesilir, "Onaylı SQL dönüşümleri" tablosundaki değişiklikler uygulanır, iki taraftaki boşluklar tek boşluğa indirilir ve metinler karşılaştırılır. Beklenen metin `original.sql` ile iş kartından gelir; yazılımcının yazdığı SQL'den türetilmez.
- **Bind kaynağı (K3).** Her SQL dosyasındaki `:AD` bind'ları çıkarılır; her biri iş kartındaki değişken tablosunda bir kaynağa karşılık gelmeli.
- **Job yapısı (K1, K4).** Projede job yapısını sınayan bir test kalıbı varsa onunla: job bean'i var, step adları ve sırası iş kartındaki gibi. Yoksa `SINANAMAYAN:` olarak bildir; K1 ve K4 mimar incelemesiyle doğrulanır.
- **Oturum (K5).** Projede tasklet'i sahte DataSource ile sınayan bir kalıp varsa: tek bağlantı alındığı, bir kez commit edildiği, hata durumunda rollback edildiği. Yoksa `SINANAMAYAN:`.

İlk turda SQL dosyaları henüz yoktur; eşdeğerlik testi "dosya bulunamadı" ile kırmızıdır. Bu doğru sebeple kırmızıdır; `DERLEME KIRMIZISI:` değildir.

## Mutabakat talebi (uc4)

Testler metni ve yapıyı sınar; job'un aynı veriyi ürettiğini yalnızca test ortamında iki job'u yan yana koşmak gösterir. `veri-analisti` bu işte senaryo tablosu beklemez; iş kartından `mutabakat-talebi.md` dosyasını yazar:

```markdown
# <is> mutabakat talebi

## Özet
Hangi job, hangi tablolar, hangi ortam ve tarih (kullanıcı doldurur), kime dönülecek (kullanıcı doldurur).

## Koşum planı
1. UC4 job'u test ortamında <EOD tarihi> için çalışır.
2. Hedef tabloların çıktısı saklanır (nasıl saklanacağı: DBA ya da ekip; yedek tablo gerekiyorsa talep olarak yazılır, DDL yazılmaz).
3. Yeni job aynı parametreyle çalışır.
4. Aşağıdaki sorgularla karşılaştırılır.

## Karşılaştırma
| Tablo | Kontrol | Taslak sorgu | Beklenen |
Satır sayısı; anahtar kolonlara göre gruplanmış adet ve tutar toplamları; iki yönlü `MINUS`. Yükleme anına bağlı kolonlar (ör. `SYSDATE` ile dolan) karşılaştırmadan çıkarılır ve listelenir.

## Zamana ve ortama bağlı farklar
İki koşumun neden farklı çıkabileceği: SYSDATE, kaynak tabloların iki koşum arasında değişmesi, DB link.

## Açık sorular
```

Taslak sorgular yalnızca `SELECT`'tir ve başında ortak taslak uyarısı bulunur. Tablo ve kolon adları yalnızca `original.sql` içinde görüldüğü gibi yazılır.

## Teslim ekleri (uc4)

Şef `teslim.md` dosyasına şu bölümleri de ekler:

- **SQL metni farkları:** her SQL dosyası için eşdeğerlik testinin sonucu; onaylı dönüşüm tablosu dışında fark varsa engeldir.
- **Dokunma noktaları:** iş kartındaki tablonun her satırı ve değişen dosya.
- **Mutabakat:** talep hazır mı, test ortamında koşuldu mu, sonucu.
- **Doğrulanamayanlar:** Oracle'da çalıştırılmadı (mutabakat koşulana kadar); `SINANAMAYAN:` maddeleri.
