# Task runner for 3d-models. Install just: https://github.com/casey/just
set shell := ["bash", "-uc"]

default:
    @just --list

# Generate the fidget STLs (v1 + v2 by default).
fidget *args:
    ./fidget/fidget.sh {{ args }}

# Export the 2D flower profile as SVG for a quick geometry check.
fidget-2d:
    mkdir -p build
    openscad-nightly -o build/fidget-2d.svg fidget/fidget-2d.scad

# Render a PNG preview of fidget v2 and open it if a display exists.
preview:
    mkdir -p build
    openscad-nightly -o build/fidget-v2.png --imgsize=1200,900 --viewall --autocenter fidget/fidget-v2.scad
    @if [ -n "$${DISPLAY:-}" ] && command -v xdg-open >/dev/null; then xdg-open build/fidget-v2.png; else echo "Wrote build/fidget-v2.png"; fi
