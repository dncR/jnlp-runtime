#!/bin/bash
# JNLP Runtime.app uygulamasını verilen klasöre derler.
#
#   scripts/build-app.sh <çıktı-klasörü>
#
# Adımlar: AppleScript kaynağını derle, Info.plist'i .jnlp dosya türü için
# düzenle, yerel (ad-hoc) imzala. Çıktı: <çıktı-klasörü>/JNLP Runtime.app
#
# Not: Derlenen uygulamayı depo klasörünün içine bırakmayın. Aynı kimlikli
# ikinci bir kopya, hangi kopyanın .jnlp dosyalarını açacağını belirsiz
# hale getirebilir. build-dmg.sh, build-pkg.sh ve install.sh bu yüzden geçici
# klasör kullanır.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=scripts/config.sh
source "$ROOT/scripts/config.sh"

OUT_DIR="${1:?kullanım: scripts/build-app.sh <çıktı-klasörü>}"
APP="$OUT_DIR/$APP_NAME.app"
PLIST="$APP/Contents/Info.plist"
PB=/usr/libexec/PlistBuddy

# Anahtar varsa günceller, yoksa ekler.
plist_set() { # <anahtar> <tür> <değer>
	"$PB" -c "Set :$1 $3" "$PLIST" 2>/dev/null || "$PB" -c "Add :$1 $2 $3" "$PLIST"
}

mkdir -p "$OUT_DIR"
rm -rf "$APP"

# osacompile başarılı olduğunda da stderr'e bir imza bilgisi yazar; çıktıyı
# yalnızca hata durumunda göster.
if ! osa_out="$(/usr/bin/osacompile -o "$APP" "$ROOT/src/JNLP-Runtime.applescript" 2>&1)"; then
	echo "$osa_out" >&2
	exit 1
fi

plist_set CFBundleIdentifier string "$BUNDLE_ID"
plist_set CFBundleName string "'$APP_NAME'"
plist_set CFBundleShortVersionString string "$VERSION"
plist_set CFBundleVersion string "$VERSION"

# osacompile uygulamayı "her dosyayı kabul eden" bir droplet olarak üretir.
# Bunu yalnızca .jnlp dosyalarını kabul edecek şekilde değiştiriyoruz.
# LSHandlerRank=Alternate: kurulum varsayılan açıcıyı kendiliğinden değiştirmez;
# seçimi kullanıcı Finder'dan yapar.
"$PB" -c "Delete :CFBundleDocumentTypes" "$PLIST" 2>/dev/null || true
"$PB" -c "Add :CFBundleDocumentTypes array" "$PLIST"
"$PB" -c "Add :CFBundleDocumentTypes:0 dict" "$PLIST"
"$PB" -c "Add :CFBundleDocumentTypes:0:CFBundleTypeName string 'Java Web Start (JNLP)'" "$PLIST"
"$PB" -c "Add :CFBundleDocumentTypes:0:CFBundleTypeRole string Viewer" "$PLIST"
"$PB" -c "Add :CFBundleDocumentTypes:0:LSHandlerRank string Alternate" "$PLIST"
"$PB" -c "Add :CFBundleDocumentTypes:0:LSItemContentTypes array" "$PLIST"
"$PB" -c "Add :CFBundleDocumentTypes:0:LSItemContentTypes:0 string $JNLP_UTI" "$PLIST"
"$PB" -c "Add :CFBundleDocumentTypes:0:CFBundleTypeExtensions array" "$PLIST"
"$PB" -c "Add :CFBundleDocumentTypes:0:CFBundleTypeExtensions:0 string jnlp" "$PLIST"

# osacompile şablonu kamera, mikrofon, kişiler gibi izinler için açıklama
# metinleri ekler. Uygulama bu izinlerin hiçbirini kullanmaz; yanıltıcı
# olmaması için hepsini kaldırıyoruz.
for key in $(/usr/bin/plutil -p "$PLIST" | sed -n 's/^  "\([A-Za-z]*UsageDescription\)" => .*/\1/p'); do
	/usr/bin/plutil -remove "$key" "$PLIST"
done

/usr/bin/plutil -lint "$PLIST" >/dev/null

# Info.plist değiştiği için osacompile'ın imzası geçersiz kaldı; yeniden imzala.
# Başarısız olursa aşağıdaki doğrulama adımı hatayı gösterir.
/usr/bin/xattr -cr "$APP"
/usr/bin/codesign --force --deep --sign - "$APP" >/dev/null 2>&1 || true
/usr/bin/codesign --verify --strict "$APP"

echo "$APP"
