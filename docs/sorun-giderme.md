# Sorun giderme

## Çift tıklayınca JNLP Runtime devreye girmiyor

`.jnlp` dosyalarının varsayılan açıcısı JNLP Runtime olmayabilir. Finder'da
bir `.jnlp` dosyası için `Cmd+I` → "Birlikte aç" bölümüne bakın. Başka bir
uygulama seçiliyse JNLP Runtime'ı seçip **Tümünü Değiştir…** düğmesine basın.

Java güncellemelerinden sonra bu ayar eski haline dönebilir; aynı adımı
yinelemek yeterlidir.

## JNLP Runtime "Birlikte aç" listesinde görünmüyor

Listenin sonundaki "Diğer…" seçeneğiyle `/Applications` (ya da `--user` ile
kurduysanız `~/Applications`) altından elle seçin.

## Uygulama açılıyor ama hata sürüyor

Önce uygulamanın gerçekten JNLP Runtime üzerinden başlayıp başlamadığına
bakın. Uygulama açıkken çalışma dizinini listeleyin:

```bash
lsof -a -d cwd -c java
```

- **Çalışma dizini ev dizininizse** uygulama JNLP Runtime'dan geçmemiştir;
  varsayılan açıcıyı denetleyin (bu belgenin ilk başlığı).
- **Çalışma dizini `/tmp/jnlp-runtime.…` (ya da `/private/tmp/jnlp-runtime.…`)
  ise** JNLP Runtime devrededir ve hata çalışma dizininden kaynaklanmıyordur.
  Sorunu uygulamanın kendi loglarında ve gereksinimlerinde arayın.

## Uygulama dosyalarını bulamıyor ya da çıktıları kayboluyor

Bazı uygulamalar çalışma dizinine göreli yolla dosya okur ya da yazar. JNLP
Runtime ile bu dosyalar ev dizini yerine geçici klasörde aranır ve oraya
yazılır; geçici klasör sonradan silinir. Böyle bir uygulamayı JNLP Runtime
olmadan açmak için dosyaya sağ tıklayıp "Birlikte Aç" menüsünden Java'nın
kendi başlatıcısını (JavaLauncher) seçin.

## macOS uygulamayı ya da kurulum dosyasını engelliyor

Uygulama ve kurulum dosyaları bir Apple geliştirici sertifikasıyla imzalı
değildir. İnternetten indirilen bir kopyada macOS ilk açılışta engeller.

- **`.dmg` ile kurduysanız:** JNLP Runtime'ı Uygulamalar klasöründen bir kez
  doğrudan açın. Uyarı çıkınca Sistem Ayarları → Gizlilik ve Güvenlik
  bölümünde uygulamanın adının yanındaki "Yine de Aç" düğmesine basın.
- **`.pkg` ile kuruyorsanız:** Aynı bölümde paketin adının yanındaki
  "Yine de Aç" düğmesine basın.

Kurulum dosyasını `scripts/build-dmg.sh` ya da `scripts/build-pkg.sh` ile kendi
makinenizde üretirseniz bu uyarı çıkmaz.

## Sürükle-bırak kurulumdan sonra çift tıklayınca bir şey olmuyor

macOS uygulamayı henüz onaylamamış olabilir. JNLP Runtime'ı Uygulamalar
klasöründen bir kez doğrudan açın; bir bilgi penceresi görürseniz uygulama
çalışıyordur. Ardından varsayılan açıcı ayarını denetleyin (bu belgenin ilk
başlığı).

## İki ayrı kopya kurulu

Hem `/Applications` hem `~/Applications` altında kopya varsa macOS'in hangisini
kullanacağı belirsizdir. `scripts/uninstall.sh` ikisini de kaldırır; ardından
tek bir konuma yeniden kurun.

## Tarayıcıdaki bağlantıya tıklayınca hata sürüyor

Bazı siteler dosya indirmek yerine `jnlp://` bağlantısıyla Java Web Start'ı
doğrudan çağırır. JNLP Runtime bu bağlantıları karşılamaz. Mümkünse `.jnlp`
dosyasını indirip çift tıklayarak açın.

## Masaüstündeki kısayollar

Java Web Start, bazı uygulamalar için Masaüstü'ne kısayol oluşturur. Bu
kısayollar JNLP Runtime'dan geçmez. İncelenen ortamda kısayol uygulamayı kök
dizinden (`/`) başlattı ve ev dizinindeki çakışmadan etkilenmedi; kısayolu
kullanmakta bir sakınca görülmedi.

## Geçici klasörler

Her başlatmada `/tmp` altında boş bir `jnlp-runtime.XXXXXX` klasörü oluşur.
macOS bunları kendiliğinden temizler; elle silmenizde de sakınca yoktur.
