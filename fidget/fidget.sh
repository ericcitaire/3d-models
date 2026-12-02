#!/usr/bin/env bash
#
# Génère les fichiers STL des fidgets avec OpenSCAD.
#
# Usage :
#   ./fidget.sh            # génère v1 et v2
#   ./fidget.sh v2         # génère uniquement v2
#   ./fidget.sh v1 v2      # versions explicites
#
# Pour chaque version, génère :
#   fidget-vX_in.stl   (body seul)
#   fidget-vX_out.stl  (shell seul)
#   fidget-vX.stl      (body + shell)
#
# Variable d'environnement :
#   OPENSCAD   binaire OpenSCAD à utiliser (défaut : openscad-nightly)

set -euo pipefail

OPENSCAD="${OPENSCAD:-openscad-nightly}"

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

if ! command -v "$OPENSCAD" >/dev/null 2>&1; then
    echo "Erreur : '$OPENSCAD' introuvable." >&2
    exit 1
fi

versions=("$@")
if [ "${#versions[@]}" -eq 0 ]; then
    versions=(v1 v2)
fi

for version in "${versions[@]}"; do
    case "$version" in
        v1|v2) ;;
        *)
            echo "Erreur : version inconnue '$version' (attendu : v1 ou v2)." >&2
            exit 1
            ;;
    esac

    src="fidget-${version}.scad"
    if [ ! -f "$src" ]; then
        echo "Erreur : fichier source '$src' introuvable." >&2
        exit 1
    fi

    for part in in out all; do
        case "$part" in
            in)  suffix="_in"  ;;
            out) suffix="_out" ;;
            all) suffix=""     ;;
        esac

        output="fidget-${version}${suffix}.stl"
        echo "==> $output"
        "$OPENSCAD" \
            -o "$output" \
            -D "part=\"$part\"" \
            "$src"
    done
done

echo "Terminé."
