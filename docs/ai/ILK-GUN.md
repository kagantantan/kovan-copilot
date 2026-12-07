# İlk gün: Copilot'u hiç kullanmadıysan

Bu rehber sıfırdan başlar. Sonunda Copilot'a bir soru sormuş, bir agent seçmiş ve ilk işini başlatmış olursun. Yaklaşık yarım saat sürer.

## Önce: bu `.md` dosyaları ne?

Bunlar çalıştırılan programlar değil; Copilot'un okuduğu talimat dosyalarıdır. Kurmazsın, derlemezsin, komutla başlatmazsın. Reponun içinde doğru klasörde durmaları yeter; IDE'yi açtığında Copilot onları kendisi bulur.

| Dosya | Copilot'ta ne olur |
|---|---|
| `.github/copilot-instructions.md` | Her sohbette otomatik okunan ortak kurallar. Sen bir şey yapmazsın. |
| `.github/agents/sef.agent.md` ve diğerleri | Sohbet penceresindeki agent listesinde `sef`, `kesif`, `komite` … diye birer seçenek olarak görünür. |
| `.github/prompts/hata.prompt.md` ve diğerleri | Sohbete `/hata` yazınca çalışan kısayollar. İsteğe bağlı; çalışmazsa bir şey kaybetmezsin. |
| `docs/ai/` | Agent'ların yazdığı belgeler buraya düşer. Sen okursun. |

Senin yapacağın tek şey: sohbet penceresinde bir agent seçmek ve derdini Türkçe yazmak.

## Adım 1: dosyaları çalışacağın repoya koy

1. Kiti al (bir kez): sana verilen zip'i bir klasöre aç. Ekibin bir kit reposu varsa oradan da indirebilirsin; adresini kiti veren kişiden al.
2. Açtığın klasörün içindeki `.github` ve `docs` klasörlerini, çalışacağın projenin **en üst klasörüne** (içinde `pom.xml` ya da `build.gradle` olan yer) kopyala. Dosya gezgininden sürükle bırak yeter.
   - `.github` nokta ile başladığı için gizli görünebilir: Windows'ta Görünüm → Gizli öğeler; Mac'te `Cmd+Shift+.`.
   - Projede zaten `.github` klasörü varsa içine ekle, üzerine yazma.
3. Kontrol: projenin kökünde `.github/agents/sef.agent.md` dosyası var mı? Varsa bu adım bitti.

## Adım 2: Copilot'u IDE'ye kur ve giriş yap

BT bunu senin için yapmış olabilir; sağ kenarda Copilot simgesi varsa Adım 3'e geç.

**IntelliJ IDEA**

1. **File → Settings → Plugins → Marketplace**, "GitHub Copilot" ara, **Install**, sonra **Restart IDE**.
2. **Tools → GitHub Copilot → Login to GitHub**.
3. Açılan pencerede **Copy and Open**: kod kopyalanır, tarayıcı açılır.
4. Tarayıcıda lisansın tanımlı olduğu GitHub hesabıyla gir, kodu yapıştır, **Continue**, sonra **Authorize GitHub Copilot Plugin**.
5. IDE'ye dön, **OK**.

**VS Code**

1. Alt durum çubuğundaki Copilot simgesinin üzerine gel, **Use AI Features**'ı seç.
2. Giriş yöntemini seç ve tarayıcıdaki adımları izle.

## Adım 3: sohbet penceresini aç

- **IntelliJ:** pencerenin sağ kenarındaki **GitHub Copilot Chat** simgesine tıkla. Bulamazsan üst menüde **Copilot → Open GitHub Copilot Chat**.
- **VS Code:** başlık çubuğundaki sohbet simgesine tıkla.

Altta bir yazı kutusu göreceksin. Her şey orada olur.

VS Code'da yeni sohbet açarken iki seçim görebilirsin:

- **Oturum türü:** `Copilot`'u seç. `Local` türü Şubat 2027'de kaldırılıyor.
- **Çalışma yeri:** `Current folder`'ı seç. `New worktree` projenin ayrı bir kopyasında çalışır; o kopyada commit etmediğin dosyalar (kit dosyaları dahil) olmaz, agent'lar listede görünmez.

## Adım 4: ilk soru (agent seçmeden)

Kutuya şunu yaz ve gönder:

```
Bu projede kaç tane REST controller var ve hangi paketlerde?
```

Cevap geldiyse Copilot çalışıyor. Cevabın altındaki **References** (VS Code'da **Used n references**) bağlantısını aç: listede `.github/copilot-instructions.md` görünüyorsa ortak kurallar yüklenmiş demektir.

## Adım 5: agent seç

Yazı kutusunun hemen altında (IntelliJ'in bazı sürümlerinde panelin üstünde) bir açılır liste var: **Agent / Ask / Plan** gibi seçenekler gösterir. Buna tıkla.

Listede `sef`, `kesif`, `komite`, `mimar`, `test-analisti`, `veri-analisti`, `test-otomasyon`, `yazilimci` görünmeli.

Görünmüyorsa:
- Dosyalar projenin kökünde mi, `.github/agents/` altında mı? (Adım 1'deki kontrol.)
- IDE'yi kapatıp aç.
- IntelliJ'de açılır listeden **Configure Agents…**'a bak: "Workspace" altında dosyalar listeleniyor mu?
- Hâlâ yoksa özellik eklenti sürümünde ya da kurum politikasında kapalıdır. Aşağıdaki "Agent listesi hiç çıkmıyorsa" bölümüne geç.

## Adım 6: projeyi tanıt (bir kez)

1. Listeden **`kesif`**'i seç.
2. Şunu yaz:

   ```
   .github/prompts/repo-tani.prompt.md dosyasındaki görevi yap.
   ```

3. Bitince `docs/ai/proje-haritasi.md` dosyası oluşur. Aç, oku. Yanlış gördüğün yeri elle düzelt; sonundaki "Belirsizler" sorularını sohbette cevapla. Bütün agent'lar bu dosyaya dayanır.

## Adım 7: güvenli bir deneme (kod değişmez)

1. **`kesif`** seçiliyken, iyi bildiğin bir akışı sor:

   ```
   <bildiğin bir endpoint> çağrıldığında hangi SQL dosyaları çalışıyor ve hangi tablolar okunuyor?
   ```

2. Cevaptaki dosya ve satır atıflarından ikisini aç. Doğru yere gidiyorlarsa güvenebilirsin.
3. Mimari fikir denemek için **`komite`**'yi seç ve bir soru sor:

   ```
   Bu projede SQL'leri resources altında tutuyoruz ve JdbcTemplate kullanıyoruz. Java 25'e geçerken en çok nereden zarar görürüz?
   ```

## Adım 8: ilk gerçek iş

1. Yeni bir sohbet aç ve **`sef`**'i seç.
2. İşi üç parçayla anlat: nerede, bugün ne oluyor, ne olmalı.

   ```
   Taksitlendirme endpoint'inde 100,00 TL üç taksite bölününce taksitler toplamı 99,99 TL çıkıyor. Kalan kuruş son taksite eklenmeli.
   ```

3. Bundan sonra şef yürütür, sen üç yerde karar verirsin:

   | Şef durur ve sorar | Sen ne yaparsın |
   |---|---|
   | "İş kartı hazır" | Kabul ölçütlerini oku. Doğruysa "onaylıyorum" yaz; değilse neyin değişeceğini yaz. |
   | "Teknik plan hazır" (yalnızca orta ve büyük işte) | ADR'deki kararı oku, onayla ya da itiraz et. |
   | "Teslim hazır" | Değişen dosyalara ve test sonucuna bak. "Kabul" yaz ya da notunla geri gönder. |
   | "Bu işten şu dersler çıktı" | Her ders için "kabul" ya da "at" yaz. Kabul ettiklerin ekibin dersler dosyasına girer ve sonraki sohbetlerde okunur. |

4. Arada Copilot senden izin ister:
   - **Komut çalıştırma izni:** test komutunu koşmadan önce sorar. Komutu oku; onaylı test komutuysa izin ver. Tanımadığın bir komutsa reddet ve ne olduğunu sor.
   - **Dosya değişikliği:** agent'ın yaptığı her değişikliği kabul edebilir ya da geri alabilirsin. VS Code'da **Keep / Undo** düğmeleri; IntelliJ'de değişiklikler dosya bazında gösterilir.
5. Hiçbir agent commit ya da push yapmaz. Değişiklikleri git'te kendin inceler, kendin commit'lersin.
6. İş bitince `docs/ai/isler/<iş adı>/retro.md` dosyasını aç: nerede takılındığını ve senin neyi düzelttiğini görürsün. Dosya yoksa şefe "retro yaz" de.

## Sık kullanacağın üç hareket

- **Dosya göstermek:** dosyayı sohbet kutusuna sürükle. IntelliJ'de dosyaya sağ tık → **GitHub Copilot → Reference File in Chat**. VS Code'da kutuya `#` yazıp dosya adını seç.
- **Kod parçası göstermek:** editörde seç, sonra sor; Copilot seçimi görür.
- **Yeni konu:** her iş için yeni sohbet aç. Yarım kalan işe dönerken `sef`'i seç ve "`<iş adı>` işine devam" yaz; şef kaldığı yeri `docs/ai/isler/<iş adı>/durum.md` dosyasından okur.

## `/komut` kısayolları

Sohbete `/hata`, `/ozellik`, `/soru`, `/test-veri`, `/uc4`, `/komite`, `/java25`, `/repo-tani`, `/retro`, `/ders-bakimi` yazmak, agent seçip aynı işi düz cümleyle anlatmanın kısa yoludur. Çalışırsa kullan; çalışmazsa önemseme:

- IntelliJ'de önizleme özelliğidir, açık olmayabilir.
- VS Code'da yalnızca "Local" oturum türünde çalışır ve o tür Şubat 2027'de kaldırılıyor.

Her zaman çalışan yol: **agent'ı listeden seç, işi düz cümleyle yaz.**

## Agent listesi hiç çıkmıyorsa

Agent seçmeden, normal sohbette (mod **Agent** olsun) şunu yaz:

```
.github/agents/sef.agent.md dosyasını oku ve o rolle şu işi yürüt: <işin>
```

Aynı şey diğerleri için de geçerli: `kesif.agent.md`, `komite.agent.md` … Sınırlar bu durumda araç kısıtıyla değil yalnızca talimatla tutulur; değişikliklere daha dikkatli bak.

## Kullanım ve kota

Agent modundaki her istek planındaki AI kredisinden harcar. Şef bir işte birçok agent çağırdığı için tek sorudan pahalıdır. Küçük bir soru için `sef` yerine doğrudan `kesif`'e sor; tam akışı gerçek işlere sakla.

## İlk hafta için öneri

1. Gün 1: Adım 1–7. Yalnızca soru sor, kod değiştirme.
2. Gün 2: iyi bildiğin bir endpoint için `sef` ile "test-veri" işi (senaryo ve veri talebi çıkar; kod değişmez). Çıkan belgeleri kendi bilginle karşılaştır.
3. Gün 3: küçük, gerçek bir hata.
4. Her işin sonunda şefin sorduğu ders adaylarına cevap ver; hafta sonunda `sef`'e "dersleri gözden geçir" de. Bir agent aynı yanlışı ikinci kez yaptığında kuralı ilgili `.md` dosyasına ekle. Dosyalar senin; düzenleyerek iyileşirler.

Akışın ayrıntısı, kapılar ve sorun giderme: [KULLANIM.md](KULLANIM.md).
