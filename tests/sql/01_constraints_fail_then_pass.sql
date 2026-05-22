USE KlubSportowyDB;
GO

IF (SELECT COUNT(*) FROM dbo.Lokalizacja) < 5 THROW 51000, N'Lokalizacja < 5', 1;
IF (SELECT COUNT(*) FROM dbo.Klient) < 5 THROW 51000, N'Klient < 5', 1;
IF (SELECT COUNT(*) FROM dbo.Pracownik) < 5 THROW 51000, N'Pracownik < 5', 1;
IF (SELECT COUNT(*) FROM dbo.Trener) < 5 THROW 51000, N'Trener < 5', 1;
IF (SELECT COUNT(*) FROM dbo.Boisko) < 5 THROW 51000, N'Boisko < 5', 1;
IF (SELECT COUNT(*) FROM dbo.Sprzet) < 5 THROW 51000, N'Sprzet < 5', 1;
IF (SELECT COUNT(*) FROM dbo.Rezerwacja) < 5 THROW 51000, N'Rezerwacja < 5', 1;
GO

BEGIN TRY
    INSERT INTO dbo.Boisko (LokalizacjaId, Nazwa, Typ, CzyZadaszone, CenaZaGodzine)
    VALUES (1, N'Boisko Centralne', N'pilka nozna', 1, -1);
    THROW 51000, N'CHECK dla ceny boiska nie zablokowal bledu.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 51000 AND ERROR_MESSAGE() = N'CHECK dla ceny boiska nie zablokowal bledu.' THROW;
    IF ERROR_NUMBER() NOT IN (547, 2627, 2601) THROW;
END CATCH;
GO

BEGIN TRY
    INSERT INTO dbo.Rezerwacja (KlientId, BoiskoId, TrenerId, StartAt, EndAt, Status)
    VALUES (1, 1, NULL, '2026-05-21T09:15:00', '2026-05-21T09:45:00', N'niepoprawny');
    THROW 51000, N'CHECK dla statusu rezerwacji nie zablokowal bledu.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 51000 AND ERROR_MESSAGE() = N'CHECK dla statusu rezerwacji nie zablokowal bledu.' THROW;
    IF ERROR_NUMBER() NOT IN (547, 2627, 2601) THROW;
END CATCH;
GO

PRINT N'Constraints and seed data look OK.';
GO
