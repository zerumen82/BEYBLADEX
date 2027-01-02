#!/usr/bin/env bash
# Compila el instalador de BeybladeX.
#
#   1) exporta el juego a un solo .exe (PCK incrustado) con Godot
#   2) publica el instalador C# (self-contained, x64)
#   3) incrusta el juego comprimido (gzip) al final del instalador
#
# Requisitos: Godot 4.8 con las plantillas de exportacion instaladas
# (%APPDATA%/Godot/export_templates/4.8.stable), y dotnet SDK 9.
#
# Uso:  bash tools/installer/build.sh
# Salida:  build/BeybladeX.exe  (portable)  y  build/BeybladeX-Setup.exe  (instalador)

set -e
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
GODOT="${GODOT:-C:/Users/INdaHouse/Desktop/Godot_v4.8-stable_win64_console.exe}"

echo "== 1/3 exportando el juego =="
mkdir -p "$ROOT/build"
"$GODOT" --headless --path "$ROOT/beebladex" --export-release "Windows Desktop" "$ROOT/build/BeybladeX.exe"

echo "== 2/3 compilando el instalador =="
cd "$ROOT/tools/installer"
dotnet publish -c Release -r win-x64 --self-contained true -o ./out

echo "== 3/3 incrustando el juego =="
cd "$ROOT"
python tools/installer/pack.py

echo "OK -> build/BeybladeX-Setup.exe"
