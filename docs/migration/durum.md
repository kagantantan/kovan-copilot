# Migration durumu

Bu dosyayı `migration-sef` doldurur ve günceller. "Klasörler" boşsa iş henüz başlamamıştır.

## Klasörler

- Kaynak (salt okunur):
- Örnek (salt okunur; yoksa "yok"):
- Hedef (bu repo):
- Başlangıç durumu (`git status --porcelain`; her klasör ayrı):

## Açık noktalar

Şef bunları Faz 0'da kullanıcıyla doldurur; bilinmeyeni varsayımla doldurmaz. "Analiz bulacak" olanlar KAPI 1'de kesinleşir.

| Konu | Değer | Kaynağı (kullanıcı / analiz) |
|---|---|---|
| Kaynağın adı | | |
| Analiz ve hedef mimari belgesi (varsa yolu) | | |
| Ana anahtar: hesap mı, kart mı | | kullanıcı |
| Girdi ve çıktı tabloları | | analiz |
| Çıktı tablolarının iş anahtarları | | analiz, kullanıcı onayı |
| Teknik kolonlar (karşılaştırılmayacak) | | analiz, kullanıcı onayı |
| Historik tablolarda tarih kolonları ve as-of deseni | | kullanıcı |
| Golden penceresi (tarih aralığı) | | kullanıcı |
| Pencerede kaynakta kural değişikliği oldu mu | | kullanıcı |
| Hedef vaka sayısı ve segment başına en az vaka | | kullanıcı |
| Segmentler | | kullanıcı |
| Bilinen hesaplar arası mantık (günlük toplam fiş, genel sıra numarası …) | | kullanıcı |
| Golden script'ini koşacağın araç (SQL istemcisi, JDK) | | kullanıcı |
| Performans hedefi (hesap başına p95) | | kullanıcı |
| Build komutu | | analiz, kullanıcı onayı |
| Test komutu (veritabanına bağlanmayan) | | analiz, kullanıcı onayı |

## Fazlar

| Faz | Ne | Kim | Durum | Not |
|---|---|---|---|---|
| 1 | Kaynak haritası | migration-analist | | |
| 1 | Kalıp (örnek varsa) | migration-analist | | |
| KAPI 1 | Harita ve hesap bazına inmeyenler | kullanıcı | | |
| 2a | Golden script'leri, karşılaştırma kuralları taslağı | migration-golden | | |
| 2b | Script'lerin koşulması, dosyaların konması | kullanıcı | | |
| 2c | Biçim denetimi | migration-golden | | |
| KAPI 2 | Manifest ve segment dağılımı; kilit | kullanıcı | | |
| 3 | Tasarım, ADR'ler | migration-mimar | | |
| 4a | İskelet | migration-yazilimci | | |
| 4b | Golden test düzeneği, comparator; kilit | migration-test | | |
| 4c | Hesap ve golden döngüsü | migration-yazilimci, migration-triage | | |
| 5 | Kod incelemesi | migration-mimar | | |
| 5 | Gerçek şemaya karşı son koşu | kullanıcı | | |
| KAPI 3 | Kabul ve dersler | kullanıcı | | |

## Koşumlar

| run_id | Toplam | MATCH | VALUE_DIFF | MISSING | EXTRA | Bilinen sapma |
|---|---|---|---|---|---|---|

## Düzeltmeler

Kullanıcı commit mesajında "Çözülen vakalar" sütununu kullanır.

| Tur | Sınıf | Çözülen vakalar | Değişen dosyalar | Bozulan vaka |
|---|---|---|---|---|

## Kilit

| Dosya ya da klasör | git hash-object | Ne zaman |
|---|---|---|

## Hesap bazına inmeyenler ve kararları

| Mantık | Karar | Kimin |
|---|---|---|

## Yüklenen dersler

## Karar defteri

| Tarih | Karar | Kimin |
|---|---|---|
