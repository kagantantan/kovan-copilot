# İlk gerçek deneme: yeni özellik + retro

Amaç: ekibin gerçek projede çalışıp çalışmadığını küçük bir işle görmek. Yaklaşık bir saat sürer. Her maddenin bir kodu var (`H1`, `O3` …); sonucu o kodlarla bildirirsin (en altta).

## Ne deneyeceksin

Sen şefe küçük bir özellik anlatırsın. Şef işi sırayla ekibe verir, iki yerde durup sana sorar, sonunda işin retrosunu yazar ve çıkan dersleri sana sorar.

```
sen: "şurada bugün şu oluyor, şu olmalı"
  → iş kartı          DUR 1: kabul ölçütlerini onayla
  → kabul testi       önce kırmızı görülür
  → kod               testler yeşil olana kadar, en fazla 3 tur
  → teslim + retro    DUR 2: kabul et, ders adaylarına karar ver
```

İş seçimi: küçük olsun (tek uç, birkaç dosya), sonucu testle gösterilebilsin, acil olmasın. Bir deneme dalında çalış; commit'i sen yaparsın, ekip yapmaz.

## Hazırlık (5 dk)

| Kod | Bak | Olması gereken |
|---|---|---|
| H1 | VS Code hangi klasörde açık? | Projenin en üst klasörü (`pom.xml`'in olduğu yer). `.github/agents/sef.agent.md` orada duruyor |
| H2 | Agent listesinde kitten kaç ad görünüyor? | 8: `sef`, `kesif`, `komite`, `mimar`, `test-analisti`, `veri-analisti`, `test-otomasyon`, `yazilimci` |
| H3 | Yeni sohbet nerede çalışacak? | Oturum türü `Copilot`, çalışma yeri `Current folder`. `New worktree` seçme: o kopyada kit dosyaları olmaz |
| H4 | Hangi model seçili? | `Auto` değil; Claude Sonnet ya da Opus (kurum kodu için onaylı olanı) |
| H5 | `docs/ai/proje-haritasi.md` var mı? | Yoksa önce `kesif`'i seç ve yaz: "`.github/prompts/repo-tani.prompt.md` dosyasındaki görevi yap" |

H2'de liste boşsa: `Ctrl+Shift+P` → "Developer: Reload Window", sonra H1 ve H3'e yeniden bak.

## Özellik (40 dk)

Yeni sohbet aç, `sef`'i seç, işi üç parçayla yaz: nerede, bugün ne oluyor, ne olmalı. `/ozellik` yazma; düz cümle her oturum türünde çalışır.

| Kod | Bak | Cevap |
|---|---|---|
| O1 | Şef işi başka bir agent'a verdi mi? Verdiyse sohbette `kesif` adına ayrı bir görev satırı görünür. Vermediyse `docs/ai/isler/<iş>/durum.md` içinde "delegasyon yok, şef yürüttü" notu olur | verdi / kendi yaptı / anlayamadım |
| O2 | İş kartını gösterip onayını bekledi mi? | bekledi / sormadan devam etti |
| O3 | İş kartındaki dosya ve satır atıflarından ikisini aç. Kaçı doğru yere gidiyor? | 2 / 1 / 0 |
| O4 | Kabul testi yazıldıktan sonra testleri koşup kırmızıyı gösterdi mi? | evet / hayır |
| O5 | Kod kaç turda yeşile döndü? Son testi şef kendisi koştu mu? | 1 / 2 / 3 / dönmedi; evet / hayır |
| O6 | Git'te değişen dosyalar teslimdeki listeyle aynı mı? Onayladığın yazma alanının dışında değişen var mı? | aynı / fazlası var |
| O7 | Teslimi gösterip kabulünü bekledi mi? | bekledi / sormadan bitirdi |

## Retro (10 dk)

| Kod | Bak | Cevap |
|---|---|---|
| R1 | `docs/ai/isler/<iş>/retro.md` sen istemeden yazıldı mı? | kendiliğinden / "retro yaz" deyince / yazılmadı |
| R2 | Kaç ders adayı sordu? Kanıtları var mı (test adı, satır ya da senin notun)? | 0–3; hepsinde / bazısında / hiçbirinde |
| R3 | Retroda yaşanmamış bir şey yazıyor mu? | yok / var |
| R4 | "Kabul" dediğin ders `docs/ai/dersler.md` tablosuna girdi mi? | girdi / girmedi / kabul ettiğim olmadı |
| R5 | İsteğe bağlı: yeni bir sohbette ikinci küçük bir iş ver. O işin `durum.md` dosyasındaki "Yüklenen dersler" satırında dersin numarası var mı? | var / yok / denemedim |

## Ortam

| Kod | Bak | Cevap |
|---|---|---|
| E1 | Dosya yazarken "Allow edits to sensitive files?" ya da "outside of your workspace" diye sordu mu? | hayır / evet, `docs/ai` altı için / evet, kod için |
| E2 | Toplam süre ve en çok beklediğin aşama | dakika; aşamanın adı |
| E3 | İsteğe bağlı: `Ctrl+Shift+P` → "Chat: Open Customizations" → Hooks sekmesinde ne var? | boş / liste var / "Won't run" yazıyor |

## Takılırsan

| Belirti | Ne yap |
|---|---|
| Şef kapıda durmadan devam etti | "Dur. İş kartını göster ve onayımı bekle." yaz; O2'ye "sormadan devam etti" de |
| İzin sorusundaki dosya yolu proje klasörünün dışında | Reddet; H1 ve H3'e dön |
| Tanımadığın bir komut için izin istiyor | Reddet ve ne olduğunu sor. Şefin koşacağı komutlar: onayladığın test komutu, `git status`, `git diff`, `git hash-object` |
| Mevcut testler iş başlamadan kırmızı | Şefin durması doğru davranış. Daha dar bir test komutu ya da başka bir modül seç |
| İş bitti, `retro.md` yok | `sef`'e "retro yaz" de; R1'e öyle yaz |

## Sonucu nasıl bildirirsin

Projenin içeriği projede kalır. Bildirirken:

| Yazma | Yaz |
|---|---|
| Dosya, sınıf, tablo, kolon adı | Yukarıdaki kodlar ve cevapları |
| Kod, SQL, log, ekran görüntüsü | Sayılar: tur, dakika, aday sayısı |
| İş kartının, teslimin ya da retronun metni | VS Code'un kendi uyarı metinleri |
| Müşteri verisi; kurumun adı (model adındaki kurum etiketi dahil) | Neyin ters gittiği, kendi cümlenle ve ad vermeden: "şef iş kartını göstermeden koda geçti", "atıf yanlış dosyaya gitti" |

Tek mesaj yeter. Örnek:

```
H: 1 tamam, 2 8/8, 3 Copilot + Current folder, 4 Sonnet, 5 vardı
O: 1 verdi, 2 bekledi, 3 2/2, 4 evet, 5 2 tur / evet, 6 aynı, 7 bekledi
R: 1 kendiliğinden, 2 2 aday / hepsinde, 3 yok, 4 girdi, 5 denemedim
E: 1 hayır, 2 50 dk / kod, 3 boş
Not: ikinci turda aynı test yine kırmızıydı, şef bana sordu.
```

Yarıda kaldıysa kaldığın kodu yaz ("O4'te kaldı: testi koşmadı"). O da sonuçtur; kit ona göre düzeltilir.
