-- 04 : tables de faits (schéma dw), une par processus de la matrice de bus, au grain mensuel.
-- Mesures additives uniquement ; les ratios se calculent dans le cube ou Power BI.
-- Relançable sans erreur. À exécuter après 03_dimensions.sql.

USE TraficAerien;
GO

DROP TABLE IF EXISTS dw.f_trafic_aeroport, dw.f_trafic_liaison, dw.f_trafic_compagnie;
GO

-- Étoile APT : un aéroport, un mois (@DANUTSHELL)
CREATE TABLE dw.f_trafic_aeroport (
    id_temps       INT           NOT NULL CONSTRAINT fk_fta_temps    REFERENCES dw.d_temps (id_temps),
    id_aeroport    INT           NOT NULL CONSTRAINT fk_fta_aeroport REFERENCES dw.d_aeroport (id_aeroport),
    pax_depart     INT           NOT NULL,
    pax_arrivee    INT           NOT NULL,
    pax_transit    INT           NOT NULL,
    fret_depart_t  DECIMAL(12,1) NOT NULL,
    fret_arrivee_t DECIMAL(12,1) NOT NULL,
    mvt_mixtes     INT           NOT NULL,
    mvt_cargo      INT           NOT NULL,
    CONSTRAINT pk_f_trafic_aeroport PRIMARY KEY (id_temps, id_aeroport)
);

-- Étoile LSN : un faisceau et un pays de destination, un mois (@jules-gillet)
CREATE TABLE dw.f_trafic_liaison (
    id_temps            INT           NOT NULL CONSTRAINT fk_ftl_temps    REFERENCES dw.d_temps (id_temps),
    id_faisceau         INT           NOT NULL CONSTRAINT fk_ftl_faisceau REFERENCES dw.d_faisceau (id_faisceau),
    id_pays_destination INT           NOT NULL CONSTRAINT fk_ftl_pays     REFERENCES dw.d_pays (id_pays),
    pax                 INT           NOT NULL,
    fret_t              DECIMAL(12,1) NOT NULL,
    pax_km              BIGINT        NOT NULL,
    tonnes_km           DECIMAL(18,1) NOT NULL,
    CONSTRAINT pk_f_trafic_liaison PRIMARY KEY (id_temps, id_faisceau, id_pays_destination)
);

-- Étoile CIE : une compagnie, un mois (@thibault-dlb)
CREATE TABLE dw.f_trafic_compagnie (
    id_temps             INT           NOT NULL CONSTRAINT fk_ftc_temps     REFERENCES dw.d_temps (id_temps),
    id_compagnie         INT           NOT NULL CONSTRAINT fk_ftc_compagnie REFERENCES dw.d_compagnie (id_compagnie),
    id_pays_rattachement INT           NOT NULL CONSTRAINT fk_ftc_pays      REFERENCES dw.d_pays (id_pays),
    pax                  INT           NOT NULL,
    fret_t               DECIMAL(12,1) NOT NULL,
    vols                 INT           NOT NULL,
    pax_km               DECIMAL(18,3) NOT NULL,  -- unité de CIE_PKT à confirmer (milliards ?)
    CONSTRAINT pk_f_trafic_compagnie PRIMARY KEY (id_temps, id_compagnie)
);
GO
