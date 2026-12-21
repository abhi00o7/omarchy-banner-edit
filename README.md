# omarchy-banner

Set your Omarchy screensaver to custom text in a refined **Delta Corps Priest 1** block-letter style, with consistent baselines, balanced kerning, alignment, and optional framing.

## Features

- **Refined lettering** — Embedded 8-row **Delta Corps Priest 1** font (`█ ▀ ▄ ▌ ▐`) with baseline fixes (`R`, `J`, `K`, `L`), cleaner letterforms (`Q`, `U`, `V`), and a configurable minimum gap between letters.
- **Block-style decorations** — Optional `plain`, `underline`, `rule`, `box`, and `brackets` frames drawn in the same block style.
- **Multi-line alignment** — Aligns each line as a rigid block (`left`, `center`, `right`) so columns never shift relative to each other.
- **Interactive workflow** — Prompts for text, frame, alignment (for multi-line banners), and spacing, with a live `[e] Edit style` option before saving.
- **Safe saves** — Automatically backs up the existing `~/.config/omarchy/branding/screensaver.txt` (keeping the 5 most recent backups) and supports `--restore` to reset to the Omarchy logo.
- **Legacy fallback** — Pass `--legacy` to render with the original `omarchy ascii` command.

## Install

```bash
git clone <your-repo-url>
cd omarchy-banner-edit
chmod +x omarchy-banner.sh
```

Optionally symlink it onto your `PATH` so you can run `omarchy-banner` from anywhere:

```bash
ln -s "$PWD/omarchy-banner.sh" ~/.local/bin/omarchy-banner
```

## Usage

### Interactive mode

```bash
./omarchy-banner.sh
```

You'll be prompted for your text, frame style, alignment (if multi-line), and letter spacing. After previewing the banner, you can save (`y`), tweak the style (`e`), or cancel (`N`).

### Command-line examples

```bash
# Preview refined default lettering
./omarchy-banner.sh --preview "OMARCHY"

# Multi-line centered banner inside a block frame
./omarchy-banner.sh --preview --frame box "HELLO" "WORLD"

# Minimal corner brackets with tighter spacing
./omarchy-banner.sh --frame brackets --spacing 0 "OMARCHY"

# Save without confirmation or launching the screensaver
./omarchy-banner.sh --yes --no-launch "HELLO" "WORLD"

# Compare against the original `omarchy ascii` renderer
./omarchy-banner.sh --preview --legacy "OMARCHY"

# Restore the default Omarchy logo
./omarchy-banner.sh --restore
```

## Examples

### Plain (default)

```bash
./omarchy-banner.sh --preview "OMARCHY"
```

```text
 ▄██████▄    ▄▄▄▄███▄▄▄▄      ▄████████    ▄████████  ▄████████  ▄█    █▄    ▄██   ▄
███    ███ ▄██▀▀▀███▀▀▀██▄   ███    ███   ███    ███ ███    ███ ███    ███   ███   ██▄
███    ███ ███   ███   ███   ███    ███   ███    ███ ███    █▀  ███    ███   ███▄▄▄███
███    ███ ███   ███   ███   ███    ███  ▄███▄▄▄███▀ ███       ▄███▄▄▄▄███▄▄ ▀▀▀▀▀▀███
███    ███ ███   ███   ███ ▀███████████ ▀▀███▀▀▀▀██▄ ███      ▀▀███▀▀▀▀███▀  ▄██   ███
███    ███ ███   ███   ███   ███    ███   ███    ███ ███    █▄  ███    ███   ███   ███
███    ███ ███   ███   ███   ███    ███   ███    ███ ███    ███ ███    ███   ███   ███
 ▀██████▀   ▀█   ███   █▀    ███    █▀    ███    ▀█▀ ████████▀  ███    █▀     ▀█████▀
```

### Box frame (multi-line, centered)

```bash
./omarchy-banner.sh --preview --frame box "HELLO" "WORLD"
```

```text
▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄
█                                                             █
█     ▄█    █▄      ▄████████  ▄█        ▄█        ▄██████▄   █
█    ███    ███    ███    ███ ███       ███       ███    ███  █
█    ███    ███    ███    █▀  ███       ███       ███    ███  █
█   ▄███▄▄▄▄███▄▄ ▄███▄▄▄     ███       ███       ███    ███  █
█  ▀▀███▀▀▀▀███▀ ▀▀███▀▀▀     ███       ███       ███    ███  █
█    ███    ███    ███    █▄  ███       ███       ███    ███  █
█    ███    ███    ███    ███ ███▌    ▄ ███▌    ▄ ███    ███  █
█    ███    █▀     ██████████ █████████ █████████  ▀██████▀   █
█                                                             █
█   ▄█     █▄   ▄██████▄     ▄████████  ▄█       ████████▄    █
█  ███     ███ ███    ███   ███    ███ ███       ███   ▀███   █
█  ███     ███ ███    ███   ███    ███ ███       ███    ███   █
█  ███     ███ ███    ███  ▄███▄▄▄███▀ ███       ███    ███   █
█  ███     ███ ███    ███ ▀▀███▀▀▀▀██▄ ███       ███    ███   █
█  ███     ███ ███    ███   ███    ███ ███       ███    ███   █
█  ███ ▄█▄ ███ ███    ███   ███    ███ ███▌    ▄ ███   ▄███   █
█   ▀███▀███▀   ▀██████▀    ███    ▀█▀ █████████ ████████▀    █
█                                                             █
▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀
```

### Brackets

```bash
./omarchy-banner.sh --preview --frame brackets "HELLO"
```

```text
▄██                                                           ██▄
██     ▄█    █▄      ▄████████  ▄█        ▄█        ▄██████▄   ██
██    ███    ███    ███    ███ ███       ███       ███    ███  ██
██    ███    ███    ███    █▀  ███       ███       ███    ███  ██
██   ▄███▄▄▄▄███▄▄ ▄███▄▄▄     ███       ███       ███    ███  ██
██  ▀▀███▀▀▀▀███▀ ▀▀███▀▀▀     ███       ███       ███    ███  ██
██    ███    ███    ███    █▄  ███       ███       ███    ███  ██
██    ███    ███    ███    ███ ███▌    ▄ ███▌    ▄ ███    ███  ██
██    ███    █▀     ██████████ █████████ █████████  ▀██████▀   ██
▀██                                                           ██▀
```

### Underline

```bash
./omarchy-banner.sh --preview --frame underline "HELLO"
```

```text
   ▄█    █▄      ▄████████  ▄█        ▄█        ▄██████▄
  ███    ███    ███    ███ ███       ███       ███    ███
  ███    ███    ███    █▀  ███       ███       ███    ███
 ▄███▄▄▄▄███▄▄ ▄███▄▄▄     ███       ███       ███    ███
▀▀███▀▀▀▀███▀ ▀▀███▀▀▀     ███       ███       ███    ███
  ███    ███    ███    █▄  ███       ███       ███    ███
  ███    ███    ███    ███ ███▌    ▄ ███▌    ▄ ███    ███
  ███    █▀     ██████████ █████████ █████████  ▀██████▀

▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀
```

### Rule

```bash
./omarchy-banner.sh --preview --frame rule "HELLO"
```

```text
▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄▄

   ▄█    █▄      ▄████████  ▄█        ▄█        ▄██████▄
  ███    ███    ███    ███ ███       ███       ███    ███
  ███    ███    ███    █▀  ███       ███       ███    ███
 ▄███▄▄▄▄███▄▄ ▄███▄▄▄     ███       ███       ███    ███
▀▀███▀▀▀▀███▀ ▀▀███▀▀▀     ███       ███       ███    ███
  ███    ███    ███    █▄  ███       ███       ███    ███
  ███    ███    ███    ███ ███▌    ▄ ███▌    ▄ ███    ███
  ███    █▀     ██████████ █████████ █████████  ▀██████▀

▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀▀
```

### Right alignment

```bash
./omarchy-banner.sh --preview --align right "HI" "WORLD"
```

```text
                                        ▄█    █▄     ▄█
                                       ███    ███   ███
                                       ███    ███   ███▌
                                      ▄███▄▄▄▄███▄▄ ███▌
                                     ▀▀███▀▀▀▀███▀  ███▌
                                       ███    ███   ███
                                       ███    ███   ███
                                       ███    █▀    █▀

 ▄█     █▄   ▄██████▄     ▄████████  ▄█       ████████▄
███     ███ ███    ███   ███    ███ ███       ███   ▀███
███     ███ ███    ███   ███    ███ ███       ███    ███
███     ███ ███    ███  ▄███▄▄▄███▀ ███       ███    ███
███     ███ ███    ███ ▀▀███▀▀▀▀██▄ ███       ███    ███
███     ███ ███    ███   ███    ███ ███       ███    ███
███ ▄█▄ ███ ███    ███   ███    ███ ███▌    ▄ ███   ▄███
 ▀███▀███▀   ▀██████▀    ███    ▀█▀ █████████ ████████▀
```

### Legacy vs. refined

```bash
./omarchy-banner.sh --preview --legacy "OMARCHY"
```

```text
 ▄██████▄    ▄▄▄▄███▄▄▄▄      ▄████████    ▄████████  ▄████████    ▄█    █▄    ▄██   ▄
███    ███ ▄██▀▀▀███▀▀▀██▄   ███    ███   ███    ███ ███    ███   ███    ███   ███   ██▄
███    ███ ███   ███   ███   ███    ███   ███    ███ ███    █▀    ███    ███   ███▄▄▄███
███    ███ ███   ███   ███   ███    ███  ▄███▄▄▄▄██▀ ███         ▄███▄▄▄▄███▄▄ ▀▀▀▀▀▀███
███    ███ ███   ███   ███ ▀███████████ ▀▀███▀▀▀▀▀   ███        ▀▀███▀▀▀▀███▀  ▄██   ███
███    ███ ███   ███   ███   ███    ███ ▀███████████ ███    █▄    ███    ███   ███   ███
███    ███ ███   ███   ███   ███    ███   ███    ███ ███    ███   ███    ███   ███   ███
 ▀██████▀   ▀█   ███   █▀    ███    █▀    ███    ███ ████████▀    ███    █▀     ▀█████▀
                                          ███    ███
```

Notice how the legacy `R` drops onto a 9th row and the spacing around `C`/`H` is uneven compared to the refined default output above.

## Options

| Option | Description |
| --- | --- |
| `-p, --preview` | Print the rendered banner and exit without saving |
| `-f, --frame STYLE` | Decorate the banner: `plain` (default), `underline`, `rule`, `box`, `brackets` |
| `-a, --align ALIGN` | Multi-line alignment: `left`, `center` (default), `right` |
| `-s, --spacing N` | Minimum column gap between letters (`0`–`4`, default: `1`) |
| `--legacy` | Use the original `omarchy ascii` renderer |
| `-y, --yes` | Skip the confirmation prompt |
| `--no-launch` | Save the banner without launching the screensaver |
| `--restore` | Reset the screensaver back to the Omarchy logo |
| `-h, --help` | Show help message and exit |

## Notes

- Supports letters (`A–Z`, case-insensitive) and spaces only.
- Saves to `~/.config/omarchy/branding/screensaver.txt`.
- Uses `bash` and `awk` with no external dependencies for `--preview`.
- Requires `omarchy` when restoring, using `--legacy`, or launching the screensaver.
- Embeds a refined version of the **Delta Corps Priest 1** FIGlet font.

## License

[MIT](LICENSE)
