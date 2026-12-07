---
description: UC4 (Automic) job'unun SQL'ini projeye, diğer job'larla aynı biçimde yeni bir Spring Batch job'u olarak ekler. Önce SQL'i docs/ai/isler/<JOB_ADI>/original.sql dosyasına koy.
agent: sef
argument-hint: UC4 job adı (SQL'i original.sql dosyasına koyduysan); ya da job adı ve yapıştırılmış SQL
---

Bu bir `uc4` işi. Şef olarak `uc4` akışını başlat; kurallar `docs/ai/uc4-donusum.md` dosyasındadır.

Kullanıcının komutla birlikte yazdığı ilk kelime iş adıdır (UC4 job adı). SQL `docs/ai/isler/<is>/original.sql` dosyasında değilse ve sohbete de yapıştırılmadıysa keşfe başlamadan iste: UC4'teki metni hiç değiştirmeden bu dosyaya koysun.

Şunlar bilinmiyorsa tek seferde sor, önerdiğin cevap ilk sırada olsun:

- Job nereye eklenecek: belirli bir modül ya da örnek alınacak bir job var mı (yoksa `kesif` önerir).
- UC4 job'u hangi parametrelerle çağırıyor (tarih parametresi var mı, yoksa tarih SQL içinde mi hesaplanıyor).

`docs/ai/proje-haritasi.md` yoksa ya da batch job'ların nasıl kaydedildiğini yazmıyorsa önce `/repo-tani` öner.

SQL içinde sabit yazılmış gerçek müşteri verisi (TCKN, kart numarası, IBAN, ad) görürsen uyar; metni değiştirme, ne yapılacağını kullanıcıya sor.
