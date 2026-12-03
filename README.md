# 0xAndroid

Termux terminal setup mirroring the 0xNix palette and workflow.

## What it configures

- Termux colour palette, font, cursor style, and margins
- Fish shell with transient Starship prompt and abbreviations
- Tmux with true colour, vi keys, and matching status line
- Neovim with the 0xNix colourscheme, custom statuscolumn, statusline, styled netrw, and bundled `guess-indent`
- Fastfetch box layout with `ff` wrapper and automatic startup on new Termux sessions

## Requirements

- Android with Termux installed

## Install

Clone the repository inside Termux and run the installer.

```sh
git clone https://github.com/rugbedbugg/0xAndroid.git
cd 0xAndroid
./install.sh
```

Close and reopen Termux. New sessions open directly in Fish with the Fastfetch banner.

Re-run `./install.sh` at any time to apply updates. Managed blocks in `termux.properties` and `config.fish` update in place between their markers without overwriting surrounding lines.

## Files

| Path | Target |
| :--- | :--- |
| `colors.properties` | `~/.termux/colors.properties` |
| `font.ttf` | `~/.termux/font.ttf` |
| `termux.properties` | `~/.termux/termux.properties` |
| `starship.toml` | `~/.config/starship.toml` |
| `config.fish` | `~/.config/fish/config.fish` |
| `tmux.conf` | `~/.tmux.conf` |
| `nvim/` | `~/.config/nvim/` and `~/.local/share/nvim/site/pack/rice/start/` |
| `fastfetch.jsonc` | `~/.config/fastfetch/config.jsonc` |
| `bin/ff` | `~/.local/bin/ff` |

## License

MIT. See `LICENSE` for details.
