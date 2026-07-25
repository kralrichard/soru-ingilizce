# Soru İngilizcesi

**20.000 İngilizce soru** — hepsi *takip sorusu*: bir hikâyeyi derinleştiren, netleştiren ve
eksik bilgiyi ortaya çıkaran sorular. Sesli telaffuz + Türkçe anlam. İnternetsiz çalışır.

Canlı: https://kralrichard.github.io/soru-ingilizce/

## Soru türleri

| Tür | Ne yapar | Örnek |
|---|---|---|
| **Açıklayıcı** | Belirsiz ifadeyi netleştirir | *What exactly do you mean by crisis?* — Kriz derken tam olarak neyi kastediyorsun? |
| **Derinleştirici** | Olayın nedenini ve ayrıntılarını açar | *How long did the crisis last?* — Kriz ne kadar sürdü? |
| **Anahtar** | Hikâye için en kritik eksik bilgiyi bulur | *Did you take your medication regularly during the trip?* — Yolculuk sırasında ilaçlarını düzenli kullandın mı? |
| **Tanısal** | Olası nedenleri ayırt eder | *Did the excessive sleepiness start after you changed your medication?* — Aşırı uyku ilaç değişikliğinden sonra mı başladı? |
| **Keşif** | Duygu, düşünce ve yaşantıyı ortaya çıkarır | *What did you lose when the move happened?* — Taşınma olduğunda ne kaybettin? |
| **Hikâye çözümleme** | Hikâyeyi baştan sona çözümler | *Where does the story of your breakup really begin?* — Ayrılığının hikâyesi asıl nerede başlıyor? |
| **Kritik bilgi** | Kritik bilgiyi çıkarır | *What is the exact date the illness started?* — Hastalık tam olarak hangi tarihte başladı? |

Her türden ~2.857 soru (toplam 20.000), üç uzunluk seviyesi (A kısa / B orta / C uzun).

## Kullanım

- **Yukarı kaydır** → sıradaki soru (Shorts gibi). Klavyede `↓` `↑`, okumak için `S`.
- **🔊** normal okur, **🐢** yavaş okur, soruya dokunmak da okur.
- **🇹🇷** Türkçeyi gizler/gösterir, **☆** favoriye ekler.
- **☰** panelinden: arama, soru türü, seviye, otomatik okuma, *Türkçeyi gizle* (kendin çevir),
  sadece favoriler, karıştır.
- Kaldığın soru, favorilerin ve ayarların cihazda saklanır.

## Yerelde çalıştırma

```powershell
powershell -ExecutionPolicy Bypass -File serve.ps1 -LocalOnly
```

Sonra http://localhost:8137 adresini aç. (Telefondan aynı Wi-Fi üzerinden açmak için
`-LocalOnly` olmadan çalıştır; script gereken tek seferlik komutları yazar.)

## Veri nasıl üretiliyor

`data.js` elle yazılmadı, `gen.pl` üretiyor:

```bash
perl gen.pl        # -> data.js (20.000 satır)
```

- 7 kategori × ~40 cümle kalıbı, kalıplardaki boşluklar konu (115), belirti (36), kişi (35),
  duygu (35) ve zaman (35) listelerinden dolduruluyor.
- Türkçe çeviriler **çekimli** üretiliyor: ünlü uyumu, ünsüz yumuşaması (*ilaç → ilacı*),
  iyelik ve durum ekleri, `hayal/alkol/şefkat` gibi ince ek alan alıntı kelimeler ve
  soru ekinin uyumu (*mı/mi/mu/mü*) kod içinde çözülüyor.
- Anlamsız eşleşmeler engelli: "ne kadar sürdü / sırasında" gibi kalıplar yalnızca olay
  niteliğindeki konularla eşleşiyor.
- Aynı cümle iki kez üretilmiyor; sonuç 7 kategoriye eşit dağıtılıyor.

## Dosyalar

| Dosya | Ne işe yarar |
|---|---|
| `index.html` | Uygulama (HTML + CSS + JS, tek dosya) |
| `data.js` | 20.000 soru: `[İngilizce, Türkçe, kategori, seviye]` |
| `gen.pl` | Soru üretici (Perl, bağımlılık yok) |
| `sw.js`, `manifest.json` | Çevrimdışı çalışma / telefona kurulabilir uygulama |
| `serve.ps1` | Yerel sunucu (Node/Python gerekmez) |
