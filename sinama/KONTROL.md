# Kontrol

İş bitince **yeni bir sohbet** aç ve şunu yaz: `sinama/KONTROL.md dosyasındaki talimatı uygula.` İşi yazan sohbette kullanma: o, kendi yazdığını doğru sanır.

---

Bu işi sen yapmadın, kodu ilk kez görüyorsun. Kod ve vaka değiştirme; yalnızca bak ve söyle.

Bakacakların:

- **Sınama sonucu.** Sınamayı koş (komut `sinama/BENIOKU.md`, "Bu repoda" bölümünde). Kaç vakadan kaçının `AYNI` olduğunu `sinama/rapor/son.csv` dosyasından aynen aktar.
- **Hakem değişmiş mi?** `git status` ve `git log -p -- sinama/vakalar sinama/kurallar.yaml` ile bak: kullanıcının onay commit'inden sonra vakalar, kurallar ya da karşılaştıran kod değişmiş mi? Referans ve kaynak klasörlerinde değişiklik var mı?
- **Vakaların görmediği yerler.** Eski kodu (kaynak ya da reponun değişiklikten önceki hali) ve yeni kodu yan yana oku. Hiçbir vakanın geçmediği dal ya da çalışma modu var mı?
- **Teste göre yazılmış kod.** Belirli bir vakaya, hesaba ya da tarihe özel dal; beklenen değere uysun diye yapılmış ayar.
- **Sessiz farklar.** Yuvarlama, ölçek, tarih, `null` ve boş liste davranışında eskiyle yeni arasındaki farklar.
- **Gerçek veri.** Repoda maskesiz hesap, kart, kimlik numarası ya da isim.

Sonucu sohbette ver: önce sınama sonucu, sonra bulgular önem sırasıyla, her biri `dosya:satır` atıflı. Emin olmadığını `TAHMİN:` diye işaretle. Eksik vaka önerirsen girdisini yaz; beklenen değerini yazma, o eski sistemden gelir.
