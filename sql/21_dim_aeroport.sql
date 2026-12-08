-- 21 : alimentation de dw.d_aeroport (@DANUTSHELL), étape 4.4.
-- Un membre par code OACI vu dans APT. Dimension à évolution lente de type 1 : nom et zone
-- prennent la dernière valeur connue (mois le plus récent), sans historique.
-- Région et catégorie : data/ref/ref_aeroport.csv chargé dans stg.ref_aeroport ; « Inconnue » à défaut.
-- Pseudo-aéroports ZZMT et ZZOM : est_pseudo = 1 et libellé lisible (règle A1).
-- Exécuté par le package SSIS 21_dim_aeroport.dtsx, après 15_vue_apt_propre.sql et le chargement de stg.
-- Relançable : MERGE met à jour sans supprimer, les clés déjà utilisées par les faits restent stables.

USE TraficAerien;
GO

WITH dernier AS (
    SELECT code_oaci, nom, zone,
           ROW_NUMBER() OVER (PARTITION BY code_oaci ORDER BY id_temps DESC) AS rang
    FROM stg.v_apt_propre
),
src AS (
    SELECT d.code_oaci,
           CASE d.code_oaci WHEN N'ZZMT' THEN N'Autres aéroports (métropole)'
                            WHEN N'ZZOM' THEN N'Autres aéroports (outre-mer)'
                            ELSE d.nom END                              AS nom,
           ISNULL(d.zone, N'Inconnue')                                  AS zone,
           ISNULL(NULLIF(LTRIM(RTRIM(r.region)), N''), N'Inconnue')     AS region,
           ISNULL(NULLIF(LTRIM(RTRIM(r.categorie)), N''), N'Inconnue')  AS categorie,
           CASE WHEN d.code_oaci LIKE N'ZZ%' THEN 1 ELSE 0 END          AS est_pseudo
    FROM dernier d
    LEFT JOIN stg.ref_aeroport r ON LTRIM(RTRIM(r.code_oaci)) = d.code_oaci
    WHERE d.rang = 1
)
MERGE dw.d_aeroport AS t
USING src AS s ON t.code_oaci = s.code_oaci
WHEN MATCHED THEN UPDATE SET
    nom = s.nom, zone = s.zone, region = s.region, categorie = s.categorie, est_pseudo = s.est_pseudo
WHEN NOT MATCHED THEN INSERT (code_oaci, nom, zone, region, categorie, est_pseudo)
    VALUES (s.code_oaci, s.nom, s.zone, s.region, s.categorie, s.est_pseudo);
GO
