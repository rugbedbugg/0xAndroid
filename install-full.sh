#!/data/data/com.termux/files/usr/bin/bash
# Install the full Termux CLI, development, security and MCP stack on top of
# the base terminal rice. Safe to re-run.
set -euo pipefail

here="$(cd "$(dirname "$0")" && pwd)"

case "${PREFIX:-}" in
	*com.termux*) ;;
	*)
		echo "Run this inside Termux." >&2
		exit 1
		;;
esac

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
	7zip autoconf bat binutils binwalk bison chafa chromium clang cmake croc \
	curl dnsutils dos2unix dust exiftool eza fd feroxbuster ffmpeg fzf gdb gh \
	git glow golang htop hyperfine imagemagick inetutils iproute2 jq lazygit \
	lsof make mise mosh ncdu net-tools nmap nodejs-lts openssl-tool patch \
	patchelf pkg-config poppler postgresql procs python python-bcrypt \
	python-cryptography python-lxml python-numpy python-pandas python-psutil \
	python-pynacl python-yt-dlp qemu-user-i386 qemu-user-x86-64 qpdf radare2 \
	rclone ripgrep ruby rust socat steghide strace syncthing termshark \
	termux-api termux-services termux-x11-nightly tesseract thc-hydra \
	traceroute tree tshark unrar unzip uv wget which whois xxd yq z3 zbar zellij \
	zip zoxide zstd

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
echo "Full Termux setup complete. Run update-tools anytime to upgrade all toolchains."
