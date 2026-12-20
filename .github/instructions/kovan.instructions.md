---
applyTo: '**'
---

# Bu repoda çalışırken

Bu dosya her sohbete kendiliğinden girer. İşi nasıl yapacağını değil, işin ne zaman bitmiş sayılacağını ve sınırları anlatır; yolu sen seçersin.

## Klasörler

| Klasör | Ne | Yazılır mı |
|---|---|---|
| Referans | Kodun nasıl görünmesi gerektiğini gösteren repo | Hayır |
| Kaynak | Anlaşılacak eski repo (yalnızca dönüşümde) | Hayır |
| Bu repo | Üzerinde çalışılan ya da yeni yazılan repo | Evet, yalnızca burası |

Hangi klasörün ne olduğu söylenmediyse sor.

## İş ne zaman bitmiş sayılır

Kullanıcı eskiyi ve yeniyi aynı girdiyle çalıştırıp çıktıları karşılaştırabilmeli. Bu yüzden her işin sonunda `sinama/` çalışır durumdadır (nasıl çalıştığı `sinama/BENIOKU.md` içinde) ve:

| İş | Bitti demek |
|---|---|
| Refactor, clean code, mimariyi düzeltme | Bütün vakalar `AYNI` |
| Hata düzeltme | Hatayı gösteren vaka önce kırmızı görüldü, şimdi kullanıcının verdiği değerde; diğerleri `AYNI` |
| Yeni endpoint, entegrasyon, sorgu | Yeni vakalar kullanıcının onayladığı değerde; eskiler `AYNI` |
| Dönüşüm (batch'ten batch'e, .NET'ten Java'ya, batch'ten endpoint'e, katmanlıdan hexagonal'e) | Bütün vakalar `AYNI` ya da kullanıcının onayladığı fark |
| Mimari yorum | Kod değişmez; bulgular sohbette, `dosya:satır` atıfla |

Bitince sohbette kısaca söyle: kaç vakadan kaçı `AYNI` (sayıyı rapordan al), farklı olanlar, sınayamadığın yerler (ör. veritabanından okuyan kod).

## Onay gereken iki yer

Vakalar hakemdir. Hakem onaylanmadan uygulama koduna dokunma.

1. **Neyi nasıl sınayacağın:** girdi ne, çıktı ne, hangi alanlar karşılaştırılmaz, eski çıktı nereden gelecek, hangi durumlar vaka olacak.
2. **Vaka listesi ve eski çıktılar.** Kullanıcı onaylayınca bunları commit'ler. Sonra `sinama/vakalar/`, `sinama/kurallar.yaml` ve karşılaştıran kod yalnızca onun kararıyla değişir.

## Sınırlar ve nedenleri

- **Eski çıktıyı sen yazmazsın.** Eski kodun koşusundan (yerinde işte reponun değişiklikten önceki hali) ya da eski sistemden gelir; yeni davranışın değerini kullanıcı verir. Hakemi kodu yazan yazarsa sınama bir şey kanıtlamaz.
- **Sayıyı sen hesaplamazsın, çıktıyı gözle karşılaştırmazsın;** karşılaştırmayı `sinama/` kodu yapar.
- **Testi geçirmek için kodu eğme:** vakaya özel dal ya da beklenen değere göre ayar yok. Eski kod o değeri üretmiyor görünüyorsa `VAKA ŞÜPHESİ:` yaz ve sor. Aynı vakada üç deneme tutmazsa dur, ne denediğini söyle.
- **Önce birebir taşı, sonra iyileştir.** Hesapta işlem sırası, ara yuvarlama ve ölçek aynı kalır; para ve oran ondalık tiptedir (Java'da `BigDecimal`, `double` yok). Kaynakta hata gibi görünen davranış da taşınır ve `ŞÜPHE:` diye söylenir. İyileştirme, vakalar `AYNI` iken ayrı bir adımdır.
- **Çıktıyı etkileyen tarih dışarıdan gelir** (istekte alan ya da saat portu); `now()` ya da `SYSDATE` ile iş tarihi üretilmez. Yoksa aynı girdi aynı çıktıyı vermez.
- **Veritabanına ve çalışan servislere yalnızca kullanıcı dokunur.** Sorguyu (yalnızca `SELECT`) ya da betiği sen yazarsın (`sinama/eski-kayit/`), o koşar. Senin koştuğun testler dosyadan okur, hiçbir yere bağlanmaz.
- **Yalnızca maskeli veri:** repoda, raporda ve sohbette gerçek hesap, kart, kimlik numarası ya da isim olmaz.
- **Commit, push ve dal kullanıcınındır.** Yeni bağımlılık sormadan eklenmez. Parola, anahtar, bağlantı adresi yazılmaz.
- **Anlatım sohbettedir.** Kullanıcı istemeden analiz, plan ya da rapor belgesi yazma; kalıcı olan kod ve `sinama/` klasörüdür.
- Kod hakkındaki iddiada `dosya:satır` ver. Bilmediğini söyle. `<...>` ile işaretli yeri varsayımla doldurma.

## Dil

Açıklamalar Türkçe. Kod ve kod içi yorumlar referans reponun diline uyar.
