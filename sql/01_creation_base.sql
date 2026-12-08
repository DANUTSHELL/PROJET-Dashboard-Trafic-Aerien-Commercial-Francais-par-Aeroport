-- 01 : base TraficAerien et ses deux schémas.
-- stg : tables brutes, copie des CSV en texte. dw : entrepôt en étoile.
-- Relançable sans erreur. À exécuter sur l'instance localhost.

IF DB_ID(N'TraficAerien') IS NULL
    CREATE DATABASE TraficAerien COLLATE French_CI_AS;
GO

USE TraficAerien;
GO

IF SCHEMA_ID(N'stg') IS NULL EXEC (N'CREATE SCHEMA stg');
IF SCHEMA_ID(N'dw') IS NULL EXEC (N'CREATE SCHEMA dw');
GO
