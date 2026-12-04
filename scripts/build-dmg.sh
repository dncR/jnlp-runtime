#!/bin/bash
# Sürükle-bırak kurulum için disk görüntüsünü üretir: dist/JNLP-Runtime-<sürüm>.dmg
#
#   scripts/build-dmg.sh
#
# Görüntünün içinde uygulama, /Applications klasörüne bir kısayol ve kısa bir
# kurulum notu bulunur. Kullanıcı uygulamayı kısayolun üzerine sürükler.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=scripts/config.sh
source "$ROOT/scripts/config.sh"

DIST="$ROOT/dist"
DMG="$DIST/JNLP-Runtime-$VERSION.dmg"

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

"$ROOT/scripts/build-app.sh" "$STAGE/dmg" >/dev/null
ln -s /Applications "$STAGE/dmg/Applications"

# Sürükle-bırak kurulumda kurulum sonrası bir ileti gösterilemez; varsayılan
# açıcı adımını görüntünün içindeki bu not hatırlatır.
cat > "$STAGE/dmg/Kurulum.txt" <<EOF
JNLP Runtime $VERSION

1. "JNLP Runtime" simgesini "Applications" klasörünün üzerine sürükleyin.

2. Uygulamalar klasöründen JNLP Runtime'ı bir kez açın.
   macOS uygulamayı engellerse: Sistem Ayarları > Gizlilik ve Güvenlik
   bölümünde "Yine de Aç" düğmesine basın.

3. .jnlp dosyalarının bu uygulamayla açılması için:
   - Finder'da herhangi bir .jnlp dosyasını seçip Cmd+I'ya basın.
   - "Birlikte aç" bölümünde JNLP Runtime'ı seçin.
   - "Tümünü Değiştir…" düğmesine basıp onaylayın.

Kaldırmak için uygulamayı Uygulamalar klasöründen Çöp Sepeti'ne atın.
EOF

mkdir -p "$DIST"
rm -f "$DMG"

/usr/bin/hdiutil create \
	-volname "$APP_NAME" \
	-srcfolder "$STAGE/dmg" \
	-fs HFS+ \
	-format UDZO \
	-quiet \
	"$DMG"

echo "$DMG"
