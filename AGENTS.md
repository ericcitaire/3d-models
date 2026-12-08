# AGENTS.md

## Projet

Collection de modèles OpenSCAD. Les sources `.scad` sont la référence ; les
exports `.stl`, `.png` et `.svg` sont générés et ne doivent pas être édités à
la main.

## Commandes

Le [`justfile`](justfile) est la source de vérité (`just --list`) :

- `just fidget [v1|v2]` — génère les STL du fidget.
- `just fidget-2d` — exporte le profil 2D dans `build/fidget-2d.svg`.
- `just preview` — rend `build/fidget-v2.png` et l'ouvre si un affichage existe.

`openscad-nightly` est requis ; `fidget.sh` accepte
`OPENSCAD=/chemin/vers/openscad`.

## Scripts T3

[`t3.scripts.json`](t3.scripts.json) expose ces recettes à T3. Pour un nouvel
environnement, retrouver le projet avec `t3_project_list`, puis appliquer son
tableau `scripts` avec `t3_project_update` (le tableau remplace toute la
liste). Les scripts T3 ne sont pas versionnés ; ce
fichier l'est. `just` doit être installé (`cargo install just`).
