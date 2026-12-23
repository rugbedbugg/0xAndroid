#!/data/data/com.termux/files/usr/bin/sh
# Mirror the 0xNix terminal in Termux. Safe to re-run. Changes only the
# terminal, prompt, tmux, Neovim, fastfetch, and font. Nothing else on the phone.
set -eu

here=$(cd "$(dirname "$0")" && pwd)
full=0

for arg in "$@"; do
	case "$arg" in
		--full) full=1 ;;
		-h|--help)
			echo "Usage: ./install.sh [--full]"
			echo "  default  Install Termux terminal rice only"
			echo "  --full   Also install CLI, dev, security tools, helper scripts and MCPs"
			exit 0
			;;
		*)
			echo "Unknown option: $arg" >&2
			exit 2
			;;
	esac
done

case "${PREFIX:-}" in
	*com.termux*) ;;
	*)
		echo "Run this inside Termux." >&2
		exit 1
		;;
esac

# Insert or update a marker-delimited block in a config file.
sync_block() {
	file=$1
	start_marker=$2
	end_marker=$3
	block=$4
	if [ -f "$file" ] && grep -qF "$start_marker" "$file"; then
		if grep -qF "$end_marker" "$file"; then
			tmp="$file.tmp.$$"
			awk -v start="$start_marker" -v end="$end_marker" -v blk="$block" '
				index($0, start) && !replaced {
					while ((getline line < blk) > 0) print line
					close(blk)
					skip = 1
					replaced = 1
					next
				}
				skip && index($0, end) {
					skip = 0
					next
				}
				!skip { print }
			' "$file" >"$tmp"
			mv "$tmp" "$file"
			echo "    updated block in $file"
			return
		fi
		echo "    $file has a legacy block without '$end_marker'; skipping to avoid overwriting user config"
		return
	fi
	if [ -s "$file" ]; then
		printf '\n' >>"$file"
	fi
	cat "$block" >>"$file"
	echo "    appended to $file"
}

echo "==> Packages"
pkg install -y fish starship tmux neovim fastfetch

echo "==> Colours and font"
mkdir -p "$HOME/.termux"
cp -f "$here/colors.properties" "$HOME/.termux/colors.properties"
# The bundled font may be read-only, and Termux's umask can preserve that,
# so force-copy and ensure write permission for future re-runs.
cp -f "$here/font.ttf" "$HOME/.termux/font.ttf"
chmod 644 "$HOME/.termux/font.ttf"

echo "==> Terminal behaviour"
touch "$HOME/.termux/termux.properties"
sync_block "$HOME/.termux/termux.properties" \
	">>> termux-rice >>>" "<<< termux-rice <<<" "$here/termux.properties"
# Silence the default Termux MOTD so new windows open directly with fastfetch.
touch "$HOME/.hushlogin"

echo "==> Prompt"
mkdir -p "$HOME/.config/fish"
cp -f "$here/starship.toml" "$HOME/.config/starship.toml"
touch "$HOME/.config/fish/config.fish"
sync_block "$HOME/.config/fish/config.fish" \
	">>> termux-rice >>>" "<<< termux-rice <<<" "$here/config.fish"

echo "==> tmux"
cp -f "$here/tmux.conf" "$HOME/.tmux.conf"

echo "==> Neovim"
mkdir -p "$HOME/.config/nvim/colors" "$HOME/.local/share/nvim/site/pack/rice/start"
cp -f "$here/nvim/init.lua" "$HOME/.config/nvim/init.lua"
cp -f "$here/nvim/colors/0xNix.lua" "$HOME/.config/nvim/colors/0xNix.lua"
# Termux has no package manager for Neovim plugins,
# so it ships with the bundle as a start package.
rm -rf "$HOME/.local/share/nvim/site/pack/rice/start/guess-indent"
cp -r "$here/nvim/pack/rice/start/guess-indent" \
	"$HOME/.local/share/nvim/site/pack/rice/start/"

echo "==> fastfetch"
mkdir -p "$HOME/.local/bin" "$HOME/.config/fastfetch"
cp -f "$here/bin/ff" "$HOME/.local/bin/ff"
chmod 755 "$HOME/.local/bin/ff"
# Size the title border once. Leave wrapping to the terminal.
title="$(whoami)@$(hostname 2>/dev/null || printf localhost)"
title=$(printf '%.34s' "$title")
dashes=
count=$((35 - ${#title}))
while [ "$count" -gt 0 ]; do
	dashes="$dashes─"
	count=$((count - 1))
done
title=$(printf '%s' "$title" |
	sed -e 's/\\/\\\\/g' -e 's/"/\\"/g' -e 's/[\\&|]/\\&/g')
sed -e "s|@TITLE@|$title|" -e "s|@DASHES@|$dashes|" \
	"$here/fastfetch.jsonc" >"$HOME/.config/fastfetch/config.jsonc"

echo "==> Storage"
if [ ! -d "$HOME/storage" ]; then
	if command -v termux-setup-storage >/dev/null 2>&1; then
		termux-setup-storage || true
		sleep 1
	fi
	# Create standard symlinks directly when run headless over SSH after storage access is already granted.
	if [ ! -d "$HOME/storage" ] && [ -r /storage/emulated/0 ]; then
		mkdir -p "$HOME/storage"
		ln -sfn /storage/emulated/0 "$HOME/storage/shared"
		ln -sfn /storage/emulated/0/Download "$HOME/storage/downloads"
		ln -sfn /storage/emulated/0/DCIM "$HOME/storage/dcim"
		ln -sfn /storage/emulated/0/Pictures "$HOME/storage/pictures"
		ln -sfn /storage/emulated/0/Music "$HOME/storage/music"
		ln -sfn /storage/emulated/0/Movies "$HOME/storage/movies"
	fi
fi

echo "==> Login shell"
if [ "$(basename "${SHELL:-}")" != "fish" ]; then
	chsh -s fish || chsh -s "$PREFIX/bin/fish"
fi

termux-reload-settings

if [ "$full" -eq 1 ]; then
	bash "$here/install-full.sh"
fi

echo
echo "Done. Close and reopen Termux, then run: exec fish"
echo "Inside tmux, the palette shows on the status line and pane borders."
