# Obiekty SQL

## Procedura `dbo.usp_Rezerwacja_Utworz`
```sql
EXEC dbo.usp_Rezerwacja_Utworz
    @KlientId = 1,
    @BoiskoId = 1,
    @StartAt = '2026-05-25T10:00:00',
    @EndAt = '2026-05-25T11:00:00',
    @SprzetJson = N'[{"SprzetId":1}]';
```
Tworzy rezerwacje w transakcji, sprawdza kolizje boiska, trenera i sprzetu oraz kieruje sprawy pilne/niestandardowe do statusu `oczekujaca`.

## Procedura `dbo.usp_Rezerwacja_Decyzja`
```sql
EXEC dbo.usp_Rezerwacja_Decyzja
    @RezerwacjaId = 1,
    @PracownikId = 1,
    @NowyStatus = N'potwierdzona';
```
Pozwala pracownikowi zmienic status tylko rezerwacji `oczekujaca` i zapisuje decyzje administracyjna.

## PU1 jako CTE w `sql/04_demo_queries.sql`
```sql
;WITH PU1_WolneBoiska AS (
    -- filtr lokalizacji + zakres czasu
)
SELECT * FROM PU1_WolneBoiska;
```
To jest referencyjna implementacja PU1 dla konkretnej lokalizacji i przedzialu czasu, bo widok SQL nie przyjmuje parametrów.

## Procedura `dbo.usp_Wolne_Boiska_Pobierz`
```sql
EXEC dbo.usp_Wolne_Boiska_Pobierz
    @LokalizacjaId = 1,
    @StartAt = '2026-05-25T10:00:00',
    @EndAt = '2026-05-25T11:00:00';
```
Wyszukuje wolne boiska z filtrem lokalizacji i przedzialu czasu.

## Trigger `dbo.trg_Rezerwacja_Status_Historia`
```sql
UPDATE dbo.Rezerwacja SET Status = N'potwierdzona' WHERE RezerwacjaId = 1;
```
Automatycznie dopisuje wpis do historii po zmianie statusu rezerwacji.

## Widok `dbo.vw_Rezerwacje_Aktywne_WgLokalizacji`
```sql
SELECT * FROM dbo.vw_Rezerwacje_Aktywne_WgLokalizacji;
```
Pokazuje aktywne rezerwacje z podzialem na lokalizacje i boiska.

## Widok `dbo.vw_Wolne_Boiska`
```sql
SELECT * FROM dbo.vw_Wolne_Boiska;
```
Upraszcza wyszukiwanie dostepnych boisk bez aktywnych rezerwacji.

## Transakcja
```sql
BEGIN TRANSACTION;
-- rezerwacja + sprzet
COMMIT TRANSACTION;
```
Najwazniejsza transakcja jest wewnatrz procedury tworzenia rezerwacji i obejmuje dodanie rezerwacji oraz powiazanych rekordow sprzetu.
