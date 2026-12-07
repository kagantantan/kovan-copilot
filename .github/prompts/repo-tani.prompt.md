---
description: Repoyu tarar, docs/ai/proje-haritasi.md dosyasını oluşturur ya da günceller. Kite başlarken bir kez, sonra yapı değiştikçe çalıştırılır.
agent: kesif
---

# Repo tanıma

Sonraki bütün işlerin dayanacağı proje haritasını çıkar. Bu görevde iş kartı yazma; yalnızca `docs/ai/proje-haritasi.md` dosyasını yaz. Uygulama koduna dokunma.

## Bakılacaklar

1. **Build ve sürüm:** build aracı, modüller, Java derleme hedefi (her modül için), Spring Boot sürümü, derleyici ve JVM bayrakları. Derleme, testleri çalıştırma (tümü, tek modül, tek sınıf, tek test) ve uygulamayı lokalde ayağa kaldırma komutları.
2. **Giriş noktaları:** REST ve SOAP endpoint'leri, mesaj dinleyicileri, zamanlanmış işler, batch'ler. Batch job'lar için ayrıca: her job'un tanımlandığı sınıf, nasıl kaydedildiği ve dışarıdan nasıl tetiklendiği (çalıştırma betiği, UC4'ün çağırdığı komut, job parametreleri, çıkış kodu), step'lerde SQL çalıştıran ortak yardımcılar, iş verisi ve batch metadata DataSource'ları.
3. **Katmanlar:** bir isteğin controller'dan veriye kadar izlediği yol; her katmanın sorumluluğu ve paket karşılığı. Gerçek bir endpoint üzerinden örnekle.
4. **Veri erişimi:** `JdbcTemplate` mi `NamedParameterJdbcTemplate` mi; SQL dosyalarının klasör düzeni, adlandırması ve nasıl yüklendiği (hangi sınıf, hangi anahtarla); `RowMapper`'ların yeri; transaction yönetimi; kullanılan şemalar ve veri kaynakları; satır sınırlama için kullanılan sözdizimi.
5. **Dış bağımlılıklar:** çağrılan servisler, kuyruklar, dosya alışverişi; istemci kodlarının yeri.
6. **Ortak kalıplar:** exception yönetimi ve hata kodları, doğrulama, yetkilendirme, loglama ve maskeleme, parametre ve konfigürasyon okuma, para ve tarih tipleri, yuvarlama.
7. **Test yapısı:** çatılar, birim ve dilim testlerinin yeri, adlandırma, mock yaklaşımı, DAO ve SQL'in nasıl sınandığı (ya da sınanmadığı), test verisi yardımcıları; örnek alınacak iyi yazılmış iki-üç test.
8. **Kurallar:** adlandırma, paketleme, kod stili ayarları.

## Çıktı

`docs/ai/proje-haritasi.md` dosyasını yukarıdaki başlıklarla yaz ve sonuna ekle:

- **Endpoint envanteri:** metot, yol, handler (sınıf.metot), tek cümle açıklama. Elliden fazlaysa controller bazında grupla ve sayıları ver.
- **Belirsizler:** koddan çıkaramadığın, kullanıcının cevaplaması gereken sorular.

Kurallar:

- Her bilginin yanında dayandığı dosya yolu olsun.
- Görmediğini yazma; framework'ün genel davranışını bu reponun davranışı gibi sunma.
- Config dosyalarındaki secret, adres ve parolaları kopyalama; yalnızca hangi dosyada tanımlı olduklarını söyle.
- Dosya 200 satırı geçmesin. Bu bir referans kartı; ayrıntı gerektiğinde kod okunur.
- Dosya zaten varsa baştan yazma: değişeni güncelle, kullanıcının elle eklediği notları koru.

Bitince sohbette söyle: haritanın en az emin olduğun kısmı, Belirsizler listesi ve `.github/copilot-instructions.md` dosyasına eklenmesini önerdiğin repoya özgü kurallar.
