# JNLP Runtime

macOS'te `.jnlp` (Java Web Start) dosyalarını ev dizini yerine boş bir geçici
klasörden başlatan küçük bir yardımcı uygulama.

Çift tıklamayla açılan Java Web Start uygulamaları her zaman ev dizininde
çalışır. Bazı uygulamalar bu yüzden ev dizinindeki ilgisiz bir dosya ya da
klasörle ad çakışması yaşar ve hata verir. JNLP Runtime, `.jnlp` dosyalarının
varsayılan açıcısı olarak araya girer ve bu çakışmayı önler.

## Sorun

Java Web Start, çift tıklanan bir `.jnlp` dosyasını **çalışma dizini ev dizini
olacak şekilde** başlatır. Dosyanın diskte nerede durduğu bunu değiştirmez.

Çoğu uygulama için bunun bir önemi yoktur. Ancak bir uygulama (ya da kullandığı
bir kitaplık) ihtiyaç duyduğu dosyayı ya da yerel kütüphaneyi önce çalışma
dizininde, yalın adıyla arıyorsa sorun çıkar:

1. Uygulama çalışma dizininde `ornek` adında bir giriş arar.
2. Ev dizininde aynı adda, uygulamayla ilgisi olmayan bir dosya ya da klasör
   vardır. macOS dosya sistemi büyük/küçük harf ayırmadığı için `Ornek` adlı
   bir giriş de eşleşir.
3. Uygulama aramayı orada keser ve bu girişi kullanmaya çalışır. Asıl dosya
   sistemde doğru yerde kurulu olsa bile ona hiç bakılmaz.

Tipik belirtiler:

- Uygulama çift tıklamayla açıldığında bir bileşeni (sürücü, kütüphane, ayar
  dosyası) bulamadığını ya da yükleyemediğini bildirir.
- Aynı uygulama, Terminal'de başka bir klasörden `javaws` ile başlatıldığında
  sorunsuz çalışır.
- Hata iletisinde bir kütüphane adı için `not a file` gibi bir ifade geçer.

### Örnek

Bir akıllı kart sürücüsü, ayar ve log dosyaları için ev dizininde `~/Akisp11`
adında bir klasör oluşturur. Sürücüyü kullanan bir uygulama kütüphaneyi
`akisp11` adıyla önce çalışma dizininde aradığında bu klasörle eşleşir, klasörü
kütüphane sanıp yüklemeye çalışır ve başarısız olur:

```
dlopen(akisp11, 0x0001): tried: 'akisp11' (not a file) ...
```

Sonuç: okuyucu ve kart sistemde görünür, ama uygulama kartı bulamaz.

Ayrıntılı inceleme: [docs/teknik-analiz.md](docs/teknik-analiz.md)

## Çözüm

JNLP Runtime sorunun kaynağına, yani çalışma dizinine müdahale eder. Çift
tıklanan `.jnlp` dosyasını alır, her başlatma için yeni ve boş bir geçici
klasör açar ve Java Web Start'ı oradan çalıştırır:

```
cd <boş geçici klasör> && /usr/bin/javaws <dosya>
```

- **Çakışma olmaz:** Çalışma dizini boş olduğu için uygulamanın aradığı adla
  eşleşecek bir giriş yoktur; uygulama asıl dosyayı kendi arama sırasıyla
  bulur.
- **Hiçbir şey değiştirilmez:** Java kurulumuna, uygulamaya, sürücülere ve ev
  dizinindeki dosyalara dokunulmaz.
- **Java'nın kendi başlatıcısı kullanılır:** Uygulama yine `javaws` ile açılır;
  Java'nın güvenlik denetimleri ve uyarıları aynen geçerlidir.
- **Geçici klasör özeldir:** Klasöre yalnızca sizin kullanıcınız yazabilir.
- **Sorunsuz uygulamalar etkilenmez:** Çakışma yaşamayan uygulamalar aynı
  şekilde açılır.

## Gereksinimler

- macOS
- Java Web Start içeren bir Java 8 kurulumu (`/usr/bin/javaws` çalışıyor olmalı)
- Kaynaktan derlemek için ek bir araç gerekmez; betikler yalnızca macOS ile
  gelen araçları (`osacompile`, `codesign`, `hdiutil`, `pkgbuild`) kullanır.

## Kurulum

İki kurulum seçeneği vardır; ikisi de aynı uygulamayı `/Applications` altına
yerleştirir. Uygulama başka hiçbir yere dosya koymaz.

| | A) Sürükle-bırak (`.dmg`) | B) Kurulum paketi (`.pkg`) |
|---|---|---|
| Nasıl kurulur | Simge Uygulamalar klasörüne sürüklenir | Kurulum sihirbazı adım adım kurar |
| Yönetici parolası | Yönetici hesabında gerekmez | Gerekir |
| Kimler için | Tek kullanıcı, hızlı kurulum | Sihirbazla kurulum isteyenler, toplu dağıtım |

Kurulum dosyaları depoda tutulmaz; aşağıdaki komutlarla üretilir ve `dist/`
klasörüne yazılır.

### A) Sürükle-bırak (.dmg)

```bash
scripts/build-dmg.sh
```

Komut `dist/JNLP-Runtime-<sürüm>.dmg` dosyasını üretir.

1. `.dmg` dosyasına çift tıklayın.
2. Açılan pencerede **JNLP Runtime** simgesini **Applications** klasörünün
   üzerine sürükleyin.
3. Disk görüntüsünü çıkarın.

Aynı adımlar görüntünün içindeki `Kurulum.txt` dosyasında da yazar.

### B) Kurulum paketi (.pkg)

```bash
scripts/build-pkg.sh
```

Komut `dist/JNLP-Runtime-<sürüm>.pkg` dosyasını üretir. Dosyaya çift tıklayıp
kurulum adımlarını izleyin.

### İmza uyarısı

Uygulama ve kurulum dosyaları bir Apple geliştirici sertifikasıyla imzalı
değildir. Dosyaları kendi makinenizde ürettiyseniz doğrudan açılır.
İnternetten indirilmiş bir kopyada macOS ilk açılışta engeller:

- **`.dmg` ile kurulumda** engellenen uygulamanın kendisidir. Kurulumdan sonra
  JNLP Runtime'ı Uygulamalar klasöründen bir kez doğrudan açın; uyarı çıkınca
  Sistem Ayarları → Gizlilik ve Güvenlik bölümündeki "Yine de Aç" düğmesine
  basın.
- **`.pkg` ile kurulumda** engellenen paket dosyasıdır. Aynı bölümdeki
  "Yine de Aç" düğmesiyle paketi açın.

### Son adım: varsayılan açıcıyı seçin

Hangi seçenekle kurarsanız kurun, `.jnlp` dosyalarının varsayılan açıcısı
kendiliğinden değişmez. Bir kez elle seçmeniz gerekir:

1. Finder'da herhangi bir `.jnlp` dosyasını seçip `Cmd+I` ile Bilgi Ver
   penceresini açın.
2. "Birlikte aç" bölümünde **JNLP Runtime**'ı seçin.
3. **Tümünü Değiştir…** düğmesine basıp onaylayın.

## Kullanım

Varsayılan açıcı seçildikten sonra yapılacak bir şey yoktur: `.jnlp` dosyasına
çift tıklamanız yeterlidir. Dosyayı uygulama simgesinin üzerine sürükleyip
bırakmak da aynı işi görür.

## Kaldırma

**JNLP Runtime**'ı Uygulamalar klasöründen Çöp Sepeti'ne atın. Uygulama
kaldırıldığında `.jnlp` dosyaları yeniden Java'nın kendi başlatıcısıyla açılır.

Depo elinizdeyse aynı işi betik de yapar:

```bash
scripts/uninstall.sh
```

Neyin silineceğini önceden görmek için `scripts/uninstall.sh --dry-run`.

## Kaynaktan kurulum (geliştiriciler için)

Kurulum dosyası üretmeden, uygulamayı doğrudan derleyip kurmak için:

```bash
scripts/install.sh
```

Uygulamayı `/Applications` altına kopyalar. Yalnızca kendi kullanıcınıza
(`~/Applications`) kurmak için `scripts/install.sh --user`. Varsayılan açıcı
adımı bu yolda da elle yapılır.

## Sınırlar

- Yalnızca çalışma dizininden kaynaklanan hataları çözer. Bir `.jnlp` başka bir
  nedenle açılmıyorsa etkisi olmaz.
- Çalışma dizinine göreli yolla dosya okuyan ya da yazan bir uygulama, bu
  dosyaları ev dizini yerine geçici klasörde arar ve oraya yazar. Böyle bir
  uygulamada JNLP Runtime istenmeyen sonuç verebilir.
- Yalnızca `.jnlp` dosyalarını karşılar; tarayıcıdaki `jnlp://` bağlantılarını
  karşılamaz.
- Terminalde ev dizinindeyken elle `javaws` çalıştırırsanız çakışma yine
  oluşur.
- Bir Java güncellemesi `.jnlp` ilişkilendirmesini geri alırsa "varsayılan
  açıcıyı seçin" adımını yinelemeniz gerekir.
- Her başlatmada `/tmp` altında boş bir `jnlp-runtime.XXXXXX` klasörü oluşur;
  macOS bunları kendiliğinden temizler.

Sık karşılaşılan durumlar için: [docs/sorun-giderme.md](docs/sorun-giderme.md)

## Test durumu

Ortam: macOS 26.7 (Apple Silicon), Oracle Java 8u513.

| Durum | Sonuç |
|---|---|
| Ev dizinindeki bir klasörle ad çakışması yaşayan uygulama | Çift tıklamadaki hata giderildi |
| Çakışma yaşamayan ikinci bir uygulama | Sorunsuz açıldı |
| `scripts/install.sh` ile kurulum | Denendi |
| `.dmg` ile sürükle-bırak kurulum | Görüntü içeriği ve uygulama imzası doğrulandı; sürükleyerek kurulum henüz denenmedi |
| `.pkg` paketinin Installer ile kurulumu | Paket içeriği doğrulandı; kurulumun kendisi henüz denenmedi |
| İnternetten indirilmiş kopyada imza uyarısı adımları | Denenmedi |
| Intel Mac | Denenmedi |

## Depo yapısı

```
src/JNLP-Runtime.applescript   Uygulamanın kaynağı
scripts/config.sh              Ortak ayarlar (ad, kimlik, sürüm)
scripts/build-app.sh           Uygulamayı derler ve imzalar
scripts/build-dmg.sh           Sürükle-bırak disk görüntüsünü üretir (dist/)
scripts/build-pkg.sh           Kurulum paketini üretir (dist/)
scripts/install.sh             Kaynaktan doğrudan kurulum
scripts/uninstall.sh           Kaldırma
docs/                          Teknik analiz ve sorun giderme
VERSION                        Sürüm numarası
LICENSE                        Lisans metni
```

## Lisans

[MIT](LICENSE)

## English summary

On macOS, Java Web Start launches double-clicked `.jnlp` files with the user's
home directory as the working directory. An application that looks up a file
or native library by its bare name in the working directory first can match an
unrelated file or folder of the same name in the home directory (the file
system is case-insensitive) and fail, even though the real file is installed
correctly elsewhere. JNLP Runtime is a small AppleScript app that, once set as
the default opener for `.jnlp` files, launches `javaws` from a fresh, empty
temporary folder instead. Two install options are provided: a drag-and-drop
disk image (`scripts/build-dmg.sh`) and an installer package
(`scripts/build-pkg.sh`). Neither is signed with an Apple developer
certificate, so a downloaded copy must be allowed once under System Settings →
Privacy & Security.
