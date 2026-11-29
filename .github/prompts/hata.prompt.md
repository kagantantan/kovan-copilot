---
description: Bir hatayı kök nedeninden kabul testine ve düzeltmeye kadar yürütür. Komuttan sonra belirtiyi anlat.
agent: sef
argument-hint: Ne oluyor, ne olmalıydı, nerede, hangi girdiyle
---

Bu bir `hata` işi. Şef olarak `hata` akışını başlat.

Kullanıcının komutla birlikte yazdığı metin istektir. Şunlar eksikse keşfe başlamadan önce tek seferde sor:

- Belirti: ne oluyor, ne olması gerekiyordu.
- Yer: endpoint, ekran, batch ya da iş adı.
- Yeniden üreten girdi (maskeli) ve varsa hata mesajı ya da stack trace.
- Ne zamandır oluyor, her seferinde mi.

Yapıştırılan log ya da veride kişisel veri görürsen maskele ve uyar.
