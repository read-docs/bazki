USE KlubSportowyDB;
GO

SELECT * FROM dbo.vw_Rezerwacje_Aktywne_WgLokalizacji ORDER BY Lokalizacja, StartAt;

SELECT * FROM dbo.vw_Wolne_Boiska ORDER BY Lokalizacja, Boisko;

DECLARE @LokalizacjaId INT = 1;
DECLARE @StartAt DATETIME2(0) = '2026-05-25T10:00:00';
DECLARE @EndAt DATETIME2(0) = '2026-05-25T11:00:00';

;WITH PU1_WolneBoiska AS (
    SELECT
        l.LokalizacjaId,
        l.Nazwa AS Lokalizacja,
        b.BoiskoId,
        b.Nazwa AS Boisko,
        b.Typ,
        b.CenaZaGodzine
    FROM dbo.Boisko b
    JOIN dbo.Lokalizacja l ON l.LokalizacjaId = b.LokalizacjaId
    WHERE l.LokalizacjaId = @LokalizacjaId
      AND NOT EXISTS (
          SELECT 1
          FROM dbo.Rezerwacja r
          WHERE r.BoiskoId = b.BoiskoId
            AND r.Status IN (N'oczekujaca', N'potwierdzona')
            AND @StartAt < r.EndAt
            AND @EndAt > r.StartAt
      )
)
SELECT *
FROM PU1_WolneBoiska
ORDER BY Lokalizacja, Boisko;

;WITH LicznikStatusow AS (
    SELECT Status, COUNT(*) AS Liczba
    FROM dbo.Rezerwacja
    GROUP BY Status
)
SELECT Status, Liczba
FROM LicznikStatusow
ORDER BY Liczba DESC, Status;

SELECT
    l.Nazwa AS Lokalizacja,
    COUNT(DISTINCT b.BoiskoId) AS Boiska,
    COUNT(DISTINCT s.SprzetId) AS Sprzet,
    COUNT(DISTINCT t.TrenerId) AS Trenerzy,
    COUNT(DISTINCT r.RezerwacjaId) AS Rezerwacje
FROM dbo.Lokalizacja l
LEFT JOIN dbo.Boisko b ON b.LokalizacjaId = l.LokalizacjaId
LEFT JOIN dbo.Sprzet s ON s.LokalizacjaId = l.LokalizacjaId
LEFT JOIN dbo.Trener_Lokalizacja tl ON tl.LokalizacjaId = l.LokalizacjaId
LEFT JOIN dbo.Trener t ON t.TrenerId = tl.TrenerId
LEFT JOIN dbo.Rezerwacja r ON r.BoiskoId = b.BoiskoId
GROUP BY l.Nazwa
ORDER BY l.Nazwa;
