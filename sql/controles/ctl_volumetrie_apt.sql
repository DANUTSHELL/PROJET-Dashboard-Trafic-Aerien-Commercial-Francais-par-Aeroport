-- Contrôles de volumétrie de la série APT (@DANUTSHELL), étape 5.1.
-- Valeurs attendues mesurées sur les CSV 1990-2025 (docs/profilage.md, docs/feuille-de-route.md).
-- Chaque ligne doit afficher OK ; un ECART s'explique dans docs/controles.md.
-- À lancer après le chargement complet (stg, dimensions et faits) : tant que
-- dw.f_trafic_aeroport est vide, les contrôles qui lisent les faits affichent ECART.

USE TraficAerien;
GO

WITH c (controle, attendu, obtenu) AS (
    SELECT N'Lignes stg.apt = lignes des 36 CSV', 38821,
           (SELECT COUNT(*) FROM stg.apt)
    UNION ALL
    SELECT N'Fichiers distincts dans stg.apt', 36,
           (SELECT COUNT(DISTINCT fichier_source) FROM stg.apt)
    UNION ALL
    SELECT N'Lignes f_trafic_aeroport = lignes stg.apt', 38821,
           (SELECT COUNT(*) FROM dw.f_trafic_aeroport)
    UNION ALL
    SELECT N'Lignes de faits en 2025', 990,
           (SELECT COUNT(*) FROM dw.f_trafic_aeroport WHERE id_temps BETWEEN 202501 AND 202512)
    UNION ALL
    SELECT N'Années de faits sans 12 mois', 0,
           (SELECT COUNT(*) FROM (SELECT id_temps / 100 AS annee FROM dw.f_trafic_aeroport
                                  GROUP BY id_temps / 100 HAVING COUNT(DISTINCT id_temps) <> 12) a)
    UNION ALL
    SELECT N'Mois dans d_temps (hors Inconnu)', 432,
           (SELECT COUNT(*) FROM dw.d_temps WHERE id_temps <> -1)
    UNION ALL
    SELECT N'Aéroports dans d_aeroport (hors Inconnu)', 147,
           (SELECT COUNT(*) FROM dw.d_aeroport WHERE id_aeroport <> -1)
    UNION ALL
    SELECT N'Aéroports présents en 2025, pseudo compris', 97,
           (SELECT COUNT(DISTINCT id_aeroport) FROM dw.f_trafic_aeroport WHERE id_temps BETWEEN 202501 AND 202512)
    UNION ALL
    SELECT N'Aéroports présents les 36 ans', 67,
           (SELECT COUNT(*) FROM (SELECT id_aeroport FROM dw.f_trafic_aeroport
                                  GROUP BY id_aeroport HAVING COUNT(DISTINCT id_temps / 100) = 36) a)
)
SELECT controle, attendu, obtenu,
       CASE WHEN attendu = obtenu THEN 'OK' ELSE 'ECART' END AS statut
FROM c;
GO
