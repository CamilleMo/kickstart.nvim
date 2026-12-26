#!/bin/sh
# Remove all Neovim plugin/cache state for a fresh install
set -e

rm -rf ~/.local/share/nvim/lazy
rm -rf ~/.local/state/nvim/lazy
rm -rf ~/.cache/nvim

echo "Cleaned. Next nvim launch will reinstall all plugins."
