#!/bin/sh
# Syntax of every file, the locales, then the tooltip simulation (French client).
set -e
cd "$(dirname "$0")/.."
for f in *.lua tests/*.lua; do luac -p "$f"; done
echo "syntax OK"
lua tests/locales.lua
lua tests/mock.lua . frFR >/dev/null
for loc in enUS deDE esES esMX itIT ptBR ruRU koKR zhCN zhTW; do lua tests/mock.lua . $loc smoke >/dev/null; done
