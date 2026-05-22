# Przypadki uzycia

## PU1. Wyszukanie wolnych boisk
- Nazwa: Wyszukanie wolnych boisk
- Opis: Klient chce zobaczyc wolne boiska w konkretnej lokalizacji i przedziale czasu.
- Aktor: Klient
- Co sie dzieje: System filtruje boiska po lokalizacji i odrzuca te, ktore maja rezerwacje kolidujace czasowo ze wskazanym przedzialem.
- Wykorzystane tabele/kolumny: `Lokalizacja(LokalizacjaId, Nazwa)`, `Boisko(BoiskoId, LokalizacjaId, Nazwa, Typ, CenaZaGodzine)`, `Rezerwacja(BoiskoId, StartAt, EndAt, Status)`.
- Sposob implementacji: CTE w `sql/04_demo_queries.sql` (wariant lokalizacja + przedzial czasu) oraz pomocniczo procedura `dbo.usp_Wolne_Boiska_Pobierz`.

## PU2. Utworzenie rezerwacji boiska (opcjonalnie z trenerem i sprzetem)
- Nazwa: Utworzenie rezerwacji
- Opis: Klient rezerwuje boisko i opcjonalnie dodaje trenera oraz liste egzemplarzy sprzetu.
- Aktor: Klient
- Co sie dzieje: System uruchamia transakcje, sprawdza kolizje czasowe dla boiska, trenera i sprzetu, a nastepnie zapisuje rezerwacje i powiazania sprzetowe.
- Wykorzystane tabele/kolumny: `Klient(KlientId)`, `Boisko(BoiskoId, LokalizacjaId)`, `Trener(TrenerId)`, `Trener_Lokalizacja(TrenerId, LokalizacjaId)`, `Sprzet(SprzetId, LokalizacjaId)`, `Rezerwacja(RezerwacjaId, KlientId, BoiskoId, TrenerId, StartAt, EndAt, Status, CzyPilna)`, `Rezerwacja_Sprzet(RezerwacjaId, SprzetId)`.
- Sposob implementacji: Procedura `dbo.usp_Rezerwacja_Utworz` z transakcja i walidacjami.

## PU3. Automatyczne potwierdzenie lub skierowanie do decyzji pracownika
- Nazwa: Automatyczna decyzja statusu
- Opis: Po utworzeniu rezerwacji system decyduje, czy moze byc od razu potwierdzona, czy wymaga akceptacji pracownika.
- Aktor: System
- Co sie dzieje: Procedura nadaje status `potwierdzona` albo `oczekujaca` na podstawie reguly pilnosci, krotkiego wyprzedzenia, liczby elementow sprzetu i godzin niestandardowych przy trenerze.
- Wykorzystane tabele/kolumny: `Rezerwacja(Status, CzyPilna, StartAt, EndAt, TrenerId)`, dane wejsciowe JSON sprzetu (`SprzetId`).
- Sposob implementacji: Logika biznesowa w `dbo.usp_Rezerwacja_Utworz`.

## PU4. Akceptacja lub odrzucenie rezerwacji przez pracownika
- Nazwa: Decyzja pracownika
- Opis: Pracownik zatwierdza lub odrzuca rezerwacje oczekujaca.
- Aktor: Pracownik
- Co sie dzieje: System sprawdza, czy pracownik jest aktywny i przypisany do lokalizacji boiska, aktualizuje status i zapisuje decyzje wraz z data.
- Wykorzystane tabele/kolumny: `Pracownik(PracownikId, LokalizacjaId, Aktywny)`, `Boisko(BoiskoId, LokalizacjaId)`, `Rezerwacja(RezerwacjaId, Status, PracownikDecyzjaId, DataDecyzji)`.
- Sposob implementacji: Procedura `dbo.usp_Rezerwacja_Decyzja`.

## PU5. Audyt zmian statusu rezerwacji
- Nazwa: Historia zmian statusu
- Opis: Kazda zmiana statusu rezerwacji powinna byc zapisana do historii z informacja kto i kiedy dokonuje zmiany.
- Aktor: System / Pracownik
- Co sie dzieje: Po aktualizacji rekordu rezerwacji trigger dopisuje rekord do tabeli historii z poprzednim i nowym statusem, data, pracownikiem i powodem.
- Wykorzystane tabele/kolumny: `Rezerwacja(RezerwacjaId, Status, PracownikDecyzjaId)`, `Historia_Statusu_Rezerwacji(RezerwacjaId, PoprzedniStatus, NowyStatus, ZmienionoAt, ZmienionePrzez, Powod)`.
- Sposob implementacji: Trigger `dbo.trg_Rezerwacja_Status_Historia`.
