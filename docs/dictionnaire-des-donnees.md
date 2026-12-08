# Dictionnaire des données

Description des colonnes des séries DGAC retenues, d'après les notices (`docs/notices/`) et vérifiée sur les CSV de `data/raw/`. Chaque série a sa section, tenue par son responsable.

Format commun des CSV : séparateur `;`, décimales à la virgule, UTF-8 avec BOM, un fichier par année.

## Définitions utiles

| Terme | Définition |
| --- | --- |
| Passager équivalent (PEQ) | Mesure qui additionne passagers et fret : 1 PEQ = 1 passager = 100 kg de fret ou de poste. Donc PEQ = passagers + 10 × fret en tonnes. |
| Unité de trafic (UDT) | 1 UDT = 1 000 passagers ou 100 kg de fret ou de poste, soit 1 000 PEQ. Seuil de publication : un aéroport n'apparaît en détail que s'il atteint 1 UDT dans le mois. |
| Mouvement commercial | Un atterrissage ou un décollage d'un vol commercial. Un vol aller-retour compte donc deux mouvements à l'aéroport. |
| Passager en transit | Passager qui repart avec le même avion sans le quitter ; compté une seule fois (sans double compte). |

## Série APT : trafic par aéroport

Fichiers `data/raw/apt/ASP_APT_AAAA.csv`, 1990 à 2025, 38 821 lignes. Grain : un aéroport et un mois. Notice : `docs/notices/notice-asp-serie-apt.pdf`.

| Colonne | Signification | Type | Unité | Exemple |
| --- | --- | --- | --- | --- |
| `ANMOIS` | Mois du trafic, au format `AAAAMM` | Texte (6 car.) | Mois | `201810` |
| `APT` | Code OACI de l'aéroport | Texte (4 car.) | | `TFFR` |
| `APT_NOM` | Nom de l'aéroport | Texte | | `GUADELOUPE-MARYSE CONDE` |
| `APT_ZON` | Zone : `MT` métropole, `OM` outre-mer | Texte (2 car.) | | `OM` |
| `APT_PEQ` | Trafic total en passagers équivalents | Entier | PEQ | `166051` |
| `APT_PAX_dep` | Passagers au départ | Entier | Passagers | `69918` |
| `APT_PAX_arr` | Passagers à l'arrivée | Entier | Passagers | `79284` |
| `APT_PAX_tr` | Passagers en transit, comptés une fois | Entier | Passagers | `5902` |
| `APT_FRP_dep` | Fret et poste au départ | Décimal (1 déc.) | Tonnes | `237,7` |
| `APT_FRP_arr` | Fret et poste à l'arrivée | Décimal (1 déc.) | Tonnes | `857,0` |
| `APT_NMVT_mxt` | Mouvements commerciaux mixtes (passagers et fret), arrivées et départs | Entier | Mouvements | `2082` |
| `APT_NMVT_cgo` | Mouvements commerciaux tout-cargo, arrivées et départs | Entier | Mouvements | `62` |

Écarts entre la notice et les fichiers :

- La notice décrit une colonne `APT_UDT` ; les fichiers ont `APT_PEQ`. Les valeurs sont des passagers équivalents : `APT_PEQ = APT_PAX_dep + APT_PAX_arr + APT_PAX_tr + 10 × (APT_FRP_dep + APT_FRP_arr)` à l'arrondi près (écart de 1 au plus sur 99,2 % des lignes, 15 au plus). Le minimum observé, 1 001, correspond bien au seuil de 1 UDT.
- La notice code la zone `M` et `O` ; les fichiers utilisent `MT` et `OM`.

Points d'attention pour la suite :

- Pseudo-aéroports `ZZMT` et `ZZOM` : regroupement des aéroports sous le seuil, en métropole et en outre-mer. Ce ne sont pas de vrais aéroports.
- Le trafic domestique est compté deux fois (au départ d'un aéroport et à l'arrivée d'un autre) : ne jamais additionner APT avec LSN ou CIE.
- Paris-Le Bourget : aucune donnée avant 2010, données estimées de 2020 à 2023 (notice).
- Fret : quelques valeurs négatives (minimum -0,2 t) à traiter au profilage (1.3).

## Série LSN : trafic par faisceau et pays

À compléter par @jules-gillet.

## Série CIE : trafic par compagnie

À compléter par @thibault-dlb.
