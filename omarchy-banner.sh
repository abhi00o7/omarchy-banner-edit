#!/usr/bin/env bash
# Set the Omarchy screensaver to your own text, in the Omarchy lettering.
#   omarchy-banner.sh "Your Name"       one line
#   omarchy-banner.sh "Hello" "World"   one line per argument
#   omarchy-banner.sh --restore         back to the Omarchy logo
set -euo pipefail

file="$HOME/.config/omarchy/branding/screensaver.txt"

die() { echo "Error: $*" >&2; exit 1; }

command -v omarchy >/dev/null || die "the omarchy command was not found"

if [[ ${1:-} == "--restore" ]]; then
  omarchy branding screensaver reset
  exit
fi

if (( $# == 0 )); then
  read -rp "Screensaver text: " input
  set -- "$input"
fi

for line in "$@"; do
  [[ $line =~ ^[A-Za-z\ ]+$ && $line =~ [A-Za-z] ]] ||
    die "use letters and spaces only (got '$line')"
done

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT

for line in "$@"; do
  omarchy ascii "$line" >>"$tmp"
  echo >>"$tmp"
done

cat "$tmp"
read -rp "Use this as your screensaver? [y/N] " answer
[[ $answer == [yY] ]] || { echo "Nothing changed."; exit 0; }

mkdir -p "$(dirname "$file")"
if [[ -f $file ]]; then
  cp "$file" "$file.bak.$(date +%Y%m%d-%H%M%S)"
fi
cp "$tmp" "$file"

omarchy launch screensaver
