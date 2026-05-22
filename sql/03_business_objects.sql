USE KlubSportowyDB;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Rezerwacja_Utworz
    @KlientId INT,
    @BoiskoId INT,
    @StartAt DATETIME2(0),
    @EndAt DATETIME2(0),
    @TrenerId INT = NULL,
    @CzyPilna BIT = 0,
    @Uwagi NVARCHAR(400) = NULL,
    @SprzetJson NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @LokalizacjaId INT;
    DECLARE @NowaRezerwacjaId INT;
    DECLARE @WymagaDecyzji BIT = 0;

    BEGIN TRY
        IF @EndAt <= @StartAt
            THROW 51000, N'Koniec rezerwacji musi byc pozniejszy niz poczatek.', 1;

        BEGIN TRANSACTION;

        SELECT @LokalizacjaId = b.LokalizacjaId
        FROM dbo.Boisko b
        WHERE b.BoiskoId = @BoiskoId;

        IF @LokalizacjaId IS NULL
            THROW 51000, N'Nie znaleziono boiska.', 1;

        IF NOT EXISTS (SELECT 1 FROM dbo.Klient k WHERE k.KlientId = @KlientId)
            THROW 51000, N'Nie znaleziono klienta.', 1;

        IF EXISTS (
            SELECT 1
            FROM dbo.Rezerwacja r WITH (UPDLOCK, HOLDLOCK)
            WHERE r.BoiskoId = @BoiskoId
              AND r.Status IN (N'oczekujaca', N'potwierdzona')
              AND @StartAt < r.EndAt
              AND @EndAt > r.StartAt
        )
            THROW 51000, N'Konflikt terminu boiska.', 1;

        IF @TrenerId IS NOT NULL
        BEGIN
            IF NOT EXISTS (
                SELECT 1
                FROM dbo.Trener_Lokalizacja tl
                WHERE tl.TrenerId = @TrenerId
                  AND tl.LokalizacjaId = @LokalizacjaId
            )
                THROW 51000, N'Trener nie jest przypisany do tej lokalizacji.', 1;

            IF EXISTS (
                SELECT 1
                FROM dbo.Rezerwacja r WITH (UPDLOCK, HOLDLOCK)
                WHERE r.TrenerId = @TrenerId
                  AND r.Status IN (N'oczekujaca', N'potwierdzona')
                  AND @StartAt < r.EndAt
                  AND @EndAt > r.StartAt
            )
                THROW 51000, N'Konflikt terminu trenera.', 1;
        END;

        IF @SprzetJson IS NOT NULL AND ISJSON(@SprzetJson) <> 1
            THROW 51000, N'Niepoprawny format JSON dla sprzetu.', 1;

        IF @SprzetJson IS NOT NULL
        BEGIN
            IF EXISTS (
                SELECT 1
                FROM OPENJSON(@SprzetJson)
                WITH (SprzetId INT '$.SprzetId') s
                WHERE s.SprzetId IS NULL OR s.SprzetId <= 0
            )
                THROW 51000, N'Niepoprawny format listy sprzetu.', 1;

            IF EXISTS (
                SELECT 1
                FROM OPENJSON(@SprzetJson)
                WITH (SprzetId INT '$.SprzetId') s
                LEFT JOIN dbo.Sprzet sp ON sp.SprzetId = s.SprzetId
                WHERE sp.SprzetId IS NULL
                   OR sp.LokalizacjaId <> @LokalizacjaId
                    OR EXISTS (
                        SELECT 1
                        FROM dbo.Rezerwacja_Sprzet rs
                        JOIN dbo.Rezerwacja r WITH (UPDLOCK, HOLDLOCK) ON r.RezerwacjaId = rs.RezerwacjaId
                        WHERE rs.SprzetId = s.SprzetId
                          AND r.Status IN (N'oczekujaca', N'potwierdzona')
                          AND @StartAt < r.EndAt
                          AND @EndAt > r.StartAt
                   )
            )
                THROW 51000, N'Konflikt terminu sprzetu.', 1;
        END;

        SET @WymagaDecyzji = CASE
            WHEN @CzyPilna = 1 THEN 1
            WHEN DATEDIFF(MINUTE, SYSDATETIME(), @StartAt) < 1440 THEN 1
            WHEN EXISTS (SELECT 1 FROM OPENJSON(COALESCE(@SprzetJson, N'[]'))) AND (SELECT COUNT(1) FROM OPENJSON(@SprzetJson)) >= 3 THEN 1
            WHEN @TrenerId IS NOT NULL AND (CAST(@StartAt AS time) < '08:00:00' OR CAST(@EndAt AS time) > '20:00:00') THEN 1
            ELSE 0
        END;

        INSERT INTO dbo.Rezerwacja (KlientId, BoiskoId, TrenerId, StartAt, EndAt, Status, CzyPilna, Uwagi)
        VALUES (@KlientId, @BoiskoId, @TrenerId, @StartAt, @EndAt, CASE WHEN @WymagaDecyzji = 1 THEN N'oczekujaca' ELSE N'potwierdzona' END, @CzyPilna, @Uwagi);

        SET @NowaRezerwacjaId = SCOPE_IDENTITY();

        IF @SprzetJson IS NOT NULL
        BEGIN
            INSERT INTO dbo.Rezerwacja_Sprzet (RezerwacjaId, SprzetId)
            SELECT DISTINCT @NowaRezerwacjaId, s.SprzetId
            FROM OPENJSON(@SprzetJson)
            WITH (SprzetId INT '$.SprzetId') s;
        END;

        COMMIT TRANSACTION;

        SELECT @NowaRezerwacjaId AS RezerwacjaId, CASE WHEN @WymagaDecyzji = 1 THEN N'oczekujaca' ELSE N'potwierdzona' END AS Status;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;
        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Wolne_Boiska_Pobierz
    @LokalizacjaId INT = NULL,
    @StartAt DATETIME2(0) = NULL,
    @EndAt DATETIME2(0) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        l.LokalizacjaId,
        l.Nazwa AS Lokalizacja,
        b.BoiskoId,
        b.Nazwa AS Boisko,
        b.Typ,
        b.CenaZaGodzine
    FROM dbo.Boisko b
    JOIN dbo.Lokalizacja l ON l.LokalizacjaId = b.LokalizacjaId
    WHERE (@LokalizacjaId IS NULL OR l.LokalizacjaId = @LokalizacjaId)
      AND (
            @StartAt IS NULL OR @EndAt IS NULL
            OR NOT EXISTS (
                SELECT 1
                FROM dbo.Rezerwacja r
                WHERE r.BoiskoId = b.BoiskoId
                  AND r.Status IN (N'oczekujaca', N'potwierdzona')
                  AND @StartAt < r.EndAt
                  AND @EndAt > r.StartAt
            )
      );
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Rezerwacja_Decyzja
    @RezerwacjaId INT,
    @PracownikId INT,
    @NowyStatus NVARCHAR(20),
    @Powod NVARCHAR(300) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    BEGIN TRY
        IF @NowyStatus NOT IN (N'potwierdzona', N'odrzucona', N'anulowana')
            THROW 51000, N'Niepoprawny status decyzji.', 1;

        EXEC sys.sp_set_session_context
            @key = N'rezerwacja_powod',
            @value = COALESCE(@Powod, N'Decyzja pracownika');

        EXEC sys.sp_set_session_context
            @key = N'rezerwacja_pracownik',
            @value = @PracownikId;

        BEGIN TRANSACTION;

        IF NOT EXISTS (SELECT 1 FROM dbo.Pracownik p WHERE p.PracownikId = @PracownikId)
            THROW 51000, N'Nie znaleziono pracownika.', 1;

        UPDATE r
        SET r.Status = @NowyStatus,
            r.PracownikDecyzjaId = @PracownikId,
            r.DataDecyzji = SYSDATETIME()
        FROM dbo.Rezerwacja r
        JOIN dbo.Boisko b ON b.BoiskoId = r.BoiskoId
        JOIN dbo.Pracownik p ON p.PracownikId = @PracownikId
        WHERE r.RezerwacjaId = @RezerwacjaId
          AND r.Status = N'oczekujaca'
          AND p.Aktywny = 1
          AND p.LokalizacjaId = b.LokalizacjaId;

        IF @@ROWCOUNT = 0
            THROW 51000, N'Nie znaleziono rezerwacji.', 1;

        COMMIT TRANSACTION;

        EXEC sys.sp_set_session_context @key = N'rezerwacja_powod', @value = NULL;
        EXEC sys.sp_set_session_context @key = N'rezerwacja_pracownik', @value = NULL;
    END TRY
    BEGIN CATCH
        IF XACT_STATE() <> 0
            ROLLBACK TRANSACTION;

        EXEC sys.sp_set_session_context @key = N'rezerwacja_powod', @value = NULL;
        EXEC sys.sp_set_session_context @key = N'rezerwacja_pracownik', @value = NULL;

        THROW;
    END CATCH;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_Rezerwacja_Status_Historia
ON dbo.Rezerwacja
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO dbo.Historia_Statusu_Rezerwacji (RezerwacjaId, PoprzedniStatus, NowyStatus, ZmienionoAt, ZmienionePrzez, Powod)
    SELECT
        i.RezerwacjaId,
        d.Status,
        i.Status,
        SYSDATETIME(),
        COALESCE(i.PracownikDecyzjaId, TRY_CAST(SESSION_CONTEXT(N'rezerwacja_pracownik') AS INT)),
        COALESCE(CONVERT(NVARCHAR(300), SESSION_CONTEXT(N'rezerwacja_powod')), N'Zmiana statusu rezerwacji')
    FROM inserted i
    JOIN deleted d ON d.RezerwacjaId = i.RezerwacjaId
    WHERE ISNULL(i.Status, N'') <> ISNULL(d.Status, N'');
END;
GO

CREATE OR ALTER VIEW dbo.vw_Rezerwacje_Aktywne_WgLokalizacji
AS
SELECT
    l.LokalizacjaId,
    l.Nazwa AS Lokalizacja,
    b.BoiskoId,
    b.Nazwa AS Boisko,
    r.RezerwacjaId,
    k.Imie + N' ' + k.Nazwisko AS Klient,
    r.StartAt,
    r.EndAt,
    r.Status,
    t.Imie + N' ' + t.Nazwisko AS Trener
FROM dbo.Rezerwacja r
JOIN dbo.Boisko b ON b.BoiskoId = r.BoiskoId
JOIN dbo.Lokalizacja l ON l.LokalizacjaId = b.LokalizacjaId
JOIN dbo.Klient k ON k.KlientId = r.KlientId
LEFT JOIN dbo.Trener t ON t.TrenerId = r.TrenerId
WHERE r.Status IN (N'oczekujaca', N'potwierdzona');
GO

CREATE OR ALTER VIEW dbo.vw_Wolne_Boiska
AS
SELECT
    l.LokalizacjaId,
    l.Nazwa AS Lokalizacja,
    b.BoiskoId,
    b.Nazwa AS Boisko,
    b.Typ,
    b.CenaZaGodzine
FROM dbo.Boisko b
JOIN dbo.Lokalizacja l ON l.LokalizacjaId = b.LokalizacjaId
WHERE NOT EXISTS (
    SELECT 1
    FROM dbo.Rezerwacja r
    WHERE r.BoiskoId = b.BoiskoId
      AND r.Status IN (N'oczekujaca', N'potwierdzona')
);
GO
