# ERD reference

Diagram ERD nalezy dolaczyc jako skan lub zdjecie wykonane recznie.
Jesli pliku nie da sie wygenerowac programowo, obecny placeholder ma zostac zastapiony manualnie przed oddaniem.

## Plik do dolaczenia
- `docs/erd-scan.jpg` lub `docs/erd-scan.png` (w repo dodano placeholder `docs/erd-scan.png`)

## Glowny przeplyw relacji
- Lokalizacja 1..N Boisko
- Lokalizacja 1..N Sprzet
- Lokalizacja 1..N Pracownik
- Klient 1..N Rezerwacja
- Boisko 1..N Rezerwacja
- Trener 1..N Rezerwacja
- Trener N..N Lokalizacja przez Trener_Lokalizacja
- Rezerwacja N..N Sprzet przez Rezerwacja_Sprzet
- Rezerwacja 1..N Historia_Statusu_Rezerwacji

## Uwagi
Model ERD pokazuje oddzielenie danych referencyjnych od danych biznesowych, aby latwo rozbudowac system o kolejne lokalizacje i zasoby.
