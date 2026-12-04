#!/bin/bash
# Kurulabilir macOS paketini üretir: dist/JNLP-Runtime-<sürüm>.pkg
#
#   scripts/build-pkg.sh
#
# Paket, JNLP Runtime.app uygulamasını /Applications altına kurar.
# İçinde kurulum öncesi/sonrası çalışan betik yoktur.

set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
# shellcheck source=scripts/config.sh
source "$ROOT/scripts/config.sh"

DIST="$ROOT/dist"
PKG="$DIST/JNLP-Runtime-$VERSION.pkg"

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

"$ROOT/scripts/build-app.sh" "$STAGE/root" >/dev/null

# pkgbuild uygulama paketlerini varsayılan olarak "taşınabilir" işaretler:
# kurulum, diskte aynı kimlikli başka bir kopya bulursa /Applications yerine
# onun üzerine yazar. Bunu kapatıyoruz ki paket her zaman /Applications'a kursun.
/usr/bin/pkgbuild --analyze --root "$STAGE/root" "$STAGE/component.plist" >/dev/null
/usr/libexec/PlistBuddy -c "Set :0:BundleIsRelocatable false" "$STAGE/component.plist"
# Aynı ya da daha eski sürümün yeniden kurulabilmesi için sürüm denetimini kapat.
/usr/libexec/PlistBuddy -c "Set :0:BundleIsVersionChecked false" "$STAGE/component.plist"

mkdir -p "$DIST"
rm -f "$PKG"

/usr/bin/pkgbuild \
	--root "$STAGE/root" \
	--component-plist "$STAGE/component.plist" \
	--install-location /Applications \
	--identifier "$PKG_ID" \
	--version "$VERSION" \
	--ownership recommended \
	"$PKG" >/dev/null

echo "$PKG"
