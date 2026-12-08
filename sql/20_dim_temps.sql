-- 20 : alimentation de dw.d_temps, dimension conforme des trois étoiles (@DANUTSHELL).
-- Un membre par mois de @debut à @fin ; clé id_temps = AAAAMM, calculable par chaque package sans lire la table.
-- Périodes : règle de data/ref/SOURCES.md (crise sanitaire de mars 2020 à février 2022).
-- Exécuté par le package SSIS 20_dim_temps.dtsx. Relançable : MERGE met à jour sans supprimer,
-- les faits déjà chargés restent valides.

USE TraficAerien;
GO

DECLARE @debut DATE = '1990-01-01';
DECLARE @fin   DATE = '2025-12-01';  -- à avancer d'un an à chaque nouvelle livraison DGAC

WITH n AS (
    SELECT TOP (DATEDIFF(MONTH, @debut, @fin) + 1)
           ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) - 1 AS i
    FROM sys.all_columns
),
m AS (
    SELECT DATEADD(MONTH, i, @debut) AS d FROM n
),
src AS (
    SELECT YEAR(d) * 100 + MONTH(d)                       AS id_temps,
           YEAR(d)                                       AS annee,
           DATEPART(QUARTER, d)                          AS trimestre,
           MONTH(d)                                      AS mois,
           CHOOSE(MONTH(d), N'Janvier', N'Février', N'Mars', N'Avril', N'Mai', N'Juin',
                  N'Juillet', N'Août', N'Septembre', N'Octobre', N'Novembre', N'Décembre') AS nom_mois,
           CONVERT(CHAR(7), d, 126)                      AS annee_mois,  -- « 2010-07 »
           CASE WHEN d < '2020-03-01' THEN N'Avant-crise'
                WHEN d < '2022-03-01' THEN N'Crise sanitaire'
                ELSE N'Reprise' END                      AS periode
    FROM m
)
MERGE dw.d_temps AS t
USING src AS s ON t.id_temps = s.id_temps
WHEN MATCHED THEN UPDATE SET
    annee = s.annee, trimestre = s.trimestre, mois = s.mois,
    nom_mois = s.nom_mois, annee_mois = s.annee_mois, periode = s.periode
WHEN NOT MATCHED THEN INSERT (id_temps, annee, trimestre, mois, nom_mois, annee_mois, periode)
    VALUES (s.id_temps, s.annee, s.trimestre, s.mois, s.nom_mois, s.annee_mois, s.periode);
GO
