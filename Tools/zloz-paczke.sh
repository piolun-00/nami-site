#!/bin/bash
# Składa paczkę do wgrania na serwer — wyłącznie to, czego używa strona.
#
#   ./Tools/zloz-paczke.sh
#
# Wynik: ~/Downloads/nami_prductions-website.zip oraz rozpakowany podgląd
# obok, żeby dało się zajrzeć, co dokładnie poleci na serwer.
# Nazwę zmienia się w zmiennej NAZWA poniżej.

set -e
PROJEKT="$(cd "$(dirname "$0")/.." && pwd)"
NAZWA="nami_prductions-website"
CEL="$HOME/Downloads/$NAZWA"
ZIP="$HOME/Downloads/$NAZWA.zip"

rm -rf "$CEL" "$ZIP"
mkdir -p "$CEL/Images/Slider/web" "$CEL/Typefaces"

cd "$PROJEKT"

# --- kod i pliki towarzyszące ---
cp index.html style.css script.js robots.txt LICENSE "$CEL/"
cp .htaccess "$CEL/"

# --- grafika stała ---
cp Images/favicon.svg Images/nami--logo.svg Images/nami--open-graph.png "$CEL/Images/"

# --- zdjęcia: tylko te trzy warianty, które woła srcset ---
cp Images/Slider/web/*--xs.webp Images/Slider/web/*--sm.webp Images/Slider/web/*--md.webp "$CEL/Images/Slider/web/"

# --- fonty: tylko podzbiory, które woła style.css ---
cp Typefaces/UniversNextPro-Medium-latin.woff2 \
   Typefaces/UniversNextPro-HeavyCond-latin.woff2 "$CEL/Typefaces/"

# --- śmieci systemowe ---
find "$CEL" -name '.DS_Store' -delete

# Pakujemy ZAWARTOŚĆ katalogu, nie sam katalog — dzięki temu po
# rozpakowaniu na serwerze pliki lądują od razu w katalogu strony,
# a nie w podfolderze.
cd "$CEL"
zip -rq "$ZIP" . -x '*.DS_Store'

echo "Paczka: $ZIP"
echo "Podgląd zawartości: $CEL"
echo
echo "Waga: $(du -sh "$ZIP" | cut -f1)   |   po rozpakowaniu: $(du -sh "$CEL" | cut -f1)"
echo "Plików: $(find "$CEL" -type f | wc -l | tr -d ' ')"
echo
echo "Zawartość:"
cd "$CEL" && find . -type f | sed 's|^\./||' | awk -F/ '{if (NF==1) print "  "$0; else print "  "$1"/"(NF>2?$2"/…":"…")}' | sort -u
