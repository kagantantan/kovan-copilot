# golden/

Bu işin hakemi. Her vaka: bir hesap, bir iş tarihi, o tarihteki girdi satırları ve kaynağın o gün o hesap için yaptığı değişiklikler.

```
manifest.csv              hangi vakalar, hangi segment, durum
compare-rules.yaml        iş anahtarları, yok sayılan kolonlar
known-deviations.yaml     kullanıcının onayladığı bilinen sapmalar
cases/
  C0001/
    input/<TABLO>.json    girdi satırları, iş tarihi itibarıyla
    expected.json         beklenen değişiklikler (sözleşmedeki "changes" biçimi)
```

- Dosyalar `scripts/golden/` altındaki sorgularla historik tablolardan çıkar. Sorguları **kullanıcı** koşar.
- Hiçbir değer elle yazılmaz, model tarafından üretilmez.
- KAPI 2'de onaylandıktan sonra bu klasör kilitlidir: agent'lar okur, yazmaz. Değişikliği yalnızca kullanıcı, gerekçesiyle yapar.
- Yalnızca maskeli veri. Gerçek hesap, kart, kimlik numarası ya da isim buraya girmez.
- `manifest.csv` içinde `status`: `active`, `known_deviation` ya da `excluded`.
