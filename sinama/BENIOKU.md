# sinama/

Eskiyi ve yeniyi aynı girdiyle çalıştırıp çıktılarını karşılaştıran düzen. "Aynı çalışıyor" iddiasının kanıtı burasıdır.

```
sinama/
  kurallar.yaml              hangi alan karşılaştırılmaz, listeler neyle eşleşir
  vakalar/<vaka>/
    girdi.json               ne verildi
    girdi/<TABLO>.json       (gerekiyorsa) kodun veritabanından okuyacağı satırlar
    eski.json                eski sistemin çıktısı
  eski-kayit/                eski çıktıyı almak için sorgu ve betikler (sen koşarsın)
  cikti/<vaka>/yeni.json     yeni kodun çıktısı (her koşuda yeniden yazılır; git'e girmez)
  rapor/son.csv, son.md      son koşunun sonucu
  KONTROL.md                 iş bitince yeni sohbette kullanılan talimat
```

## Girdi ver, çıktı al

1. `vakalar/` altında bir klasör aç (adı vakanın adıdır) ve içine `girdi.json` koy.
2. Test komutunu koş ("Bu repoda" bölümünde yazar).
3. Yeni kodun çıktısı `cikti/<vaka>/yeni.json` dosyasındadır.
4. Aynı klasörde `eski.json` varsa rapor ikisini karşılaştırır. Yoksa sonuç `ESKİ YOK` olur.

Koda dokunman gerekmez.

## Sonuçlar

| Sonuç | Anlamı |
|---|---|
| `AYNI` | Yeni çıktı eskiyle aynı (yok sayılan alanlar dışında) |
| `FARKLI` | Aynı kayıt var, bir alanın değeri farklı |
| `EKSİK` | Eskide olan bir kayıt yenide yok |
| `FAZLA` | Yenide olan bir kayıt eskide yok |
| `ESKİ YOK` | Karşılaştıracak eski çıktı konmamış |

`rapor/son.csv` Excel'de açılır (noktalı virgül ayraç, UTF-8 BOM): vaka, sonuç, fark sayısı, ilk fark (alan: eski → yeni). Rapor testler kırmızı bitse de yazılır.

## Dosya biçimleri

Değerler sahte örnektir.

Endpoint vakası, `girdi.json`:

```json
{
  "tur": "endpoint",
  "yontem": "POST",
  "yol": "/api/v1/<alan>/<islem>",
  "govde": { "accountNo": "TKN_A_000142", "processingDate": "2025-03-31" },
  "sabit_tarih": "2025-03-31"
}
```

`eski.json`:

```json
{ "durum": 200, "govde": { "tutar": "184.37", "kalemler": [ { "sira": 1, "tutar": "100.00" } ] } }
```

Batch vakası, `girdi.json`:

```json
{
  "tur": "batch",
  "mod": "<çalışma modu>",
  "parametreler": { "isTarihi": "2025-03-31", "anahtar": "TKN_A_000142" }
}
```

`eski.json` (batch'in yazdıkları):

```json
{
  "degisiklikler": [
    { "tablo": "<TABLO>", "islem": "INSERT", "anahtar": { "<KOLON>": "TKN_A_000142" }, "sonra": { "<TUTAR>": "184.37" } },
    { "tablo": "<TABLO>", "islem": "UPDATE", "anahtar": { "<KOLON>": "TKN_A_000142" }, "once": { "<TOPLAM>": "1520.10" }, "sonra": { "<TOPLAM>": "1704.47" } }
  ]
}
```

- Tutarlar metin olarak yazılır, ondalık sayı olarak karşılaştırılır (`184.3700` ile `184.37` aynıdır).
- Kod veritabanından okuyorsa, vakanın okuduğu satırlar `girdi/<TABLO>.json` dosyalarında durur ve test bunları okur; test hiçbir yere bağlanmaz.

## Eski çıktı nereden gelir

| Yol | Ne zaman | Kim koşar |
|---|---|---|
| Eski kodu koşarak | Kod veritabanı olmadan çalışabiliyorsa (yerinde işte çoğu zaman; değişiklikten önce) | Copilot |
| Eski servisi ya da batch'i çağırarak | Eski sistem senin ortamında çalışıyorsa | Sen; betiği Copilot yazar |
| Eski kayıtlardan | Batch'in geçmişte yazdığı satırlar tablolardaysa | Sen; sorguyu Copilot yazar |

## Düzeneği yazan için

Reponun kendi test çatısıyla yazılır. Vakaları klasörden okur, her vakada yeni kodu çalıştırır, `yeni.json` ve raporu yazar, `kurallar.yaml` ile karşılaştırır. Karşılaştıran kodun kendi küçük testleri olur: aynı, tek alan farklı, eksik, fazla, sıra farklı, `184.3700` ile `184.37`, yok sayılan alan. Yazınca aşağıdaki bölümü doldur.

## Bu repoda

- Koşu komutu:
- Eski çıktı nasıl alınır:
- Vaka adlandırma:
