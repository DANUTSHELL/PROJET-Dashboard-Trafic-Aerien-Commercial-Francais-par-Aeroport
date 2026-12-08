# Profilage des données

Résumé des notebooks de profilage (`notebooks/01_profilage_*.ipynb`). Chaque anomalie trouvée a une règle dans `docs/regles-de-nettoyage.md`.

## Série APT

Notebook : `notebooks/01_profilage_apt.ipynb`. 36 fichiers, 38 821 lignes, 147 codes d'aéroport.

### Ce qui est propre

- 12 mois dans chaque année, et l'année de chaque fichier correspond à son `ANMOIS`.
- Aucune cellule vide, aucun doublon sur le couple (`ANMOIS`, `APT`) : le grain « un aéroport, un mois » est respecté.
- Chaque code a un seul nom et une seule zone sur les 36 ans ; aucun nom n'est partagé par deux codes.
- Codes OACI tous sur 4 lettres : `LF` (92 codes, métropole), `NT`, `NW`, `FM`, `TF`, `SO`, `NL` (outre-mer) et `ZZ` (pseudo-aéroports).
- Aucun aéroport réel sous le seuil de publication (PEQ minimum 1 001).

### Volumes

| Période | Lignes par an | Aéroports publiés |
| --- | --- | --- |
| 1990 à 2019 | 1 042 à 1 188 | 100 à 115 |
| 2020 et 2021 | 816 et 886 | 93 et 94 |
| 2022 à 2025 | 987 à 997 | 97 à 101 |

La baisse de 2020-2021 est la crise sanitaire, pas un défaut des données.

### Anomalies

| N° | Anomalie | Ampleur |
| --- | --- | --- |
| A1 | Pseudo-aéroports `ZZMT` et `ZZOM` (« AUTRES APT ») : regroupement des aéroports sous le seuil | 864 lignes (432 chacun) |
| A2 | Noms de `ZZMT` et `ZZOM` précédés d'une espace (`' AUTRES APT (MT)'`) | 864 lignes |
| A3 | Fret au départ négatif (-0,1 ou -0,2 t), petits aéroports de Polynésie, 2019 à 2023 | 19 lignes |
| A4 | Présence intermittente : seuls 67 codes sur 147 sont présents les 36 ans, 19 les 432 mois ; 45 apparaissent après 1990, 50 disparaissent avant 2025, 41 ont des années manquantes | 80 codes |
| A5 | `APT_PEQ` diffère de PAX + 10 × FRP au-delà de l'arrondi (écart de 6 à 15) | 38 lignes, toutes `ZZOM` |
| A6 | Paris-Le Bourget (`LFPB`) : présent seulement depuis 2010, données estimées de 2020 à 2023 (notice) | 192 lignes |
| A7 | Écarts notice / fichiers : colonne `APT_PEQ` au lieu de `APT_UDT`, zones `MT`/`OM` au lieu de `M`/`O` | toute la série |

## Série LSN

À compléter par @jules-gillet.

## Série CIE

À compléter par @thibault-dlb.
