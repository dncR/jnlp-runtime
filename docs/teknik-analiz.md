# Teknik analiz

Bu belge, JNLP Runtime'ın ele aldığı sorunun nasıl oluştuğunu, nasıl
doğrulandığını ve çözümün neden bu şekilde seçildiğini anlatır.

## Özet

- Java Web Start, çift tıklanan `.jnlp` dosyalarını çalışma dizini ev dizini
  olacak şekilde başlatır.
- Dosya ya da kütüphaneleri önce çalışma dizininde, yalın adla arayan
  uygulamalar ev dizinindeki aynı adlı ilgisiz bir girişle eşleşebilir.
- Uygulama yanlış girişi kullanmaya çalışır ve hata verir.
- JNLP Runtime uygulamayı boş bir geçici klasörden başlatarak eşleşmeyi
  olanaksız kılar.

## Java Web Start'ın çalışma dizini

Aynı `.jnlp` dosyası farklı yollarla başlatılıp Java sürecinin çalışma dizini
ölçüldü:

| Başlatma şekli | Çalışma dizini |
|---|---|
| Finder'da çift tıklama (`open dosya.jnlp`) | Ev dizini |
| Terminalde ev dizinindeyken `javaws dosya.jnlp` | Ev dizini |
| Terminalde başka bir klasördeyken `javaws dosya.jnlp` | O klasör |
| Java'nın Masaüstü'ne koyduğu uygulama kısayolu | `/` |
| JNLP Runtime | `/tmp/jnlp-runtime.XXXXXX` |

İki sonuç önemlidir:

- `.jnlp` dosyasının diskteki konumu çalışma dizinini etkilemez. Dosya
  `~/Downloads` içinde de olsa çift tıklamada süreç ev dizininde başlar.
- Terminalden başlatıldığında çalışma dizini, komutun verildiği klasördür.
  Hatanın "Terminal'den çalışıyor, çift tıklamayla çalışmıyor" biçiminde
  görünmesinin nedeni budur.

## Çakışma nasıl oluşur

Hata üç koşulun birleşimidir:

1. **Çalışma dizini ev dizinidir.** Çift tıklamada her zaman böyledir.
2. **Uygulama önce çalışma dizinine bakar.** İhtiyaç duyduğu dosyayı ya da
   kütüphaneyi yalın adıyla çalışma dizininde arar ve bulduğunu sandığı anda
   aramayı keser.
3. **Ev dizininde aynı adda bir giriş vardır.** macOS'in varsayılan dosya
   sistemi (APFS) büyük/küçük harf ayırmadığı için adların yalnızca harf
   büyüklüğü bakımından farklı olması eşleşmeyi engellemez.

İncelenen vakada kütüphane arama sırası şöyleydi:

1. Çalışma dizininde kütüphanenin **yalın adıyla** bir giriş var mı? Varsa bu
   ad doğrudan kullanılır. Denetim yalnızca "var mı" diye bakar; dosya mı
   klasör mü ayırt etmez.
2. Yoksa Java'nın kütüphane arama yolundaki (`java.library.path`) klasörlerde
   platforma uygun adla aranır.
3. Yoksa bilinen sabit klasörlerde aranır.

Ev dizininde aynı adda bir giriş olduğunda arama 1. adımda biter; 2. ve 3.
adımlardaki doğru konumlara hiç bakılmaz. Bu yüzden asıl dosyanın kurulu ve
sağlam olması sonucu değiştirmez.

## Örnek vaka: akıllı kart sürücüsü

- Bir akıllı kart sürücüsü, kütüphanesini `/usr/local/lib/libakisp11.dylib`
  olarak kurar ve her yüklendiğinde ev dizininde ayar ve log dosyaları için
  `~/Akisp11` klasörünü oluşturur.
- Sürücüyü kullanan uygulama kütüphaneyi `akisp11` adıyla arar.
- Çalışma dizini ev dizini olduğunda `akisp11` sorgusu `~/Akisp11` klasörüyle
  eşleşir ve uygulama bu adı doğrudan yüklemeye çalışır.

Sistem yükleyicisi bir klasörü kütüphane olarak yükleyemez:

```
dlopen(akisp11, 0x0001): tried: 'akisp11' (not a file), ...
```

Kullanıcının gördüğü sonuç: okuyucu ve kart sistemde tanınır, ama uygulama
kartı bulamadığını bildirir.

Uygulama boş bir klasörden başlatıldığında aynı arama 3. adıma kadar ilerler,
kütüphaneyi `/usr/local/lib` içinde bulur ve kart tanınır.

Bu vaka, hatanın neden "bir gün kendiliğinden başladığını" da açıklar: çakışan
klasör, sürücü ilk kez yüklendiğinde oluşur. O ana kadar uygulama çift
tıklamayla da çalışır.

## Kendi ortamınızda doğrulama

Çalışan Java Web Start uygulamasının çalışma dizinini görmek için:

```bash
lsof -a -d cwd -c java
```

Çakışmayı sınamak için aynı `.jnlp` dosyasını boş bir klasörden başlatın:

```bash
cd "$(mktemp -d)" && javaws /yol/dosya.jnlp
```

Uygulama bu şekilde çalışıyor, çift tıklamayla çalışmıyorsa sorun çalışma
dizini kaynaklıdır ve JNLP Runtime onu giderir.

Hata iletisinde bir ad geçiyorsa ev dizininde aynı adda bir giriş olup
olmadığına bakın (büyük/küçük harf ayırmadan):

```bash
ls -a ~ | grep -i '<ad>'
```

## Değerlendirilip seçilmeyen çözümler

- **Çakışan girişi silmek ya da yeniden adlandırmak:** Girişi oluşturan yazılım
  onu yeniden oluşturabilir ya da ona ihtiyaç duyabilir. Ayrıca her çakışma
  için ayrı ayrı yapılması gerekir.
- **Asıl dosya için başka konumlara sembolik bağ koymak:** Arama çalışma
  dizininde kesildiği için bu konumlara hiç bakılmaz; etkisi olmaz.
- **`.jnlp` dosyasını başka bir klasöre taşımak:** Dosyanın konumu çalışma
  dizinini etkilemez.
- **Her seferinde Terminal'den başlatmak:** Çalışır, ama her kullanımda komut
  yazmayı gerektirir.
- **Java'nın `javaws` komutunu sarmalamak:** `/usr/bin/javaws` sistem korumalı
  bir dosyadır; değiştirilemez.

Çalışma dizinini değiştirmek, bu seçeneklerin aksine tek bir noktadan ve
çakışan adın ne olduğundan bağımsız olarak çalışır.

## Kalıcı düzeltme

Asıl hata, çalışma dizinine güvenen arama mantığındadır: uygulamalar dosya ve
kütüphanelerini tam yolla bulmalı, çalışma dizinindeki bir girişi kullanmadan
önce en azından dosya olup olmadığını denetlemelidir. Bu düzeltme ilgili
uygulamanın ya da kitaplığın geliştiricisinin tarafındadır. JNLP Runtime,
kullanıcı tarafında uygulanabilen bir geçici çözümdür.

## İncelenen ortam

- macOS 26.7, Apple Silicon (arm64), APFS (büyük/küçük harf ayırmayan)
- Oracle Java 8u513 (arm64), Java Web Start dahil
- Akıllı kart sürücüsü kullanan bir Java Web Start uygulaması
