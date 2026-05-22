USE master;
GO

IF DB_ID(N'KlubSportowyDB') IS NOT NULL
BEGIN
    ALTER DATABASE KlubSportowyDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE KlubSportowyDB;
END
GO

CREATE DATABASE KlubSportowyDB;
GO

ALTER DATABASE KlubSportowyDB SET RECOVERY SIMPLE;
GO

USE KlubSportowyDB;
GO

:r sql/01_schema.sql
:r sql/02_seed_data.sql
:r sql/03_business_objects.sql
