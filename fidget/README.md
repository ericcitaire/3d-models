# Fidget — fleur torsadée

Fidget en forme de fleur torsadée, imprimé en deux pièces :

- un **corps** (`in`) : la fleur, extrudée en spirale puis rognée par un
  ellipsoïde ;
- une **coque** (`out`) : un cylindre chanfreiné, évidé par un tore et par la
  même fleur spiralée, pour que le corps tourne dedans.

Deux variantes, `v1` et `v2`, qui ne diffèrent que par quelques paramètres.

## Générer les STL

Le script utilise OpenSCAD (`openscad-nightly` par défaut, surchargeable) et
écrit dans son propre dossier :

```sh
./fidget.sh            # v1 et v2
./fidget.sh v2         # v2 seulement
OPENSCAD=/usr/bin/openscad ./fidget.sh
```

Pour chaque variante il produit :

| Fichier | Contenu |
|---|---|
| `fidget-v1_in.stl` | corps seul |
| `fidget-v1_out.stl` | coque seule |
| `fidget-v1.stl` | les deux, côte à côte |

## Travailler à la main

```sh
openscad fidget-v1.scad                     # ouverture dans l'interface
openscad -o fidget-v2_in.stl -D 'part="in"' fidget-v2.scad
```

La variable `part` vaut `"all"` (défaut), `"in"` ou `"out"`.

## Fichiers

| Fichier | Rôle |
|---|---|
| `fidget-lib.scad` | toute la géométrie : profils 2D, pièces 3D, assemblage. Aucun rendu au niveau racine. |
| `fidget-v1.scad` | variante 1 : nomme le fichier, choisit la pièce, surcharge les paramètres, appelle `build()`. |
| `fidget-v2.scad` | idem pour la variante 2. |
| `fidget.sh` | génère les STL des deux variantes. |

## Paramètres

Valeurs partagées, en tête de `fidget-lib.scad` :

| Paramètre | Valeur | Rôle |
|---|---|---|
| `height` | 50 | hauteur totale |
| `petal_count` | 8 | nombre de pétales |
| `petal_distance` | 15 | distance du centre au centre d'un pétale |
| `petal_radius` | 4.5 | rayon d'un pétale (surchargé par variante) |
| `petal_width` | 2.5 | largeur d'un rayon |

Valeurs par variante :

| Paramètre | v1 | v2 | Rôle |
|---|---|---|---|
| `petal_radius` | 4.5 | 4.8 | rayon des pétales |
| `twist` | -300 | -220 | rotation de l'extrusion, en degrés |
| `ring_radius` | 39 | 41 | rayon du tore qui évide la coque |
| `tube_ratio` | 1.8 | 1.75 | `height / tube_ratio` = rayon du tore |
| `shell_radius` | 21 | 22 | rayon extérieur de la coque |
| `fillet_scope` | `"flower"` | `"branch"` | algorithme de congé du profil (voir plus bas) |

Les variantes surchargent ces variables **après** l'`include` et **avant**
`build()` ; c'est pour cela que ce sont des variables et non des valeurs par
défaut de modules.

## Le congé du profil (fillet)

Le profil de la fleur est adouci par une fermeture morphologique (un
« Minkowski inversé ») : `rounded_flower()` dans `fidget-lib.scad`. Le disque de
fermeture a le rayon `erosion` (1 mm).

Deux stratégies, choisies par `fillet_scope` :

- `"branch"` (défaut) : un congé par branche (un pétale + son rayon + le
  noyau), puis union des branches. Le disque ne voit qu'une branche, donc il ne
  peut jamais combler l'espace entre deux pétales voisins, quelle que soit leur
  taille.
- `"flower"` : un seul congé sur la fleur entière. C'est le profil historique.
  Il comble aussi le passage entre deux pétales dès que
  `2 * petal_distance * sin(180 / petal_count) - 2 * petal_radius` devient
  inférieur à ~2 mm (soit `petal_radius` au-delà de ~4.85 avec les valeurs par
  défaut). **Figé** : c'est le profil avec lequel les coques de v1 déjà
  imprimées ont été découpées, donc la v1 le conserve pour rester compatible.

La v2, sans contrainte de compatibilité, utilise `"branch"`.
