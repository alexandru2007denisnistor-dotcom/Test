#!/usr/bin/env bash
# Baut die APK aus der Web-App in ../fahrwerk. Braucht JDK 17+ und ein Android-SDK (ANDROID_HOME).
set -euo pipefail
cd "$(dirname "$0")"
OUT=app/build/www-assets/www
rm -rf app/build/www-assets && mkdir -p "$OUT/img"
cp ../fahrwerk/img/* "$OUT/img/"
cp -r www/fonts www/fonts.css "$OUT/"
# Google-Fonts-Links durch die lokalen Schriften ersetzen, damit die App offline läuft
python3 - "$OUT/index.html" <<'PY'
import re,sys
s=open('../fahrwerk/index.html',encoding='utf-8').read()
s=re.sub(r'<link rel="preconnect"[^>]*>\n','',s)
s=re.sub(r'<link href="https://fonts.googleapis.com[^>]*>','<link href="fonts.css" rel="stylesheet">',s)
open(sys.argv[1],'w',encoding='utf-8').write(s)
PY
echo "sdk.dir=${ANDROID_HOME:?ANDROID_HOME setzen}" > local.properties
gradle --no-daemon -q assembleDebug
mkdir -p release && cp app/build/outputs/apk/debug/app-debug.apk release/Fahrwerk-Setup.apk
echo "Fertig: android/release/Fahrwerk-Setup.apk"
