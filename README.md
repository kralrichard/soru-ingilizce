# Soru İngilizcesi

**24.000 gerçek İngilizce soru cümlesi** — hiçbiri kalıptan üretilmedi. Hepsi
[Tatoeba](https://tatoeba.org) açık korpusundan: gerçek insanların günlük hayatta kurduğu
cümleler, Türkçeleri de gerçek insan çevirisi. Sesli telaffuz + telaffuz puanı. İnternetsiz çalışır.

Canlı: https://kralrichard.github.io/soru-ingilizce/

## Cümleler nereden geliyor

Eski sürümde cümleler şablonlardan üretiliyordu ve yapay duruyordu
(*"What makes rent worse?"*). Artık bir **korpus motoru** var: `build.pl`, Tatoeba'nın
İngilizce–Türkçe cümle ve eşleşme dosyalarını indirip süzüyor.

```bash
perl build.pl fetch    # Tatoeba dosyalarını indirir (~37 MB, bir kez)
perl build.pl          # -> data.js
```

Süzgeçten geçme kuralları:

- İngilizce cümle **soru** olacak (`?` ile bitecek), 3–14 kelime, tek cümle, tırnak/işaret
  kirliliği ve `BAĞIRAN` kısaltmalar yok.
- Türkçe çevirisi de **soru cümlesi** olacak — bu, eşleşmenin doğru olduğunun en güçlü işareti.
- Bir cümlenin birden çok çevirisi varsa **en kısası** (en doğrudan karşılık) seçilir.
- Aynı cümle iki kez girmez; aynı Türkçe karşılık en çok 2 kez kullanılır.
- Tatoeba'da cümlelerin çoğu "Tom" ile başlar — **Tom oranı %15 ile sınırlanır**.
- Her kategoriden eşit sayıda, havuzun tamamına yayılarak (adım örneklemesi) seçilir; böylece
  hem tür dengesi hem de tüm zorluk aralığı temsil edilir.

Havuz: 88.761 eşleşen İngilizce soru → süzgeçten geçen **85.944** → seçilen **24.000**.

## Soru türleri

Gerçek cümlelerde tür, cümlenin dilbilgisinden okunuyor:

| Tür | Ne sorar | Örnek |
|---|---|---|
| **Ne / Hangi** | What / Which | *What time does the concert start?* |
| **Nasıl** | How — yol, yöntem, miktar | *How much do police officers make?* |
| **Neden** | Why | *Why didn't you return?* |
| **Kim / Nerede / Ne zaman** | Who / Where / When | *When do they play soccer?* |
| **Rica, izin, teklif** | Can you… / Would you… / May I… | *Can you recommend a good hotel?* |
| **Evet – hayır** | Do / Is / Have… | *Are you lying?* |
| **Eklenti & günlük** | *…değil mi? / …right?* | *You're coming, right?* |

## Sıralama: kolaydan zora

Sorular zorluk puanına göre **kolaydan zora** dizili (32 → 190 puan): puan; kelime sayısı,
uzunluk ve dilbilgisi yükünden (kip/koşul `would, if`, bitmiş zamanlar, yan cümle, iki parçalı
soru, olumsuzluk) hesaplanıyor. Seviye etiketleri bu sıralamanın üçte birlik dilimleri:
**A kolay / B orta / C zor**.

Sıra bozulmadan çeşitlilik: 40'lık bloklar her açılışta kendi içinde karıştırılır. Yani
**ekranı her yenilediğinde aynı zorluk seviyesinden farklı cümleler** çıkar, zorluk akışı bozulmaz.
İlerlemen sıra numarası olarak saklandığı için kaldığın seviyeden devam edersin.

## Kullanım

- **Yukarı kaydır** → sıradaki soru (Shorts gibi). Klavyede `↓` `↑`, okumak için `S`.
- **🔊** normal okur, **🐢** yavaş okur, soruya dokunmak da okur.
- **🎤** telaffuz puanı: soruyu sesli oku, uygulama **yüzde kaçını doğru söylediğini** gösterir,
  yanlış kelimelerin altını çizer ve **kendi sesini geri dinletir**. En iyi puanın saklanır,
  panelde ortalaman görünür. (Puanlama Chrome/Edge'de çalışır; ses kaydı her yerde.)
- **🎬 Filmlerde izle** (PlayPhrase.me) ve **📺 YouGlish'te dinle** — sorunun çekirdek ifadesini
  gerçek film ve video sahnelerinde dinlersin.
- **🇹🇷** Türkçeyi gizler/gösterir, **☆** favoriye ekler.
- **☰** panelinden: arama, soru türü, seviye, telaffuz ortalaması, otomatik okuma,
  *Türkçeyi gizle* (kendin çevir), sadece favoriler, tamamen karıştır.
- Kaldığın sıra, favorilerin, telaffuz puanların ve ayarların cihazda saklanır.

## Yerelde çalıştırma

```powershell
powershell -ExecutionPolicy Bypass -File serve.ps1 -LocalOnly
```

Sonra http://localhost:8137 adresini aç. (Telefondan aynı Wi-Fi üzerinden açmak için
`-LocalOnly` olmadan çalıştır; script gereken tek seferlik komutları yazar.)

## Dosyalar

| Dosya | Ne işe yarar |
|---|---|
| `index.html` | Uygulama (HTML + CSS + JS, tek dosya) |
| `data.js` | 24.000 soru: `[İngilizce, Türkçe, kategori, seviye, zorluk puanı]` — kolaydan zora sıralı |
| `build.pl` | **Korpus motoru**: Tatoeba'yı indirir, süzer, `data.js` üretir (Perl, bağımlılık yok) |
| `sw.js`, `manifest.json` | Çevrimdışı çalışma / telefona kurulabilir uygulama |
| `serve.ps1` | Yerel sunucu (Node/Python gerekmez) |

Veri değişince `index.html` içindeki `data.js?v=` ve `sw.js` içindeki `CACHE` sürümü birlikte
artırılmalı, yoksa güncelleme telefonlara geç ulaşır.

## Kaynak ve lisans

Cümleler ve çeviriler [Tatoeba Projesi](https://tatoeba.org)'nden,
**CC-BY 2.0 FR** lisansıyla alınmıştır.
