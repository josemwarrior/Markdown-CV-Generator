#!/usr/bin/env bash
# make.sh — Convierte a PDF los .md nuevos o modificados segun staged.csv
# Uso: ./make.sh
# Requiere: pandoc, tectonic, md5 o md5sum

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

SRC_DIR="src"
OUTPUT_DIR="output"
TEMPLATE_DIR=".template"
TEMPLATE="$TEMPLATE_DIR/template.tex"
STAGED="$TEMPLATE_DIR/staged.csv"
ENGINE="tectonic"
COUNT=0
SKIPPED=0
ERRORS=0

if [[ ! -f "$TEMPLATE" ]]; then
  echo "Error: no se encuentra $TEMPLATE en el directorio actual."
  exit 1
fi

mkdir -p "$OUTPUT_DIR" "$TEMPLATE_DIR"

if [[ ! -f "$STAGED" ]]; then
  printf 'nombre archivo,md5\n' > "$STAGED"
fi

hash_file() {
  local file="$1"

  if command -v md5 >/dev/null 2>&1; then
    md5 -q "$file"
  elif command -v md5sum >/dev/null 2>&1; then
    md5sum "$file" | awk '{print $1}'
  else
    echo "Error: no se encuentra md5 ni md5sum en el sistema." >&2
    exit 1
  fi
}

get_saved_hash() {
  local file="$1"

  awk -F',' -v file="$file" '
    NR > 1 && $1 == file { hash = $2 }
    END { if (hash != "") print hash }
  ' "$STAGED"
}

save_hash() {
  local file="$1"
  local hash="$2"
  local tmp

  tmp="$(mktemp "$STAGED.XXXXXX")"

  awk -F',' -v OFS=',' -v file="$file" -v hash="$hash" '
    NR == 1 { print; next }
    $1 == file { print file, hash; updated = 1; next }
    { print }
    END { if (!updated) print file, hash }
  ' "$STAGED" > "$tmp"

  mv "$tmp" "$STAGED"
}

shopt -s nullglob
md_files=("$SRC_DIR"/*.md)

if [[ ${#md_files[@]} -eq 0 ]]; then
  echo "No hay archivos .md en $SRC_DIR."
  exit 0
fi

for md in "${md_files[@]}"; do
  filename="$(basename "$md")"
  pdf="$OUTPUT_DIR/${filename%.md}.pdf"
  md5="$(hash_file "$md")"
  saved_md5="$(get_saved_hash "$filename")"
  reason=""

  if [[ -z "$saved_md5" ]]; then
    reason="sin entrada en staged.csv"
  elif [[ "$md5" != "$saved_md5" ]]; then
    reason="MD5 modificado"
  else
    echo "Saltando: $md -> $pdf (sin cambios)"
    ((SKIPPED+=1))
    continue
  fi

  echo -n "Compilando: $md -> $pdf ($reason) ... "

  if pandoc "$md" -o "$pdf" \
      --template="$TEMPLATE" \
      --pdf-engine="$ENGINE" 2>/dev/null; then
    echo "OK"
    save_hash "$filename" "$md5"
    ((COUNT+=1))
  else
    echo "ERROR"
    ((ERRORS+=1))
  fi
done

echo ""
echo "Completado: $COUNT PDF(s) generados, $SKIPPED sin cambios, $ERRORS error(s)."
