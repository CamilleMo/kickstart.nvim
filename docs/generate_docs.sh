#!/bin/sh
set -eu

cd "$(dirname "$0")"
pandoc keymaps.md -o keymaps.docx
pandoc usage.md -o usage.docx
