# Uzasadnienie ograniczen

## PRIMARY KEY
- `dbo.Lokalizacja(LokalizacjaId)` — identyfikuje kazdy klub.
- `dbo.Boisko(BoiskoId)` — odroznia boiska w ramach wielu lokalizacji.
- `dbo.Klient(KlientId)` — pozwala jednoznacznie wskazac klienta w rezerwacji.
- `dbo.Pracownik(PracownikId)` — identyfikuje osobe podejmujaca decyzje.
- `dbo.Trener(TrenerId)` — identyfikuje trenera.
- `dbo.Trener_Lokalizacja(TrenerId, LokalizacjaId)` — modeluje przypisanie N..N.
- `dbo.Sprzet(SprzetId)` — identyfikuje konkretny egzemplarz sprzetu.
- `dbo.Rezerwacja(RezerwacjaId)` — glowny rekord transakcyjny.
- `dbo.Rezerwacja_Sprzet(RezerwacjaId, SprzetId)` — zabezpiecza unikalne powiazanie rezerwacja-sprzet.
- `dbo.Historia_Statusu_Rezerwacji(HistoriaId)` — porzadkuje wpisy audytu.

## FOREIGN KEY
- `Boisko.LokalizacjaId -> Lokalizacja.LokalizacjaId` — boisko nie istnieje bez klubu.
- `Pracownik.LokalizacjaId -> Lokalizacja.LokalizacjaId` — pracownik jest przypisany do lokalizacji.
- `Trener_Lokalizacja.TrenerId -> Trener.TrenerId` — wpis przypisania nie moze wskazywac nieistniejacego trenera.
- `Trener_Lokalizacja.LokalizacjaId -> Lokalizacja.LokalizacjaId` — przypisanie musi dotyczyc istniejącej lokalizacji.
- `Sprzet.LokalizacjaId -> Lokalizacja.LokalizacjaId` — sprzet jest fizycznie powiazany z klubem.
- `Rezerwacja.KlientId -> Klient.KlientId` — rezerwacja zawsze ma klienta.
- `Rezerwacja.BoiskoId -> Boisko.BoiskoId` — rezerwacja dotyczy konkretnego boiska.
- `Rezerwacja.TrenerId -> Trener.TrenerId` — trener, jesli wskazany, musi istniec.
- `Rezerwacja.PracownikDecyzjaId -> Pracownik.PracownikId` — decyzja wskazuje realnego pracownika.
- `Rezerwacja_Sprzet.RezerwacjaId -> Rezerwacja.RezerwacjaId` — sprzet nie wisi bez rezerwacji.
- `Rezerwacja_Sprzet.SprzetId -> Sprzet.SprzetId` — powiazanie dotyczy istniejącego sprzetu.
- `Historia_Statusu_Rezerwacji.RezerwacjaId -> Rezerwacja.RezerwacjaId` — audyt odnosi sie do konkretnej rezerwacji.
- `Historia_Statusu_Rezerwacji.ZmienionePrzez -> Pracownik.PracownikId` — audyt decyzji wskazuje pracownika, gdy istnieje.

## UNIQUE
- `Lokalizacja.Nazwa` i `Lokalizacja.Telefon` — brak duplikatow klubow i ich kontaktu.
- `Klient.Email` i `Klient.Telefon` — jeden klient = jeden kontakt.
- `Pracownik.Email` — pracownik nie moze miec powtarzajacego sie konta.
- `Trener.Telefon` — unikalny kontakt dla trenera.
- `Sprzet.NumerInwentarzowy` — kazdy egzemplarz ma jednoznaczny numer.
- `Boisko(LokalizacjaId, Nazwa)` oraz `Sprzet(LokalizacjaId, Nazwa)` — nazwy sa unikalne w obrebie lokalizacji.

## NOT NULL
- Wymusza komplet danych dla encji bazowych: nazwy lokalizacji, boisk, danych kontaktowych, dat rezerwacji i statusu.
- Zabezpiecza kluczowe pola procesu: `StartAt`, `EndAt`, `Status`, `KlientId`, `BoiskoId`.
- W audycie gwarantuje, ze kazdy wpis ma identyfikator rezerwacji i czas zmiany.

## CHECK
- `CK_Boisko_Cena` — cena boiska musi byc dodatnia.
- `CK_Klient_Email` — podstawowa walidacja formatu email.
- `CK_Trener_Stawka` — stawka trenera musi byc dodatnia.
- `CK_TrenerLokalizacja_Data` — przypisanie trenera nie moze zaczynac sie w przyszlosci względem dzisiaj.
- `CK_Rezerwacja_Czas` — koniec rezerwacji musi byc po starcie.
- `CK_Rezerwacja_Status` — status rezerwacji ograniczony do wspieranych wartosci.
- `CK_Historia_Statusu` — historia przechowuje tylko dopuszczalne statusy.

## Dlaczego kolizje sa w procedurach
Konflikt terminow nie da sie pewnie opisac prostym constraintem, bo wymaga sprawdzenia wielu wierszy i porownania przedzialow czasowych. Dlatego walidacja kolizji dla boiska, trenera i sprzetu jest w procedurze biznesowej.

## Dlaczego audyt jest w triggerze
Trigger gwarantuje zapis historii nawet wtedy, gdy status zmieni aplikacja, procedura lub narzedzie administracyjne.
