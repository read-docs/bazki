# Opis projektu

System obejmuje siec klubow sportowych dzialajacych w wielu lokalizacjach. Glowny cel to obsluga rezerwacji boisk z opcjonalnym trenerem i sprzetem.

## Jaki problem rozwiazuje baza danych
Baza rozwiazuje problem podwojnych rezerwacji i niespojnego zarzadzania zasobami (boiskami, trenerami i sprzetem) w wielu lokalizacjach. Bez centralnej logiki latwo o konflikty terminow, bledne przydzialy sprzetu oraz brak historii decyzji pracownikow.

## Dla kogo jest system
System jest przeznaczony dla dwoch grup uzytkownikow:
- klienci, ktorzy wyszukuja dostepnosc i skladaja rezerwacje,
- pracownicy klubow, ktorzy zatwierdzaja wybrane rezerwacje i kontroluja zasoby.

## Zakres
- lokalizacje klubow
- boiska przypisane do lokalizacji
- klienci, pracownicy i trenerzy
- sprzet sportowy przypisany do lokalizacji
- rezerwacje z kontrola kolizji czasowych
- historia zmian statusu rezerwacji

## Najwazniejsze reguly
- jedna rezerwacja dotyczy jednego boiska
- trener musi byc przypisany do lokalizacji boiska
- ten sam zasob nie moze byc zajety w tym samym czasie dwa razy
- statusy sa kontrolowane przez zbior dopuszczalnych wartosci
- zmiany statusu trafiaja do audytu

## Uzasadnienie poziomu rozszerzonego
Projekt wykracza poza podstawowy model, bo zawiera procedury, trigger audytowy, widok raportowy, transakcje i logike sprawdzania konfliktow dla kilku typow zasobow.
