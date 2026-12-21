#!/usr/bin/env bash
# Set the Omarchy screensaver to your own text, in a refined Omarchy lettering.
#   omarchy-banner.sh "Your Name"       one line
#   omarchy-banner.sh "Hello" "World"   one line per argument
#   omarchy-banner.sh --preview "Hi"    render without saving
#   omarchy-banner.sh --frame box "Hi"  frame the banner in matching block style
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

Set the Omarchy screensaver to your own text, in a refined Delta Corps Priest 1
lettering (consistent 8-row baseline, cleaner glyphs, balanced kerning).
With no lines given, prompts interactively for text.

Options:
  -p, --preview        Print the rendered banner and exit without saving
  -f, --frame STYLE    Decorate the banner: plain, underline, rule, box, brackets
  -a, --align ALIGN    Multi-line alignment: left, center (default), right
  -s, --spacing N      Minimum column gap between letters (default: 1)
      --legacy         Use the original `omarchy ascii` renderer
  -y, --yes            Skip the confirmation prompt
      --no-launch      Save the banner without launching the screensaver
      --restore        Reset the screensaver back to the Omarchy logo
  -h, --help           Show this help message and exit
EOF
}

render_refined() {
  local text="$1"
  local spacing="$2"

  awk -v SPACING="$spacing" '
  function rtrim(s) {
    sub(/ +$/, "", s)
    return s
  }

  function ltrim(s) {
    sub(/^ +/, "", s)
    return s
  }

  function replace_lit(s, from, to,   at, result) {
    while ((at = index(s, from)) > 0) {
      result = result substr(s, 1, at - 1) to
      s = substr(s, at + 1)
    }
    return result s
  }

  function load_font(   line, header, pos, code, i) {
    while ((getline line < FONT) > 0) {
      font_line++

      if (font_line == 1) {
        split(line, header, " ")
        hardblank = substr(header[1], length(header[1]))
        height = header[2]
        continue
      }

      if (line == "") {
        continue
      }

      pos = glyph_line++
      if (substr(line, 1, 2) == "# ") {
        # Glyph header: "# <char>"
        current_char = substr(line, 3, 1)
        row_idx = 0
        continue
      }

      if (substr(line, 1, 1) == "#") {
        current_char = " "
        row_idx = 0
        continue
      }

      # Strip trailing endmark "@"
      while (length(line) > 0 && substr(line, length(line)) == "@") {
        line = substr(line, 1, length(line) - 1)
      }

      for (i = 1; i <= blocks; i++) {
        gsub(block[i], stand_in[i], line)
      }
      line = replace_lit(line, hardblank, hardblank_mark)

      glyph[current_char, row_idx] = line
      if (length(line) > width[current_char]) {
        width[current_char] = length(line)
      }
      row_idx++
    }
    close(FONT)
  }

  function draw(source,   chars, total, i, r, ch, piece, gw, out, trail, amount, lead, target, cut, keep, rem, frag, body, pad, line, drew) {
    total = split(source, chars, "")
    drew = 0

    for (i = 1; i <= total; i++) {
      ch = toupper(chars[i])
      if (!(ch in width) || width[ch] == 0) {
        continue
      }

      gw = width[ch]
      for (r = 0; r < height; r++) {
        piece[r] = sprintf("%-" gw "s", glyph[ch, r])
      }

      if (!drew) {
        for (r = 0; r < height; r++) {
          out[r] = rtrim(piece[r])
          trail[r] = gw - length(out[r])
        }
        drew = 1
        continue
      }

      if (ch == " ") {
        # Space glyph: append directly with no kerning collapse
        for (r = 0; r < height; r++) {
          body = rtrim(piece[r])
          if (body == "") {
            trail[r] += gw
          } else {
            pad = (trail[r] > 0) ? sprintf("%" trail[r] "s", "") : ""
            out[r] = out[r] pad body
            trail[r] = gw - length(body)
          }
        }
        prev_space = 1
        continue
      }

      if (prev_space) {
        prev_space = 0
        for (r = 0; r < height; r++) {
          body = rtrim(piece[r])
          if (body == "") {
            trail[r] += gw
          } else {
            pad = (trail[r] > 0) ? sprintf("%" trail[r] "s", "") : ""
            out[r] = out[r] pad body
            trail[r] = gw - length(body)
          }
        }
        continue
      }

      # Kern so the closest pair of rows has exactly SPACING blank columns
      amount = -1
      for (r = 0; r < height; r++) {
        lead = gw - length(ltrim(piece[r]))
        if (amount < 0 || trail[r] + lead < amount) {
          amount = trail[r] + lead
        }
      }
      target = amount - SPACING

      for (r = 0; r < height; r++) {
        if (target >= 0) {
          cut = (target < trail[r]) ? target : trail[r]
          keep = target - cut
          rem = trail[r] - cut
          frag = substr(piece[r], keep + 1)
          body = rtrim(frag)
          if (body == "") {
            trail[r] = rem + length(frag)
          } else {
            pad = (rem > 0) ? sprintf("%" rem "s", "") : ""
            out[r] = out[r] pad body
            trail[r] = length(frag) - length(body)
          }
        } else {
          rem = trail[r] - target
          body = rtrim(piece[r])
          if (body == "") {
            trail[r] = rem + gw
          } else {
            pad = (rem > 0) ? sprintf("%" rem "s", "") : ""
            out[r] = out[r] pad body
            trail[r] = gw - length(body)
          }
        }
      }
    }

    for (r = 0; r < height; r++) {
      line = out[r]
      for (i = 1; i <= blocks; i++) {
        gsub(stand_in[i], block[i], line)
      }
      gsub(hardblank_mark, " ", line)
      sub(/ +$/, "", line)
      print line
    }
  }

  BEGIN {
    FONT = "/dev/fd/3"
    blocks = split("█ ▀ ▄ ▌ ▐", block, " ")
    for (i = 1; i <= blocks; i++) {
      stand_in[i] = sprintf("%c", i)
    }
    hardblank_mark = sprintf("%c", blocks + 1)
    load_font()
  }

  {
    prev_space = 0
    draw($0)
  }
  ' 3<<'OMARCHY_REFINED_FONT' <<<"$text"
flf$ 8
# SPACE
$$$$@
$$$$@
$$$$@
$$$$@
$$$$@
$$$$@
$$$$@
$$$$@
# A
   ▄████████@
  ███    ███@
  ███    ███@
  ███    ███@
▀███████████@
  ███    ███@
  ███    ███@
  ███    █▀ @
# B
▀█████████▄ @
  ███    ███@
  ███    ███@
 ▄███▄▄▄██▀ @
▀▀███▀▀▀██▄ @
  ███    ██▄@
  ███    ███@
▄█████████▀ @
# C
 ▄████████@
███    ███@
███    █▀ @
███       @
███       @
███    █▄ @
███    ███@
████████▀ @
# D
████████▄ @
███   ▀███@
███    ███@
███    ███@
███    ███@
███    ███@
███   ▄███@
████████▀ @
# E
   ▄████████@
  ███    ███@
  ███    █▀ @
 ▄███▄▄▄    @
▀▀███▀▀▀    @
  ███    █▄ @
  ███    ███@
  ██████████@
# F
   ▄████████@
  ███    ███@
  ███    █▀ @
 ▄███▄▄▄    @
▀▀███▀▀▀    @
  ███       @
  ███       @
  ███       @
# G
   ▄██████▄ @
  ███    ███@
  ███    █▀ @
 ▄███       @
▀▀███ ████▄ @
  ███    ███@
  ███    ███@
  ████████▀ @
# H
   ▄█    █▄   @
  ███    ███  @
  ███    ███  @
 ▄███▄▄▄▄███▄▄@
▀▀███▀▀▀▀███▀ @
  ███    ███  @
  ███    ███  @
  ███    █▀   @
# I
 ▄█ @
███ @
███▌@
███▌@
███▌@
███ @
███ @
█▀  @
# J
     ▄█ @
    ███ @
    ███ @
    ███ @
    ███ @
    ███ @
█▄  ███ @
 ▀████▀ @
# K
   ▄█   ▄█▄@
  ███ ▄███▀@
  ███▐██▀  @
 ▄█████▀   @
▀▀█████▄   @
  ███▐██▄  @
  ███ ▀███▄@
  ███   ▀█▀@
# L
 ▄█       @
███       @
███       @
███       @
███       @
███       @
███▌    ▄ @
█████████ @
# M
   ▄▄▄▄███▄▄▄▄  @
 ▄██▀▀▀███▀▀▀██▄@
 ███   ███   ███@
 ███   ███   ███@
 ███   ███   ███@
 ███   ███   ███@
 ███   ███   ███@
  ▀█   ███   █▀ @
# N
███▄▄▄▄  @
███▀▀▀██▄@
███   ███@
███   ███@
███   ███@
███   ███@
███   ███@
 ▀█   █▀ @
# O
 ▄██████▄ @
███    ███@
███    ███@
███    ███@
███    ███@
███    ███@
███    ███@
 ▀██████▀ @
# P
   ▄███████▄@
  ███    ███@
  ███    ███@
  ███    ███@
▀█████████▀ @
  ███       @
  ███       @
 ▄████▀     @
# Q
 ▄██████▄  @
███    ███ @
███    ███ @
███    ███ @
███    ███ @
███    ███ @
███  ▀ ███ @
 ▀██████▀▄█@
# R
   ▄████████ @
  ███    ███ @
  ███    ███ @
 ▄███▄▄▄███▀ @
▀▀███▀▀▀▀██▄ @
  ███    ███ @
  ███    ███ @
  ███    ▀█▀ @
# S
   ▄████████@
  ███    ███@
  ███    █▀ @
  ███       @
▀███████████@
         ███@
   ▄█    ███@
 ▄████████▀ @
# T
    ███    @
▀█████████▄@
   ▀███▀▀██@
    ███   ▀@
    ███    @
    ███    @
    ███    @
   ▄████▀  @
# U
███    █▄ @
███    ███@
███    ███@
███    ███@
███    ███@
███    ███@
███    ███@
 ▀██████▀ @
# V
 ▄█    █▄ @
███    ███@
███    ███@
███    ███@
███    ███@
 ███  ███ @
  ██████  @
   ▀██▀   @
# W
 ▄█     █▄ @
███     ███@
███     ███@
███     ███@
███     ███@
███     ███@
███ ▄█▄ ███@
 ▀███▀███▀ @
# X
▀████    ▐████▀@
  ███▌   ████▀ @
   ███  ▐███   @
   ▀███▄███▀   @
   ████▀██▄    @
  ▐███  ▀███   @
 ▄███     ███▄ @
████       ███▄@
# Y
▄██   ▄  @
███   ██▄@
███▄▄▄███@
▀▀▀▀▀▀███@
▄██   ███@
███   ███@
███   ███@
 ▀█████▀ @
# Z
 ▄███████▄ @
██▀     ▄██@
      ▄███▀@
 ▀█▀▄███▀▄▄@
  ▄███▀   ▀@
▄███▀      @
███▄     ▄█@
 ▀████████▀@
OMARCHY_REFINED_FONT
}

align_and_frame() {
  local input_file="$1"
  local align="$2"
  local frame="$3"

  awk -v ALIGN="$align" -v FRAME="$frame" '
  function repeat(ch, n,   s, i) {
    s = ""
    for (i = 0; i < n; i++) s = s ch
    return s
  }

  {
    lines[NR] = $0
    if ($0 == "") {
      line_block[NR] = 0
      in_block = 0
    } else {
      if (!in_block) {
        block_count++
        in_block = 1
      }
      line_block[NR] = block_count
      len = length($0)
      if (len > block_w[block_count]) block_w[block_count] = len
      if (len > max_w) max_w = len
    }
  }

  END {
    # Compute aligned lines per block so glyph columns never shift relative to each other
    for (i = 1; i <= NR; i++) {
      b = line_block[i]
      if (b == 0) {
        aligned[i] = repeat(" ", max_w)
        continue
      }
      pad = max_w - block_w[b]
      if (ALIGN == "center") {
        left = int(pad / 2)
      } else if (ALIGN == "right") {
        left = pad
      } else {
        left = 0
      }
      right = max_w - left - length(lines[i])
      aligned[i] = repeat(" ", left) lines[i] repeat(" ", right)
    }

    if (FRAME == "plain") {
      for (i = 1; i <= NR; i++) {
        out = aligned[i]
        sub(/ +$/, "", out)
        print out
      }
    } else if (FRAME == "underline") {
      for (i = 1; i <= NR; i++) {
        out = aligned[i]
        sub(/ +$/, "", out)
        print out
      }
      print ""
      print repeat("▀", max_w)
    } else if (FRAME == "rule") {
      print repeat("▄", max_w)
      print ""
      for (i = 1; i <= NR; i++) {
        out = aligned[i]
        sub(/ +$/, "", out)
        print out
      }
      print ""
      print repeat("▀", max_w)
    } else if (FRAME == "box") {
      print "▄" repeat("▄", max_w + 4) "▄"
      print "█" repeat(" ", max_w + 4) "█"
      for (i = 1; i <= NR; i++) {
        print "█  " aligned[i] "  █"
      }
      print "█" repeat(" ", max_w + 4) "█"
      print "▀" repeat("▀", max_w + 4) "▀"
    } else if (FRAME == "brackets") {
      print "▄██" repeat(" ", max_w + 2) "██▄"
      for (i = 1; i <= NR; i++) {
        print "██  " aligned[i] "  ██"
      }
      print "▀██" repeat(" ", max_w + 2) "██▀"
    }
  }
  ' "$input_file"
}

preview=false
assume_yes=false
launch=true
restore=false
legacy=false
frame="plain"
frame_set=false
align="center"
align_set=false
spacing=1
spacing_set=false
interactive=false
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
    -f|--frame)
      (( $# >= 2 )) || die "--frame requires a style (plain, underline, rule, box, brackets)"
      shift
      frame="$1"
      frame_set=true
      ;;
    -a|--align)
      (( $# >= 2 )) || die "--align requires a value (left, center, right)"
      shift
      align="$1"
      align_set=true
      ;;
    -s|--spacing)
      (( $# >= 2 )) || die "--spacing requires a non-negative integer"
      shift
      spacing="$1"
      spacing_set=true
      ;;
    --legacy)
      legacy=true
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

case "$frame" in
  plain|underline|rule|box|brackets) ;;
  *) die "unknown frame style: $frame (choose: plain, underline, rule, box, brackets)" ;;
esac

case "$align" in
  left|center|right) ;;
  *) die "unknown alignment: $align (choose: left, center, right)" ;;
esac

[[ $spacing =~ ^[0-4]$ ]] || die "--spacing must be an integer from 0 to 4 (got '$spacing')"

if $restore; then
  command -v omarchy >/dev/null || die "the omarchy command was not found"
  omarchy branding screensaver reset
  exit 0
fi

if $legacy || { ! $preview && $launch; }; then
  command -v omarchy >/dev/null || die "the omarchy command was not found"
fi

prompt_style() {
  local ask_all="${1:-false}"
  local choice

  if $ask_all || ! $frame_set; then
    while true; do
      read -rp "Frame [plain/underline/rule/box/brackets] (default: $frame): " choice || choice=""
      choice="${choice:-$frame}"
      case "$choice" in
        plain|underline|rule|box|brackets) frame="$choice"; break ;;
        *) echo "Choose one of: plain, underline, rule, box, brackets" ;;
      esac
    done
  fi

  if (( ${#lines[@]} > 1 )) && { $ask_all || ! $align_set; }; then
    while true; do
      read -rp "Alignment [left/center/right] (default: $align): " choice || choice=""
      choice="${choice:-$align}"
      case "$choice" in
        left|center|right) align="$choice"; break ;;
        *) echo "Choose one of: left, center, right" ;;
      esac
    done
  fi

  if $ask_all || ! $spacing_set; then
    while true; do
      read -rp "Letter spacing [0-4] (default: $spacing): " choice || choice=""
      choice="${choice:-$spacing}"
      if [[ $choice =~ ^[0-4]$ ]]; then
        spacing="$choice"
        break
      fi
      echo "Enter an integer from 0 to 4"
    done
  fi
}

render_banner() {
  : >"$raw_tmp"
  for i in "${!lines[@]}"; do
    if $legacy; then
      if ! rendered=$(omarchy ascii "${lines[$i]}"); then
        die "failed to render '${lines[$i]}'"
      fi
    else
      if ! rendered=$(render_refined "${lines[$i]}" "$spacing"); then
        die "failed to render '${lines[$i]}'"
      fi
    fi
    printf '%s\n' "$rendered" >>"$raw_tmp"
    if (( i < ${#lines[@]} - 1 )); then
      echo >>"$raw_tmp"
    fi
  done

  align_and_frame "$raw_tmp" "$align" "$frame" >"$tmp"
  cat "$tmp"
}

if (( ${#lines[@]} == 0 )); then
  interactive=true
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

if $interactive && ! $assume_yes; then
  prompt_style false
fi

raw_tmp=$(mktemp)
tmp=$(mktemp)
trap 'rm -f "$raw_tmp" "$tmp"' EXIT

render_banner

if $preview; then
  exit 0
fi

if ! $assume_yes; then
  while true; do
    read -rp "Use this as your screensaver? [y] Save  [e] Edit style  [N] Cancel: " answer || answer=""
    case "$answer" in
      [yY]) break ;;
      [eE])
        prompt_style true
        render_banner
        ;;
      *)
        echo "Nothing changed."
        exit 0
        ;;
    esac
  done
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
