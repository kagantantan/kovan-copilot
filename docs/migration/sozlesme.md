# Servisin sözleşmesi

Yeni mikroservisin isteği ve yanıtı. Biçim sabittir; `<...>` alanlarını KAPI 1'den sonra `migration-mimar`, haritadaki tablo ve kolon adlarıyla doldurur. Biçimin kendisini yalnızca kullanıcı değiştirir.

Aşağıdaki değerler sahte örnektir.

## İstek

```http
POST /api/v1/<alan>/calculate
Content-Type: application/json

{
  "accountNo": "TKN_A_000142",
  "cardNo": null,
  "processingDate": "2025-03-31"
}
```

- `accountNo` ya da `cardNo`'dan biri zorunludur. Kart verilirse o tarihteki hesaba as-of çözülür.
- `processingDate` **zorunludur**. Servis hiçbir yerde `now()` ya da `SYSDATE` kullanmaz; iş tarihi her zaman istekten gelir. Historik günleri yeniden koşabilmek buna bağlıdır.

## Yanıt

```json
{
  "accountNo": "TKN_A_000142",
  "processingDate": "2025-03-31",
  "changes": [
    {
      "table": "<CIKTI_TABLO_1>",
      "op": "INSERT",
      "key":   { "<ANAHTAR_KOLON>": "TKN_A_000142", "<TARIH_KOLON>": "2025-03-31" },
      "after": { "<TUTAR_KOLON>": "184.37", "<ORAN_KOLON>": "4.25" }
    },
    {
      "table": "<CIKTI_TABLO_2>",
      "op": "UPDATE",
      "key":    { "<ANAHTAR_KOLON>": "TKN_A_000142" },
      "before": { "<TOPLAM_KOLON>": "1520.10" },
      "after":  { "<TOPLAM_KOLON>": "1704.47" }
    },
    {
      "table": "<CIKTI_TABLO_3>",
      "op": "DELETE",
      "key":    { "<ANAHTAR_KOLON>": "TKN_A_000142", "<SIRA_KOLON>": 7 },
      "before": { "...": "..." }
    }
  ],
  "meta": { "serviceVersion": "1.0.0" }
}
```

## Kurallar

- **Deterministik:** aynı hesap ve iş tarihi her zaman aynı `changes` listesini üretir.
- **As-of okuma:** bütün girdiler iş tarihi itibarıyla historik tablolardan okunur. Tarih tek bir saat portu üzerinden dağıtılır.
- **Salt okunur:** transaction salt okunurdur. Servis hiçbir şeyi commit etmez.
- **Kolon adları veritabanıyla aynı:** yanıttaki alan adları çıktı tablolarının kolon adlarıdır; karşılaştırma bire bir yapılır.
- **Tutarlar metin:** ondalıklı değerler JSON'da metin olarak döner. Kodda her yerde `BigDecimal`; ölçek ve `RoundingMode` kaynaktakiyle aynı.
- **`after` tam satırdır:** `INSERT` ve `UPDATE`'te `after`, satırın bütün iş kolonlarını taşır. Teknik kolonlar (kimlik, audit, koşu numarası) dönmez.

## Çıktı tabloları (KAPI 1'den sonra dolar)

| Tablo | İşlem | İş anahtarı | İş kolonları | Teknik kolonlar (dönmez) |
|---|---|---|---|---|
