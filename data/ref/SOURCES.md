# Sources des tables de référence

Tables d'enrichissement de `data/ref/` : séparateur `;`, UTF-8, une ligne d'en-tête. Chaque table indique ici sa source et ses règles, tenues par son responsable.

## `ref_aeroport.csv` (@DANUTSHELL)

Colonnes : `code_oaci;region;categorie`. Une ligne par code OACI présent au moins une fois dans APT de 1990 à 2025, soit 147 lignes, pseudo-aéroports compris.

### Région

Source : la commune de l'aéroport (`APT_NOM` et code OACI), rattachée au découpage régional en vigueur depuis 2016.

- Métropole : les 13 régions.
- Outre-mer : Guadeloupe, Martinique, Guyane, La Réunion, Mayotte, ainsi que les collectivités Saint-Pierre-et-Miquelon, Saint-Martin, Saint-Barthélemy, Wallis-et-Futuna, Polynésie française et Nouvelle-Calédonie. Marie-Galante et Les Saintes sont rattachées à la Guadeloupe ; Saint-Pierre-Pierrefonds à La Réunion.
- Pseudo-aéroports : `ZZMT` en « Autres métropole », `ZZOM` en « Autres outre-mer ».
- Aéroports à la limite d'une région : Bâle-Mulhouse (`LFSB`, commune de Saint-Louis) en Grand Est ; Brive-Souillac (`LFSL`, commune de Nespouls) en Nouvelle-Aquitaine.

### Catégorie

Règle appliquée dans cet ordre, la première qui convient l'emporte. Mesures calculées sur les CSV APT, sur l'**année de référence** : 2019 si l'aéroport y a ses 12 mois, sinon sa dernière année complète.

| Catégorie | Règle | Aéroports |
| --- | --- | --- |
| `Autres` | Pseudo-aéroport (`ZZMT`, `ZZOM`) | 2 |
| `Hub parisien` | `LFPG` (Roissy-Charles-de-Gaulle) et `LFPO` (Orly) | 2 |
| `Outre-mer` | Zone `OM` | 55 |
| `Grand régional` | Au moins 5 millions de passagers sur l'année de référence | 7 |
| `Touristique` | Au moins 100 000 passagers et un mois de pointe au moins 4 fois plus chargé que le mois le plus creux | 12 |
| `Régional` | Tous les autres aéroports de métropole | 69 |

- Grands régionaux (2019) : Nice, Lyon-Saint-Exupéry, Marseille, Toulouse, Bâle-Mulhouse, Bordeaux, Nantes. Beauvais (4,0 millions) reste régional.
- Touristiques (rapport pointe / creux) : Figari (48), Chambéry (30), Grenoble (27), Biarritz (27), Deauville (15), La Rochelle (11), Calvi (10), Bergerac (8), Béziers (6), Tarbes-Lourdes (6), Ajaccio (6), Bastia (5). Saisonnalité d'été (Corse, côte atlantique), de ski (Chambéry, Grenoble) ou de pèlerinage (Lourdes). Année de référence 2019, sauf Chambéry (2001), Grenoble (2008) et Deauville (2018), incomplets en 2019.
- Le seuil de 100 000 passagers écarte les petits aéroports dont le rapport pointe / creux vient de quelques vols isolés (Châteauroux, Saint-Nazaire, Albert-Bray : vols cargo ou industriels).
- 43 aéroports n'ont aucune année complète (présents quelques mois sous le seuil) : ils prennent la catégorie de leur zone, `Régional` ou `Outre-mer`.
- La catégorie est fixe dans le temps : un aéroport garde la même sur toute la période.

## Périodes de `d_temps` (@DANUTSHELL)

Pas de fichier : la période se calcule à partir de `id_temps` (`AAAAMM`) au chargement de `d_temps`.

| Période | Mois | Règle |
| --- | --- | --- |
| `Avant-crise` | jusqu'à février 2020 | Trafic normal |
| `Crise sanitaire` | mars 2020 à février 2022 | Trafic total APT sous 70 % du même mois de 2019 |
| `Reprise` | à partir de mars 2022 | Trafic revenu au-dessus de 70 % de 2019 |

Mesure sur APT, trafic total en passagers rapporté au même mois de 2019 : 43 % en mars 2020, 1 % en avril 2020, entre 14 % et 68 % sur toute l'année 2021, 53 % en janvier 2022 (vague Omicron), 65 % en février 2022, puis 70 % en mars 2022 et 87 % dès mai 2022. La borne de fin de crise est donc février 2022 et non décembre 2021 : janvier et février 2022 sont encore loin du niveau de 2019. Elle coïncide avec la suspension du passe vaccinal, le 14 mars 2022.
