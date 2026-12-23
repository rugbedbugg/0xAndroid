#!/data/data/com.termux/files/usr/bin/bash
# Mirror the 0xNix terminal and install the full Termux CLI, development,
# security and MCP stack. Safe to re-run.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"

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
# Force-copy the bundled font and ensure write permission for future re-runs.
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
# Bundle guess-indent as a start package since Termux has no Neovim plugin manager.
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

echo "==> Termux extra repositories"
pkg install -y x11-repo tur-repo root-repo
if pkg install -y glibc-repo 2>/dev/null; then
	pkg update -y
	pkg install -y glibc-runner
else
	echo "Warning: glibc-repo unavailable on this Termux build (use F-Droid/GitHub Termux for OpenCode)." >&2
	pkg update -y
fi

echo "==> CLI, development and security packages"
pkg install -y \
	7zip android-tools autoconf bat binutils binwalk bison chafa chromium \
	clang cmake croc curl dnsutils dos2unix dust exiftool eza fd feroxbuster \
	ffmpeg fzf gdb gh git glow golang htop hyperfine imagemagick inetutils \
	iproute2 jq lazygit lsof make mise mosh ncdu net-tools nmap nodejs-lts \
	openssl-tool patch patchelf pkg-config poppler postgresql procs python \
	python-bcrypt python-cryptography python-lxml python-numpy python-pandas \
	python-psutil python-pynacl python-yt-dlp qemu-user-i386 \
	qemu-user-x86-64 qpdf radare2 rclone ripgrep ruby rust socat steghide \
	strace syncthing termshark termux-api termux-services termux-x11-nightly \
	tesseract thc-hydra traceroute tree tshark unrar unzip uv wget which \
	whois xxd yq z3 zbar zellij zip zoxide zstd

echo "==> Helper scripts and configs"
mkdir -p "$HOME/.local/bin" "$HOME/.config/opencode" "$HOME/.local/opt" "$HOME/.local/share"
for script in chrome-mcp ctf-browser ctfnew opencode update-tools; do
	cp -f "$here/bin/$script" "$HOME/.local/bin/$script"
	chmod 755 "$HOME/.local/bin/$script"
done
cp -f "$here/config/update-tools.repos" "$HOME/.config/update-tools.repos"
if [ ! -f "$HOME/.config/opencode/opencode.json" ]; then
	cp -f "$here/config/opencode.json" "$HOME/.config/opencode/opencode.json"
fi

echo "==> Global npm MCP servers"
npm install -g mcp-gdb chrome-devtools-mcp

echo "==> Go security tools"
export PATH="$HOME/go/bin:$HOME/.cargo/bin:$PATH"
for tool in \
	github.com/ffuf/ffuf/v2@latest \
	github.com/projectdiscovery/nuclei/v3/cmd/nuclei@latest \
	github.com/projectdiscovery/subfinder/v2/cmd/subfinder@latest \
	github.com/projectdiscovery/httpx/cmd/httpx@latest \
	github.com/projectdiscovery/katana/cmd/katana@latest \
	github.com/hahwul/dalfox/v2@latest; do
	go install "$tool"
done
if command -v nuclei >/dev/null 2>&1; then
	nuclei -ut || true
fi

echo "==> Cargo tools"
if ! command -v genact >/dev/null 2>&1; then
	cargo install genact
fi

echo "==> Git-built tools (radare2-mcp, john, nikto)"
if [ ! -d "$HOME/.local/opt/radare2-mcp/.git" ]; then
	git clone --depth 1 https://github.com/radareorg/radare2-mcp.git "$HOME/.local/opt/radare2-mcp"
fi
if [ ! -x "$PREFIX/bin/r2mcp" ]; then
	(cd "$HOME/.local/opt/radare2-mcp" && ./configure --prefix="$PREFIX" && make -j"$(nproc)" && make install && make clean)
fi

if [ ! -d "$HOME/.local/opt/john/.git" ]; then
	git clone --depth 1 https://github.com/openwall/john.git "$HOME/.local/opt/john"
fi
if [ ! -x "$HOME/.local/opt/john/run/john" ]; then
	(cd "$HOME/.local/opt/john/src" && ./configure && make -sj"$(nproc)" && find . -name '*.o' -delete)
fi
ln -sf "$HOME/.local/opt/john/run/john" "$HOME/.local/bin/john"

if [ ! -d "$HOME/.local/share/nikto/.git" ]; then
	git clone --depth 1 https://github.com/sullo/nikto.git "$HOME/.local/share/nikto"
fi
ln -sf "$HOME/.local/share/nikto/program/nikto.pl" "$HOME/.local/bin/nikto"

echo "==> OpenCode (ARM64 glibc binary)"
if [ ! -x "$HOME/.local/opt/opencode/bin/opencode" ]; then
	mkdir -p "$HOME/.local/opt/opencode/bin"
	tag="$(curl -fsSL https://api.github.com/repos/anomalyco/opencode/releases/latest | sed -n 's/.*"tag_name"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' | head -n1)"
	ld_file="$(find "$PREFIX/glibc/lib" -maxdepth 1 -name 'ld-linux*' 2>/dev/null | head -n1 || true)"
	if [ -n "$tag" ] && [ -n "$ld_file" ]; then
		tmp="$(mktemp -d)"
		curl -fsSL "https://github.com/anomalyco/opencode/releases/download/${tag}/opencode-linux-arm64.tar.gz" -o "$tmp/opencode.tar.gz"
		tar -xzf "$tmp/opencode.tar.gz" -C "$tmp" opencode
		patchelf --set-interpreter "$ld_file" --set-rpath "$PREFIX/glibc/lib" "$tmp/opencode"
		mv -f "$tmp/opencode" "$HOME/.local/opt/opencode/bin/opencode"
		chmod 755 "$HOME/.local/opt/opencode/bin/opencode"
		rm -rf "$tmp"
	else
		echo "Skipping OpenCode install: missing release tag or glibc loader." >&2
	fi
fi

echo
echo "Done. Close and reopen Termux, then run: exec fish"
echo "Run update-tools anytime to upgrade all toolchains."
