#!/bin/bash
# Losslessly optimizes every PNG under assets/ and example_mods/ with oxipng.
# Smaller PNGs mean a smaller APK and faster texture loading on mobile.
#
# Requires oxipng: https://github.com/shssoichiro/oxipng
#   cargo install oxipng   (or: brew install oxipng)
#
# Usage (from anywhere): ./scripts/optimizePNG.sh

set -euo pipefail

if ! command -v oxipng &> /dev/null; then
    echo "oxipng is not installed. Install it with:"
    echo "  cargo install oxipng"
    echo "  macOS: brew install oxipng"
    exit 1
fi

# Always run from the repository root, no matter where the script was called from
cd "$(dirname "$0")/.."

for dir in assets example_mods; do
    [ -d "$dir" ] || continue
    echo "Optimizing PNGs in $dir/ ..."
    # -o 6: max compression level, --strip safe: drop non-rendering metadata, --alpha: optimize transparent pixels
    find "$dir" -type f -iname '*.png' -print0 | xargs -0 -r oxipng -o 6 --strip safe --alpha
done

echo "Done."
