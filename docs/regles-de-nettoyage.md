# Règles de nettoyage

Une règle par anomalie relevée dans `docs/profilage.md`. Décisions possibles : corriger, regrouper, signaler ou ignorer. Les CSV de `data/raw/` ne sont jamais modifiés : les règles s'appliquent dans les packages SSIS.

## Série APT

| N° | Anomalie | Décision | Règle appliquée dans SSIS | Justification |
| --- | --- | --- | --- | --- |
| A1 | Pseudo-aéroports `ZZMT`, `ZZOM` | Signaler | Gardés dans `d_aeroport` comme pseudo-membres, avec un indicateur `est_pseudo = 1` et les libellés « Autres aéroports (métropole) » et « Autres aéroports (outre-mer) ». Exclus des classements d'aéroports dans Power BI. | Les retirer fausserait les totaux ; les classer avec les vrais aéroports fausserait les palmarès. |
| A2 | Espace en tête des noms | Corriger | `TRIM` sur `APT_NOM` au chargement. | Défaut de mise en forme sans valeur. |
| A3 | Fret au départ négatif | Corriger | Valeur négative remplacée par 0 ; le nombre de lignes corrigées (19 attendues) est vérifié dans les contrôles. | Erreur d'arrondi de la source (-0,2 t au plus) ; un tonnage négatif n'a pas de sens. |
| A4 | Présence intermittente des aéroports | Signaler | Pas de ligne à zéro créée pour un mois absent. `d_aeroport` contient les 147 codes. Les visuels d'évolution précisent qu'une absence signifie « sous le seuil ». | Absent ne veut pas dire fermé : l'aéroport est passé sous 1 UDT. Créer des zéros inventerait des données. |
| A5 | Écart PEQ sur `ZZOM` | Ignorer | `APT_PEQ` chargé tel que publié par la DGAC. | Écart de 15 PEQ au plus sur des totaux d'environ 10 000 : arrondi d'agrégation de la source. |
| A6 | Paris-Le Bourget | Signaler | Données chargées telles quelles ; note sur les visuels qui montrent `LFPB` : « pas de donnée avant 2010, estimées de 2020 à 2023 ». | Seule la DGAC peut corriger ; l'utilisateur doit être prévenu. |
| A7 | Écarts notice / fichiers | Ignorer | Les noms et codes des fichiers font foi (`APT_PEQ`, `MT`/`OM`) ; écarts documentés dans `docs/dictionnaire-des-donnees.md`. | Les données sont cohérentes entre elles ; seule la notice est en retard. |

Rappel hors anomalie : APT compte le trafic domestique deux fois (départ et arrivée). Ne jamais additionner APT avec LSN ou CIE.

## Série LSN

À compléter par @jules-gillet.

## Série CIE

À compléter par @thibault-dlb.
