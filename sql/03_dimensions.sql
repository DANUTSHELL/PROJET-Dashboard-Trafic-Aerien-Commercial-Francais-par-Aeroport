-- 03 : tables de dimensions (schéma dw), vides sauf le membre « Inconnu » de clé -1.
-- Clés de substitution numériques sans signification (IDENTITY), sauf d_temps (AAAAMM).
-- Relançable sans erreur. Les faits pointent vers les dimensions : on les supprime d'abord.
-- Attention : relancer ce script vide l'entrepôt (dimensions et faits). Il faut ensuite relancer
-- 04_faits.sql puis tout le chargement (20_dim_temps, 21_dim_aeroport, faits). Pour une simple
-- mise à jour des dimensions, relancer seulement les scripts 20 et 21, qui utilisent MERGE.

USE TraficAerien;
GO

DROP TABLE IF EXISTS dw.f_trafic_aeroport, dw.f_trafic_liaison, dw.f_trafic_compagnie;
DROP TABLE IF EXISTS dw.d_temps, dw.d_aeroport, dw.d_faisceau, dw.d_pays, dw.d_compagnie;
GO

-- Dimension conforme partagée par les trois étoiles (@DANUTSHELL)
CREATE TABLE dw.d_temps (
    id_temps   INT          NOT NULL CONSTRAINT pk_d_temps PRIMARY KEY,  -- AAAAMM, ex. 201007
    annee      SMALLINT     NOT NULL,
    trimestre  TINYINT      NOT NULL,
    mois       TINYINT      NOT NULL,
    nom_mois   NVARCHAR(10) NOT NULL,                                     -- « Juillet »
    annee_mois CHAR(7)      NOT NULL,                                     -- « 2010-07 »
    periode    NVARCHAR(20) NOT NULL                                      -- Avant-crise, Crise sanitaire, Reprise
);

-- Étoile APT (@DANUTSHELL)
CREATE TABLE dw.d_aeroport (
    id_aeroport INT IDENTITY(1, 1) NOT NULL CONSTRAINT pk_d_aeroport PRIMARY KEY,
    code_oaci   NVARCHAR(10)  NOT NULL CONSTRAINT uq_d_aeroport_code UNIQUE,
    nom         NVARCHAR(100) NOT NULL,
    zone        NVARCHAR(20)  NOT NULL,                                   -- Métropole, Outre-mer
    region      NVARCHAR(50)  NOT NULL,
    categorie   NVARCHAR(30)  NOT NULL,
    est_pseudo  BIT           NOT NULL CONSTRAINT df_d_aeroport_pseudo DEFAULT 0  -- ZZMT, ZZOM
);

-- Étoile LSN (@jules-gillet)
CREATE TABLE dw.d_faisceau (
    id_faisceau INT IDENTITY(1, 1) NOT NULL CONSTRAINT pk_d_faisceau PRIMARY KEY,
    code        NVARCHAR(20)  NOT NULL CONSTRAINT uq_d_faisceau_code UNIQUE,
    libelle     NVARCHAR(50)  NOT NULL,
    segment     NVARCHAR(20)  NOT NULL                                    -- Intérieur, International
);

-- Dimension conforme LSN et CIE (@jules-gillet)
CREATE TABLE dw.d_pays (
    id_pays   INT IDENTITY(1, 1) NOT NULL CONSTRAINT pk_d_pays PRIMARY KEY,
    nom       NVARCHAR(100) NOT NULL CONSTRAINT uq_d_pays_nom UNIQUE,
    continent NVARCHAR(50)  NOT NULL
);

-- Étoile CIE (@thibault-dlb)
CREATE TABLE dw.d_compagnie (
    id_compagnie INT IDENTITY(1, 1) NOT NULL CONSTRAINT pk_d_compagnie PRIMARY KEY,
    code         NVARCHAR(20)  NOT NULL CONSTRAINT uq_d_compagnie_code UNIQUE,
    nom          NVARCHAR(100) NOT NULL,
    groupe       NVARCHAR(100) NOT NULL,
    modele       NVARCHAR(30)  NOT NULL
);
GO

-- Membre « Inconnu » : un fait dont la référence manque pointe vers -1 au lieu d'être rejeté.
INSERT INTO dw.d_temps (id_temps, annee, trimestre, mois, nom_mois, annee_mois, periode)
VALUES (-1, 0, 0, 0, N'Inconnu', '0000-00', N'Inconnue');

SET IDENTITY_INSERT dw.d_aeroport ON;
INSERT INTO dw.d_aeroport (id_aeroport, code_oaci, nom, zone, region, categorie, est_pseudo)
VALUES (-1, N'?', N'Inconnu', N'Inconnue', N'Inconnue', N'Inconnue', 1);
SET IDENTITY_INSERT dw.d_aeroport OFF;

SET IDENTITY_INSERT dw.d_faisceau ON;
INSERT INTO dw.d_faisceau (id_faisceau, code, libelle, segment) VALUES (-1, N'?', N'Inconnu', N'Inconnu');
SET IDENTITY_INSERT dw.d_faisceau OFF;

SET IDENTITY_INSERT dw.d_pays ON;
INSERT INTO dw.d_pays (id_pays, nom, continent) VALUES (-1, N'Inconnu', N'Inconnu');
SET IDENTITY_INSERT dw.d_pays OFF;

SET IDENTITY_INSERT dw.d_compagnie ON;
INSERT INTO dw.d_compagnie (id_compagnie, code, nom, groupe, modele)
VALUES (-1, N'?', N'Inconnue', N'Inconnu', N'Non classée');
SET IDENTITY_INSERT dw.d_compagnie OFF;
GO
