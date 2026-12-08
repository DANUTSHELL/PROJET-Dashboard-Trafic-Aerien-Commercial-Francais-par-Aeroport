-- 02 : tables brutes (schéma stg), une par série et par table de référence.
-- Colonnes du CSV en texte, sans contrainte : les conversions se font dans SSIS.
-- Relançable sans erreur : les tables sont recréées vides.

USE TraficAerien;
GO

DROP TABLE IF EXISTS stg.apt, stg.lsn, stg.cie, stg.ref_aeroport, stg.ref_pays, stg.ref_compagnie;
GO

-- Série APT (@DANUTSHELL)
CREATE TABLE stg.apt (
    ANMOIS          NVARCHAR(10),
    APT             NVARCHAR(10),
    APT_NOM         NVARCHAR(100),
    APT_ZON         NVARCHAR(10),
    APT_PEQ         NVARCHAR(20),
    APT_PAX_dep     NVARCHAR(20),
    APT_PAX_arr     NVARCHAR(20),
    APT_PAX_tr      NVARCHAR(20),
    APT_FRP_dep     NVARCHAR(20),
    APT_FRP_arr     NVARCHAR(20),
    APT_NMVT_mxt    NVARCHAR(20),
    APT_NMVT_cgo    NVARCHAR(20),
    fichier_source  NVARCHAR(260),
    date_chargement DATETIME2(0) DEFAULT SYSDATETIME()
);

-- Série LSN (@jules-gillet)
CREATE TABLE stg.lsn (
    ANMOIS          NVARCHAR(10),
    LSN_SEG         NVARCHAR(20),
    LSN_FSC         NVARCHAR(20),
    LSN_1           NVARCHAR(100),
    LSN_2           NVARCHAR(100),
    LSN_2_CONT      NVARCHAR(50),
    LSN_PEQ         NVARCHAR(20),
    LSN_PEQKT       NVARCHAR(30),
    LSN_PAX         NVARCHAR(20),
    LSN_PKT         NVARCHAR(30),
    LSN_FRP         NVARCHAR(20),
    LSN_TKT         NVARCHAR(30),
    LSN_DRT         NVARCHAR(20),
    fichier_source  NVARCHAR(260),
    date_chargement DATETIME2(0) DEFAULT SYSDATETIME()
);

-- Série CIE (@thibault-dlb)
CREATE TABLE stg.cie (
    ANMOIS          NVARCHAR(10),
    CIE             NVARCHAR(20),
    CIE_NOM         NVARCHAR(100),
    CIE_NAT         NVARCHAR(20),
    CIE_PAYS        NVARCHAR(100),
    CIE_PAX         NVARCHAR(20),
    CIE_FRP         NVARCHAR(20),
    CIE_PEQ         NVARCHAR(20),
    CIE_PKT         NVARCHAR(30),
    CIE_TKT         NVARCHAR(30),
    CIE_PEQKT       NVARCHAR(30),
    CIE_VOL         NVARCHAR(20),
    fichier_source  NVARCHAR(260),
    date_chargement DATETIME2(0) DEFAULT SYSDATETIME()
);

-- Tables de référence (data/ref)
CREATE TABLE stg.ref_aeroport (code_oaci NVARCHAR(10), region NVARCHAR(50), categorie NVARCHAR(30));     -- @DANUTSHELL
CREATE TABLE stg.ref_pays (pays NVARCHAR(100), continent NVARCHAR(50));                                   -- @jules-gillet
CREATE TABLE stg.ref_compagnie (code_cie NVARCHAR(20), groupe NVARCHAR(100), modele NVARCHAR(30));        -- @thibault-dlb
GO
