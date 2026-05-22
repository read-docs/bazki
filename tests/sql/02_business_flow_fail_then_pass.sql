USE KlubSportowyDB;
GO

DECLARE @PierwszaRezerwacjaId INT;

DECLARE @Nowa TABLE (RezerwacjaId INT, Status NVARCHAR(20));

INSERT INTO @Nowa
EXEC dbo.usp_Rezerwacja_Utworz
    @KlientId = 1,
    @BoiskoId = 1,
    @StartAt = '2026-05-25T10:00:00',
    @EndAt = '2026-05-25T11:00:00',
    @TrenerId = 1,
    @CzyPilna = 1,
    @Uwagi = N'Demo booking',
    @SprzetJson = N'[{"SprzetId":1}]';

SELECT TOP 1 @PierwszaRezerwacjaId = RezerwacjaId FROM @Nowa;

IF NOT EXISTS (SELECT 1 FROM dbo.Rezerwacja WHERE RezerwacjaId = @PierwszaRezerwacjaId AND Status = N'oczekujaca')
    THROW 51000, N'Pierwsza rezerwacja nie powstala.', 1;

BEGIN TRY
    EXEC dbo.usp_Rezerwacja_Utworz
        @KlientId = 2,
        @BoiskoId = 1,
        @StartAt = '2026-05-25T10:30:00',
        @EndAt = '2026-05-25T11:30:00',
        @TrenerId = 1,
        @CzyPilna = 0,
        @Uwagi = N'Powinna wywolac konflikt',
        @SprzetJson = N'[{"SprzetId":1}]';
    THROW 51000, N'Kolizja nie zostala wykryta.', 1;
END TRY
BEGIN CATCH
    IF ERROR_NUMBER() = 51000 AND ERROR_MESSAGE() = N'Kolizja nie zostala wykryta.' THROW;
    IF ERROR_NUMBER() <> 51000 THROW;
END CATCH;

EXEC dbo.usp_Rezerwacja_Decyzja
    @RezerwacjaId = @PierwszaRezerwacjaId,
    @PracownikId = 1,
    @NowyStatus = N'potwierdzona',
    @Powod = N'Akceptacja po sprawdzeniu grafiku';

IF (
    SELECT COUNT(*)
    FROM dbo.Historia_Statusu_Rezerwacji
    WHERE RezerwacjaId = @PierwszaRezerwacjaId
      AND NowyStatus = N'potwierdzona'
) <> 1
    THROW 51000, N'Niepoprawna liczba wpisow historii statusu.', 1;
GO

SELECT TOP (10) * FROM dbo.vw_Rezerwacje_Aktywne_WgLokalizacji ORDER BY StartAt;
GO
