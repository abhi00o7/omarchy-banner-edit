#!/usr/bin/env bash
# Set the Omarchy screensaver to your own text, in the Omarchy lettering.
#   omarchy-banner.sh "Your Name"       one line
#   omarchy-banner.sh "Hello" "World"   one line per argument
#   omarchy-banner.sh --preview "Hi"    render without saving
#   omarchy-banner.sh --yes "Hi"        save without confirmation
#   omarchy-banner.sh --no-launch "Hi"  save without launching screensaver
#   omarchy-banner.sh --restore         back to the Omarchy logo
set -euo pipefail

file="$HOME/.config/omarchy/branding/screensaver.txt"
max_backups=5

die() { echo "Error: $*" >&2; exit 1; }

usage() {
  cat <<'EOF'
Usage: omarchy-banner.sh [options] [line...]

Set the Omarchy screensaver to your own text, in the Omarchy lettering.
With no lines given, prompts interactively for text.

Options:
  -p, --preview    Print the rendered banner and exit without saving
  -y, --yes        Skip the confirmation prompt
      --no-launch  Save the banner without launching the screensaver
      --restore    Reset the screensaver back to the Omarchy logo
  -h, --help       Show this help message and exit
EOF
}

command -v omarchy >/dev/null || die "the omarchy command was not found"

preview=false
assume_yes=false
launch=true
restore=false
lines=()

while (( $# > 0 )); do
  case "$1" in
    -h|--help)
      usage
      exit 0
      ;;
    --restore)
      restore=true
      ;;
    -p|--preview)
      preview=true
      ;;
    -y|--yes)
      assume_yes=true
      ;;
    --no-launch)
      launch=false
      ;;
    --)
      shift
      lines+=("$@")
      break
      ;;
    -*)
      die "unknown option: $1 (try --help)"
      ;;
    *)
      lines+=("$1")
      ;;
  esac
  shift
done

if $restore; then
  omarchy branding screensaver reset
  exit 0
fi

if (( ${#lines[@]} == 0 )); then
  if ! read -rp "Screensaver text: " input; then
    echo
    die "no input received"
  fi
  [[ -n ${input//[[:space:]]/} ]] || die "text cannot be empty"
  lines=("$input")
fi

for line in "${lines[@]}"; do
  [[ $line =~ ^[A-Za-z\ ]+$ && $line =~ [A-Za-z] ]] ||
    die "use letters and spaces only (got '$line')"
done

tmp=$(mktemp)
trap 'rm -f "$tmp"' EXIT

for i in "${!lines[@]}"; do
  if ! rendered=$(omarchy ascii "${lines[$i]}"); then
    die "failed to render '${lines[$i]}'"
  fi
  printf '%s\n' "$rendered" >>"$tmp"
  if (( i < ${#lines[@]} - 1 )); then
    echo >>"$tmp"
  fi
done

cat "$tmp"

if $preview; then
  exit 0
fi

if ! $assume_yes; then
  read -rp "Use this as your screensaver? [y/N] " answer || answer=""
  [[ $answer == [yY] ]] || { echo "Nothing changed."; exit 0; }
fi

mkdir -p "$(dirname "$file")"
if [[ -f $file ]]; then
  cp "$file" "$file.bak.$(date +%Y%m%d-%H%M%S)"
  # Keep only the most recent backups.
  mapfile -t backups < <(ls -1t -- "$file".bak.* 2>/dev/null || true)
  if (( ${#backups[@]} > max_backups )); then
    rm -f -- "${backups[@]:$max_backups}"
  fi
fi
cp "$tmp" "$file"

if $launch; then
  omarchy launch screensaver
fi
