#!/bin/bash
# Betiklerin ortak ayarları. Doğrudan çalıştırılmaz; diğer betikler "source" eder.
# ROOT değişkeni çağıran betik tarafından tanımlanmış olmalıdır.

APP_NAME="JNLP Runtime"

# Uygulama kimliği. macOS, ".jnlp dosyalarını şununla aç" tercihini bu kimliğe
# bağlar; değiştirirseniz varsayılan açıcıyı yeniden seçmeniz gerekir.
BUNDLE_ID="${JNLP_RUNTIME_BUNDLE_ID:-local.jnlp-runtime}"
PKG_ID="$BUNDLE_ID.pkg"

# .jnlp dosyalarının macOS'teki tür kimliği.
JNLP_UTI="com.sun.java-web-start"

VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION")"

LSREGISTER="/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister"
