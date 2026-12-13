#!/usr/bin/env bash
# Checks e-invoices: *xrechnung*.xml against XRechnung 3.0 and *peppol*.xml against Peppol BIS
# Billing 3.0 with KoSIT's validator, the reference tool for German e-invoices, and *.pdf as
# ZUGFeRD (PDF/A-3 and the XML inside) with Mustang, which uses veraPDF.
# Fails when any file is rejected. The server tests write the files:
#   EINVOICE_SAMPLES=<directory> vendor/bin/pest tests/Feature/EInvoiceTest.php
#   scripts/validate-einvoices.sh <directory>
# Uses Java when it's installed, otherwise a Java container.
set -euo pipefail

VALIDATOR=1.6.3
XRECHNUNG=xrechnung-3.0.2-validator-configuration-2026-08-31
XRECHNUNG_RELEASE=v2026-08-31
BIS=3.0.21
MUSTANG=2.27.0

files=$(realpath "${1:?Usage: scripts/validate-einvoices.sh <directory>}")
cache="${XDG_CACHE_HOME:-$HOME/.cache}/siteline-kosit"
mkdir -p "$cache"

fetch() { # url, file
  [ -e "$cache/$2" ] || curl -fsSL -o "$cache/$2" "$1"
}
fetch "https://github.com/itplr-kosit/validator/releases/download/v$VALIDATOR/validator-$VALIDATOR-standalone.jar" "validator-$VALIDATOR.jar"
fetch "https://github.com/itplr-kosit/validator-configuration-xrechnung/releases/download/$XRECHNUNG_RELEASE/$XRECHNUNG.zip" "$XRECHNUNG.zip"
fetch "https://github.com/itplr-kosit/validator-configuration-bis/releases/download/release-$BIS/validation-configuration-bis-$BIS.zip" "bis-$BIS.zip"
fetch "https://github.com/ZUGFeRD/mustangproject/releases/download/core-$MUSTANG/Mustang-CLI-$MUSTANG.jar" "mustang-$MUSTANG.jar"
[ -d "$cache/$XRECHNUNG" ] || unzip -q -d "$cache/$XRECHNUNG" "$cache/$XRECHNUNG.zip"
[ -d "$cache/bis-$BIS" ] || unzip -q -d "$cache/bis-$BIS" "$cache/bis-$BIS.zip"

if command -v java >/dev/null; then
  java=(java)
else
  java=(docker run --rm -u "$(id -u):$(id -g)" -v "$cache:$cache" -v "$files:$files" eclipse-temurin:21-jre java)
fi

validate() { # configuration, files...
  local configuration=$cache/$1
  shift
  "${java[@]}" -jar "$cache/validator-$VALIDATOR.jar" -s "$configuration/scenarios.xml" -r "$configuration" -o "$files/reports" "$@"
}

shopt -s nullglob
xrechnung=("$files"/*xrechnung*.xml)
peppol=("$files"/*peppol*.xml)
pdfs=("$files"/*.pdf)
if [ ${#xrechnung[@]} -eq 0 ] || [ ${#peppol[@]} -eq 0 ] || [ ${#pdfs[@]} -eq 0 ]; then
  echo "No XRechnung, Peppol or PDF files in $files." >&2
  exit 1
fi
validate "$XRECHNUNG" "${xrechnung[@]}"
validate "bis-$BIS" "${peppol[@]}"

mkdir -p "$files/reports"
for pdf in "${pdfs[@]}"; do
  report="$files/reports/$(basename "$pdf" .pdf)-mustang.xml"
  # Mustang answers non-zero when the PDF or its XML is invalid; the report says why.
  if "${java[@]}" -jar "$cache/mustang-$MUSTANG.jar" --no-notices --action validate --source "$pdf" > "$report" 2>/dev/null; then
    echo "$(basename "$pdf"): valid ZUGFeRD (PDF/A-3 and XML)"
  else
    echo "$(basename "$pdf"): invalid, see $report" >&2
    grep -o '<error[^>]*>[^<]*\|isCompliant="false"[^>]*' "$report" >&2 || true
    exit 1
  fi
done
