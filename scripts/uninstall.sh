#!/bin/bash
# JNLP Runtime'ı kaldırır.
#
#   scripts/uninstall.sh            → uygulamayı kaldırır
#   scripts/uninstall.sh --dry-run  → yalnızca ne yapacağını yazar, bir şey silmez
#
# /Applications ve ~/Applications altındaki kopyaları siler. Yalnızca kimliği
# bu projeye ait olan uygulamaya dokunur.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=scripts/config.sh
source "$ROOT/scripts/config.sh"

DRY_RUN=0
case "${1:-}" in
	"") ;;
	--dry-run) DRY_RUN=1 ;;
	-h|--help) sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
	*) echo "Bilinmeyen seçenek: $1" >&2; exit 2 ;;
esac

found=0
for dir in "/Applications" "$HOME/Applications"; do
	app="$dir/$APP_NAME.app"
	[ -e "$app" ] || continue

	existing_id="$(/usr/libexec/PlistBuddy -c "Print :CFBundleIdentifier" "$app/Contents/Info.plist" 2>/dev/null || true)"
	if [ "$existing_id" != "$BUNDLE_ID" ]; then
		echo "Atlandı: $app (kimliği farklı: '$existing_id')"
		continue
	fi

	found=1
	if [ "$DRY_RUN" -eq 1 ]; then
		echo "Silinecek: $app"
		continue
	fi
	if [ ! -w "$dir" ]; then
		echo "Hata: $dir klasörüne yazma izni yok; $app silinemedi." >&2
		exit 1
	fi
	"$LSREGISTER" -u "$app" 2>/dev/null || true
	rm -rf "$app"
	echo "Silindi: $app"
done

if [ "$found" -eq 0 ]; then
	echo "Kurulu bir JNLP Runtime bulunamadı."
	exit 0
fi

# .pkg ile kurulduysa macOS bir kurulum kaydı tutar; silmek yönetici izni ister.
if /usr/sbin/pkgutil --pkg-info "$PKG_ID" >/dev/null 2>&1; then
	echo
	echo "Paket kurulum kaydını da silmek için:"
	echo "  sudo pkgutil --forget $PKG_ID"
fi

if [ "$DRY_RUN" -eq 0 ]; then
	cat <<'EOF'

.jnlp dosyaları artık yeniden Java'nın kendi başlatıcısıyla açılır.
Açılmazsa Finder'da bir .jnlp dosyası için Cmd+I → "Birlikte aç" → "Tümünü Değiştir…"
adımlarıyla Java Web Start'ı yeniden seçin.
EOF
fi
