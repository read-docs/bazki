# Specyfikacja projektu: siec klubow sportowych

**Temat projektu:** System rezerwacji boisk, trenerow i sprzetu w sieci klubow sportowych

**Silnik bazy danych:** MSSQL

**Cel projektu:** Zaprojektowac i zaimplementowac baze danych dla sieci obiektow sportowych dzialajacej w wielu lokalizacjach, tak aby spelniala wymagania z `projekt.pdf` i miala wystarczajacy zakres do oceny `6`.

## 1. Opis systemu

System rozwiazuje problem zarzadzania rezerwacjami w sieci klubow sportowych posiadajacej wiele lokalizacji. W praktyce jedna organizacja zarzadza kilkoma obiektami, a kazdy z nich ma wlasne boiska, dostepny sprzet oraz pracownikow obslugi. Klienci chca rezerwowac terminy szybko i bez konfliktow, a pracownicy musza miec kontrole nad przypadkami niestandardowymi.

System jest przeznaczony dla dwoch glownych grup uzytkownikow:
- klientow, ktorzy przegladaja dostepnosc i skladaja rezerwacje,
- pracownikow, ktorzy zarzadzaja zasobami oraz zatwierdzaja wybrane rezerwacje.

Rdzeniem systemu sa rezerwacje boisk. Do rezerwacji mozna opcjonalnie przypisac trenera i sprzet. System sprawdza dostepnosc kazdego zasobu osobno. Standardowe przypadki moga byc potwierdzane automatycznie, a sytuacje specjalne trafiaja do obslugi pracownika.

## 2. Zakres funkcjonalny

Projekt obejmuje:
- obsluge wielu lokalizacji w ramach jednej sieci klubow,
- ewidencje boisk przypisanych do lokalizacji,
- ewidencje sprzetu przypisanego do lokalizacji,
- ewidencje trenerow mogacych pracowac w jednej lub wielu lokalizacjach,
- obsluge klientow i pracownikow,
- tworzenie, przegladanie i aktualizowanie rezerwacji,
- kontrolowanie dostepnosci zasobow,
- automatyczne potwierdzenie lub skierowanie rezerwacji do akceptacji.

Poza zakresem projektu pozostaja platnosci online, fakturowanie, integracje z zewnetrznymi systemami oraz aplikacja webowa. Projekt koncentruje sie na modelu danych i logice SQL.

## 3. Model domenowy

Planowane glowne encje:
- `Lokalizacja` - oddzial lub obiekt nalezacy do sieci,
- `Boisko` - zasob podstawowy rezerwowany przez klienta,
- `Klient` - osoba skladajaca rezerwacje,
- `Pracownik` - osoba obslugujaca rezerwacje i zasoby,
- `Trener` - trener dostepny do przypisania do rezerwacji,
- `Trener_Lokalizacja` - tabela laczaca trenerow z lokalizacjami,
- `Sprzet` - sprzet sportowy dostepny w konkretnej lokalizacji,
- `Rezerwacja` - glowny rekord biznesowy opisujacy termin i status rezerwacji,
- `Rezerwacja_Sprzet` - tabela laczaca rezerwacje ze sprzetem,
- `Historia_Statusu_Rezerwacji` - log zmian statusow rezerwacji.

Przewidywane relacje:
- jedna lokalizacja ma wiele boisk,
- jedna lokalizacja ma wiele egzemplarzy sprzetu,
- jeden klient moze miec wiele rezerwacji,
- jeden pracownik moze obslugiwac wiele rezerwacji,
- jeden trener moze byc przypisany do wielu lokalizacji,
- jedna rezerwacja dotyczy dokladnie jednego boiska,
- jedna rezerwacja moze opcjonalnie miec jednego trenera,
- jedna rezerwacja moze byc polaczona z wieloma elementami sprzetu,
- jedna rezerwacja moze miec wiele wpisow w historii statusow.

## 4. Glownie reguly biznesowe

- boisko nalezy do jednej lokalizacji,
- sprzet jest przypisany do jednej lokalizacji,
- trener moze pracowac w wielu lokalizacjach, ale musi byc przypisany do lokalizacji, w ktorej odbywa sie rezerwacja,
- klient nie moze zarezerwowac boiska na termin kolidujacy z inna aktywna rezerwacja tego samego boiska,
- trener nie moze byc przypisany do dwoch rezerwacji nakladajacych sie czasowo,
- ten sam egzemplarz sprzetu nie moze byc przypisany do dwoch rezerwacji nakladajacych sie czasowo,
- status rezerwacji musi nalezec do kontrolowanego zbioru, np. `oczekujaca`, `potwierdzona`, `odrzucona`, `anulowana`,
- rezerwacja standardowa moze zostac potwierdzona automatycznie, ale rezerwacja spelniajaca warunki specjalne moze wymagac akceptacji pracownika,
- zmiana statusu rezerwacji powinna byc zapisana w historii.

Przyklady przypadkow wymagajacych akceptacji pracownika:
- rezerwacja z trenerem poza standardowymi godzinami,
- rezerwacja duzej liczby elementow sprzetu,
- rezerwacja tworzona z krotkim wyprzedzeniem,
- rezerwacja oznaczona jako niestandardowa przez procedure biznesowa.

## 5. Przypadki uzycia

### PU1. Wyszukanie wolnych boisk
- **Aktor:** Klient
- **Opis:** Klient wybiera lokalizacje oraz przedzial czasu i chce sprawdzic, ktore boiska sa dostepne.
- **Co sie dzieje:** System analizuje boiska w danej lokalizacji i odrzuca te, ktore maja kolidujace aktywne rezerwacje.
- **Wykorzystane tabele/kolumny:** `Lokalizacja`, `Boisko`, `Rezerwacja`, daty rozpoczecia i zakonczenia, status rezerwacji.
- **Sposob implementacji:** widok lub CTE raportujacy dostepnosc.

### PU2. Utworzenie rezerwacji przez klienta
- **Aktor:** Klient
- **Opis:** Klient tworzy rezerwacje boiska, opcjonalnie dodaje trenera i sprzet.
- **Co sie dzieje:** System w jednej operacji sprawdza dostepnosc boiska, trenera i sprzetu, a nastepnie tworzy rezerwacje.
- **Wykorzystane tabele/kolumny:** `Klient`, `Boisko`, `Trener`, `Sprzet`, `Rezerwacja`, `Rezerwacja_Sprzet`, identyfikatory zasobow, terminy, status.
- **Sposob implementacji:** procedura skladowana z transakcja.

### PU3. Automatyczne potwierdzenie lub skierowanie do akceptacji
- **Aktor:** System / Pracownik
- **Opis:** Po utworzeniu rezerwacji system nadaje jej odpowiedni status.
- **Co sie dzieje:** Jezeli warunki standardowe sa spelnione, rezerwacja otrzymuje status `potwierdzona`; w przeciwnym razie trafia do statusu `oczekujaca` i wymaga decyzji pracownika.
- **Wykorzystane tabele/kolumny:** `Rezerwacja`, `Pracownik`, status, typ rezerwacji, termin.
- **Sposob implementacji:** logika w procedurze skladowanej oraz trigger zapisujacy historie zmian statusow.

### PU4. Zatwierdzenie lub odrzucenie rezerwacji przez pracownika
- **Aktor:** Pracownik
- **Opis:** Pracownik przeglada oczekujace rezerwacje i zmienia ich status.
- **Co sie dzieje:** System aktualizuje status, zapisuje kto podjal decyzje i kiedy zostala ona wykonana.
- **Wykorzystane tabele/kolumny:** `Rezerwacja`, `Pracownik`, `Historia_Statusu_Rezerwacji`, status, data decyzji.
- **Sposob implementacji:** procedura skladowana i trigger logujacy zmiane.

### PU5. Przeglad historii i aktywnych rezerwacji w lokalizacji
- **Aktor:** Pracownik
- **Opis:** Pracownik chce zobaczyc zestawienie aktywnych lub ostatnio obsluzonych rezerwacji w danej lokalizacji.
- **Co sie dzieje:** System zwraca raport laczacy dane klienta, boiska, lokalizacji i statusu rezerwacji.
- **Wykorzystane tabele/kolumny:** `Lokalizacja`, `Boisko`, `Klient`, `Rezerwacja`, `Historia_Statusu_Rezerwacji`.
- **Sposob implementacji:** widok raportowy.

## 6. Obiekty SQL wymagane w projekcie

Planowany zestaw obiektow spelniajacy wymagania z `projekt.pdf`:
- `2 procedury skladowane`
  - procedura tworzenia rezerwacji z kontrola dostepnosci,
  - procedura zatwierdzania lub odrzucania rezerwacji przez pracownika,
- `1 trigger`
  - trigger zapisujacy zmiany statusow rezerwacji do tabeli historii,
- `1 transakcja`
  - transakcja zawarta w procedurze tworzenia rezerwacji, obejmujaca cala operacje dodania rezerwacji i powiazan,
- `1 widok lub CTE`
  - widok raportowy prezentujacy aktywne rezerwacje wedlug lokalizacji i terminow,
- `1 element dodatkowy na 6`
  - audyt historii zmian statusow jako rozszerzenie ponad proste minimum projektu.

Mozliwe dodatkowe elementy rezerwowe, gdyby trzeba bylo wzmocnic zakres:
- tabela tymczasowa w raporcie dziennym,
- CTE do wyszukiwania wolnych zasobow,
- uprawnienia dla roli pracownika i klienta.

## 7. Ograniczenia i walidacja danych

W projekcie powinny pojawic sie miedzy innymi:
- `PRIMARY KEY` dla kazdej tabeli,
- `FOREIGN KEY` wymuszajace spojne relacje,
- `CHECK` dla statusow, godzin, ilosci i dodatnich wartosci liczbowych,
- `UNIQUE` dla wybranych pol, np. adres e-mail klienta lub numeru telefonu,
- `NOT NULL` dla pol wymaganych biznesowo,
- walidacja przedzialow czasowych, np. koniec rezerwacji musi byc pozniejszy niz poczatek.

Ze wzgledu na to, ze konflikt terminow nie da sie w pelni zabezpieczyc samym prostym constraintem, kontrola kolizji zostanie umieszczona w procedurach biznesowych.

## 8. Dane testowe

Skrypt SQL ma byc reuzywalny i zawierac realistyczne dane testowe. Docelowo kazda tabela ma miec co najmniej 5 rekordow, przy czym dla tabel laczacych liczba rekordow moze byc wieksza, aby pokazac rozne scenariusze.

Przykladowy rozklad danych:
- co najmniej 5 lokalizacji,
- co najmniej 5 klientow,
- co najmniej 5 pracownikow,
- co najmniej 5 trenerow,
- co najmniej 5 boisk,
- co najmniej 5 elementow sprzetu,
- co najmniej 5 rezerwacji,
- historia statusow dla wielu rezerwacji.

## 9. Artefakty do oddania

Projekt powinien finalnie zawierac:
- `projekt.pdf` z wytycznymi,
- odrebnie przygotowany opis systemu,
- minimum 4 przypadki uzycia,
- odreczny diagram ERD oraz jego skan lub zdjecie,
- reuzywalny plik `.sql` tworzacy baze, tabele i dane testowe,
- plik tekstowy z uzasadnieniem relacji i ograniczen,
- osobny plik z kodem i opisem wykorzystanych obiektow SQL,
- material do prezentacji i przygotowanie do pytan kontrolnych.

## 10. Architektura rozwiazania

Projekt zostanie przygotowany jako zestaw plikow tekstowych i SQL bez warstwy aplikacyjnej. Glowny nacisk bedzie polozony na poprawny model relacyjny, logiczne uzasadnienie relacji oraz na implementacje logiki biznesowej po stronie bazy danych.

Najwazniejszym celem projektowym jest zachowanie spojnosci pomiedzy:
- opisem systemu,
- przypadkami uzycia,
- modelem ERD,
- implementacja SQL,
- zestawem obiektow prezentowanych podczas obrony.

## 11. Kryterium sukcesu

Projekt bedzie uznany za gotowy, jezeli:
- spelnia wszystkie wymagania formalne z `projekt.pdf`,
- zawiera co najmniej 5 roznych elementow SQL poznanych na zajeciach,
- posiada zakres rozszerzony uzasadniajacy ocene `6`,
- da sie uruchomic wielokrotnie bez bledow,
- jest logicznie spojny i latwy do obrony na prezentacji.
