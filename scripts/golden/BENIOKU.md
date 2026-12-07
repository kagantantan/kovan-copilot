# scripts/golden/

Golden vakalarını seçen ve çıkaran sorgular ve script'ler. `migration-golden` yazar, **kullanıcı koşar**.

Faz 2a bitince bu dosyada şunlar olur: her script'in ne seçtiği, hangi araçla ve hangi sırayla koşulacağı, çıktının `golden/` altında nereye konacağı.

- Yalnızca `SELECT`. Veriyi değiştiren ya da şema değiştiren ifade yok.
- Deterministik: aynı girdiyle iki koşum aynı çıktıyı verir.
- Bağlantı bilgisi, kullanıcı adı, parola bu klasöre yazılmaz.
