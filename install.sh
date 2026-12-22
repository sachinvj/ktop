#!/usr/bin/env bash
set -euo pipefail
root=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
dest=${1:-$HOME/.local/bin}
mkdir -p "$dest"
install -m 755 "$root/bin/ktop" "$dest/ktop"
printf 'Installed: %s/ktop\nEnsure this directory is on PATH.\n' "$dest"
