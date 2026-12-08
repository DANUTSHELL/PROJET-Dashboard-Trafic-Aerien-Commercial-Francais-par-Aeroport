-- Contrôles d'intégrité et de règles métier de la série APT (@DANUTSHELL), étapes 5.3.
-- Règles de nettoyage : docs/regles-de-nettoyage.md (A1 à A7).

USE TraficAerien;
GO

WITH s AS (  -- valeurs brutes converties comme dans SSIS (virgule décimale)
    SELECT LTRIM(RTRIM(APT)) AS apt,
           TRY_CAST(NULLIF(LTRIM(RTRIM(APT_PEQ)), '') AS INT) AS peq,
           TRY_CAST(APT_PAX_dep AS INT) + TRY_CAST(APT_PAX_arr AS INT) + TRY_CAST(APT_PAX_tr AS INT) AS pax,
           TRY_CAST(REPLACE(APT_FRP_dep, ',', '.') AS DECIMAL(12,1)) AS frp_dep,
           TRY_CAST(REPLACE(APT_FRP_arr, ',', '.') AS DECIMAL(12,1)) AS frp_arr
    FROM stg.apt
),
c (controle, attendu, obtenu) AS (
    SELECT N'Lignes brutes non convertibles (vue stg.v_apt_propre)', 0,
           (SELECT COUNT(*) FROM stg.v_apt_propre
            WHERE id_temps IS NULL OR code_oaci IS NULL OR code_oaci = N'' OR zone IS NULL
               OR pax_depart IS NULL OR pax_arrivee IS NULL OR pax_transit IS NULL
               OR fret_depart_t IS NULL OR fret_arrivee_t IS NULL OR mvt_mixtes IS NULL OR mvt_cargo IS NULL)
    UNION ALL
    SELECT N'PEQ brut non convertible', 0,
           (SELECT COUNT(*) FROM s WHERE peq IS NULL)
    UNION ALL
    SELECT N'Faits rattachés à l''aéroport Inconnu (-1)', 0,
           (SELECT COUNT(*) FROM dw.f_trafic_aeroport WHERE id_aeroport = -1)
    UNION ALL
    SELECT N'Faits rattachés au mois Inconnu (-1)', 0,
           (SELECT COUNT(*) FROM dw.f_trafic_aeroport WHERE id_temps = -1)
    UNION ALL
    SELECT N'Faits avec une valeur négative', 0,
           (SELECT COUNT(*) FROM dw.f_trafic_aeroport
            WHERE pax_depart < 0 OR pax_arrivee < 0 OR pax_transit < 0 OR fret_depart_t < 0
               OR fret_arrivee_t < 0 OR mvt_mixtes < 0 OR mvt_cargo < 0)
    UNION ALL
    SELECT N'A3 : fret brut négatif corrigé à 0', 19,
           (SELECT COUNT(*) FROM s WHERE frp_dep < 0 OR frp_arr < 0)
    UNION ALL
    SELECT N'A1 : pseudo-aéroports marqués (ZZMT, ZZOM)', 2,
           (SELECT COUNT(*) FROM dw.d_aeroport WHERE code_oaci IN (N'ZZMT', N'ZZOM') AND est_pseudo = 1)
    UNION ALL
    SELECT N'A2 : noms avec espaces en trop dans d_aeroport', 0,
           (SELECT COUNT(*) FROM dw.d_aeroport WHERE nom <> LTRIM(RTRIM(nom)))
    UNION ALL
    SELECT N'Aéroports sans région ou sans catégorie', 0,
           (SELECT COUNT(*) FROM dw.d_aeroport
            WHERE id_aeroport <> -1 AND (region IN (N'', N'Inconnue') OR categorie IN (N'', N'Inconnue')))
    UNION ALL
    SELECT N'A5 : écart PEQ recalculé > 15 (arrondi DGAC)', 0,
           (SELECT COUNT(*) FROM s WHERE ABS(peq - (pax + 10 * (frp_dep + frp_arr))) > 15)
    UNION ALL
    SELECT N'A5 : écart PEQ > 5, attendu sur ZZOM seulement', 38,
           (SELECT COUNT(*) FROM s WHERE apt = N'ZZOM' AND ABS(peq - (pax + 10 * (frp_dep + frp_arr))) > 5)
)
SELECT controle, attendu, obtenu,
       CASE WHEN attendu = obtenu THEN 'OK' ELSE 'ECART' END AS statut
FROM c;
GO
