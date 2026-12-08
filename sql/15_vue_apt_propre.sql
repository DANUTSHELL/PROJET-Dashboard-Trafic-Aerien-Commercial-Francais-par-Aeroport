-- 15 : vue de nettoyage de la série APT (@DANUTSHELL), étape 4.3.
-- Lit stg.apt (texte brut des CSV) et applique les règles de docs/regles-de-nettoyage.md.
-- Source du package 21_dim_aeroport (via 21_dim_aeroport.sql) et du flux de données de 30_fait_aeroport.dtsx,
-- qui remplace code_oaci et id_temps par les clés de substitution (recherches sur d_aeroport et d_temps).
-- NULLIF(..., '') puis TRY_CAST : une cellule vide ou non convertible devient NULL, refusée ensuite par les
-- colonnes NOT NULL des faits (le chargement échoue au lieu d'inventer une valeur) ; ctl_integrite_apt.sql
-- compte ces lignes. Sans NULLIF, TRY_CAST('' AS INT) renverrait 0 et une cellule vide passerait inaperçue.

USE TraficAerien;
GO

CREATE OR ALTER VIEW stg.v_apt_propre AS
WITH c AS (
    SELECT TRY_CAST(NULLIF(LTRIM(RTRIM(ANMOIS)), '') AS INT)       AS id_temps,
           LTRIM(RTRIM(APT))                                        AS code_oaci,
           LTRIM(RTRIM(APT_NOM))                                    AS nom,          -- A2
           LTRIM(RTRIM(APT_ZON))                                    AS code_zone,
           TRY_CAST(NULLIF(LTRIM(RTRIM(APT_PAX_dep)), '') AS INT)  AS pax_depart,
           TRY_CAST(NULLIF(LTRIM(RTRIM(APT_PAX_arr)), '') AS INT)  AS pax_arrivee,
           TRY_CAST(NULLIF(LTRIM(RTRIM(APT_PAX_tr)), '') AS INT)   AS pax_transit,
           TRY_CAST(REPLACE(APT_FRP_dep, ',', '.') AS DECIMAL(12,1)) AS fret_dep,
           TRY_CAST(REPLACE(APT_FRP_arr, ',', '.') AS DECIMAL(12,1)) AS fret_arr,
           TRY_CAST(NULLIF(LTRIM(RTRIM(APT_NMVT_mxt)), '') AS INT) AS mvt_mixtes,
           TRY_CAST(NULLIF(LTRIM(RTRIM(APT_NMVT_cgo)), '') AS INT) AS mvt_cargo,
           fichier_source
    FROM stg.apt
)
SELECT id_temps,
       code_oaci,
       nom,
       CASE code_zone WHEN 'MT' THEN N'Métropole' WHEN 'OM' THEN N'Outre-mer' END AS zone,  -- A7
       pax_depart,
       pax_arrivee,
       pax_transit,
       CASE WHEN fret_dep < 0 THEN 0 ELSE fret_dep END AS fret_depart_t,   -- A3
       CASE WHEN fret_arr < 0 THEN 0 ELSE fret_arr END AS fret_arrivee_t,  -- A3
       mvt_mixtes,
       mvt_cargo,
       fichier_source
FROM c;
GO
