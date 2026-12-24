#!/bin/sh
# Generate stern's shell completions into a package root.
#
# Usage: gen-completions.sh <stern-binary> <package-root>
#
# Used by build_debian.sh (Docker path) and debian/rules (source path), so the
# two packages ship identical completions. Upstream ships none in its release
# tarballs; "stern --completion <shell>" prints cobra's scripts.
set -eu

STERN=$1
ROOT=$2

# Keep anything stern might read (~/.config/stern/config.yaml, a kubeconfig)
# out of the builder's home.
FAKE_HOME=$(mktemp -d)
trap 'rm -rf "$FAKE_HOME"' EXIT
run() {
    HOME="$FAKE_HOME" XDG_CACHE_HOME="$FAKE_HOME/.cache" XDG_CONFIG_HOME="$FAKE_HOME/.config" \
        "$STERN" "$@"
}

BASH_DIR="$ROOT/usr/share/bash-completion/completions"
ZSH_DIR="$ROOT/usr/share/zsh/vendor-completions"
FISH_DIR="$ROOT/usr/share/fish/vendor_completions.d"
mkdir -p "$BASH_DIR" "$ZSH_DIR" "$FISH_DIR"

run --completion bash > "$BASH_DIR/stern"
run --completion zsh  > "$ZSH_DIR/_stern"
run --completion fish > "$FISH_DIR/stern.fish"

# Fail loudly if the output is empty or not what the shells expect.
grep -q '__start_stern stern$' "$BASH_DIR/stern"
grep -q '^#compdef stern$' "$ZSH_DIR/_stern"
grep -q '^complete -c stern ' "$FISH_DIR/stern.fish"

chmod 644 "$BASH_DIR/stern" "$ZSH_DIR/_stern" "$FISH_DIR/stern.fish"
