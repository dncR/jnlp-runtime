#!/bin/bash
# JNLP Runtime'ı paket (.pkg) kullanmadan, kaynaktan derleyip kurar.
#
#   scripts/install.sh          → /Applications altına kurar
#   scripts/install.sh --user   → ~/Applications altına kurar (yönetici izni gerekmez)
#
# Varsayılan açıcıyı değiştirmez; o adım için README'ye bakın.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=scripts/config.sh
source "$ROOT/scripts/config.sh"

DEST_DIR="/Applications"
OTHER_DIR="$HOME/Applications"
case "${1:-}" in
	"") ;;
	--user) DEST_DIR="$HOME/Applications"; OTHER_DIR="/Applications" ;;
	-h|--help) sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
	*) echo "Bilinmeyen seçenek: $1" >&2; exit 2 ;;
esac

DEST="$DEST_DIR/$APP_NAME.app"

mkdir -p "$DEST_DIR"
if [ ! -w "$DEST_DIR" ]; then
	echo "Hata: $DEST_DIR klasörüne yazma izni yok." >&2
	echo "Yönetici izni olmadan kurmak için: scripts/install.sh --user" >&2
	exit 1
fi

# Hedefte aynı adda ama bize ait olmayan bir uygulama varsa dokunma.
if [ -e "$DEST" ]; then
	existing_id="$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$DEST/Contents/Info.plist" 2>/dev/null || true)"
	if [ "$existing_id" != "$BUNDLE_ID" ]; then
		echo "Hata: $DEST zaten var ve kimliği farklı ('$existing_id'). Üzerine yazılmadı." >&2
		exit 1
	fi
fi

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

"$ROOT/scripts/build-app.sh" "$STAGE" >/dev/null

rm -rf "$DEST"
/usr/bin/ditto "$STAGE/$APP_NAME.app" "$DEST"
"$LSREGISTER" -f "$DEST"

echo "Kuruldu: $DEST (sürüm $VERSION)"

if [ -e "$OTHER_DIR/$APP_NAME.app" ]; then
	echo
	echo "Uyarı: $OTHER_DIR altında ikinci bir kopya var."
	echo "Hangi kopyanın kullanılacağı belirsiz olmasın diye birini silin."
fi

cat <<'EOF'

Son adım: .jnlp dosyalarının bu uygulamayla açılması için
  1. Finder'da herhangi bir .jnlp dosyasını seçip Cmd+I'ya basın.
  2. "Birlikte aç" bölümünde JNLP Runtime'ı seçin.
  3. "Tümünü Değiştir…" düğmesine basıp onaylayın.
EOF
