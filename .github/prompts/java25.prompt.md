---
description: Java 17'den 25'e geçiş için envanter çıkarır ve kalemlere bölünmüş geçiş planı hazırlar. Kod ve build dosyası değiştirmez.
agent: sef
argument-hint: Kapsam (bütün repo ya da modül); varsa bilinen engeller
---

Bu bir `gecis` işi. Şef olarak `gecis` akışını başlat.

Kullanıcının komutla birlikte yazdığı kapsam geçerlidir; yazmadıysa bütün repo.

Bu komut yalnızca planlar: build dosyalarına, bağımlılık sürümlerine ve koda dokunulmaz. Plan kapısından sonra kullanıcının seçtiği her kalem ayrı bir iş olarak yürür.

Sürüm uyumluluğu iddiaları doğrulanmadıysa planda `DOĞRULA:` diye işaretli kalmalı; kapıda bunları ayrı bir liste olarak göster.
