#!/bin/sh
# Compiles the translations and creates the installable .plasmoid file.
set -e
cd "$(dirname "$0")"
domain=plasma_applet_studio.hassel.kickofftabs
for po in translate/*.po; do
    lang=$(basename "$po" .po)
    mkdir -p "package/contents/locale/$lang/LC_MESSAGES"
    msgfmt --check -o "package/contents/locale/$lang/LC_MESSAGES/$domain.mo" "$po"
done
version=$(sed -n 's/.*"Version": "\(.*\)".*/\1/p' package/metadata.json)
out="$PWD/kickoff-tabs-$version.plasmoid"
rm -f "$out"
(cd package && zip -qr -X "$out" .)
echo "$out"
