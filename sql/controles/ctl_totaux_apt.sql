-- Contrôles de totaux de la série APT (@DANUTSHELL), étape 5.2.
-- Passagers = départs + arrivées + transit. Valeurs attendues calculées sur les CSV 1990-2025.
-- Les totaux annuels sont en millions, arrondis à 0,1 ; les témoins sont exacts.

USE TraficAerien;
GO

WITH f AS (
    SELECT id_temps, id_aeroport,
           CAST(pax_depart AS BIGINT) + pax_arrivee + pax_transit AS pax
    FROM dw.f_trafic_aeroport
),
annuel AS (
    SELECT id_temps / 100 AS annee, CAST(ROUND(SUM(pax) / 1000000.0, 1) AS DECIMAL(9,1)) AS pax_m FROM f GROUP BY id_temps / 100
),
c (controle, attendu, obtenu) AS (
    SELECT N'Passagers 1990 (M)', 88.1,  (SELECT pax_m FROM annuel WHERE annee = 1990) UNION ALL
    SELECT N'Passagers 2000 (M)', 135.6, (SELECT pax_m FROM annuel WHERE annee = 2000) UNION ALL
    SELECT N'Passagers 2010 (M)', 153.6, (SELECT pax_m FROM annuel WHERE annee = 2010) UNION ALL
    SELECT N'Passagers 2019 (M)', 214.4, (SELECT pax_m FROM annuel WHERE annee = 2019) UNION ALL
    SELECT N'Passagers 2020 (M)', 70.1,  (SELECT pax_m FROM annuel WHERE annee = 2020) UNION ALL
    SELECT N'Passagers 2025 (M)', 210.6, (SELECT pax_m FROM annuel WHERE annee = 2025) UNION ALL
    SELECT N'Passagers janvier 1990', 6356709,  (SELECT SUM(pax) FROM f WHERE id_temps = 199001) UNION ALL
    SELECT N'Passagers août 2019',    21592030, (SELECT SUM(pax) FROM f WHERE id_temps = 201908) UNION ALL
    SELECT N'Passagers avril 2020',   184299,   (SELECT SUM(pax) FROM f WHERE id_temps = 202004) UNION ALL
    SELECT N'Passagers août 2025',    21479152, (SELECT SUM(pax) FROM f WHERE id_temps = 202508) UNION ALL
    SELECT N'Passagers Bordeaux-Mérignac (LFBD) 2019', 7692945,
           (SELECT SUM(f.pax) FROM f JOIN dw.d_aeroport a ON a.id_aeroport = f.id_aeroport
            WHERE a.code_oaci = N'LFBD' AND f.id_temps BETWEEN 201901 AND 201912) UNION ALL
    -- 2 626 367,8 t dans le CSV, + 0,1 t : fret négatif de Maupiti (03/2019) remis à 0 (règle A3)
    SELECT N'Fret 2019 (t), après règle A3', 2626367.9,
           (SELECT SUM(fret_depart_t + fret_arrivee_t) FROM dw.f_trafic_aeroport WHERE id_temps BETWEEN 201901 AND 201912) UNION ALL
    SELECT N'Mouvements 2019', 1958015,
           (SELECT SUM(mvt_mixtes + mvt_cargo) FROM dw.f_trafic_aeroport WHERE id_temps BETWEEN 201901 AND 201912)
)
SELECT controle, attendu, obtenu,
       CASE WHEN attendu = obtenu THEN 'OK' ELSE 'ECART' END AS statut
FROM c;
GO
