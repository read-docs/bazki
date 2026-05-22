USE KlubSportowyDB;
GO

INSERT INTO dbo.Lokalizacja (Nazwa, Miasto, Adres, Telefon)
VALUES
(N'Klub Centrum', N'Warszawa', N'ul. Srodkowa 5', N'222-100-001'),
(N'Klub Polnoc', N'Gdansk', N'ul. Morska 12', N'222-100-002'),
(N'Klub Zachod', N'Wroclaw', N'ul. Lesna 19', N'222-100-003'),
(N'Klub Poludnie', N'Krakow', N'ul. Zielona 44', N'222-100-004'),
(N'Klub Wschod', N'Lublin', N'ul. Debowa 7', N'222-100-005');

INSERT INTO dbo.Boisko (LokalizacjaId, Nazwa, Typ, CzyZadaszone, CenaZaGodzine)
VALUES
(1, N'Boisko Centralne', N'pilka nozna', 1, 180.00),
(1, N'Kort 1', N'tenis', 1, 120.00),
(2, N'Boisko Nadmorskie', N'pilka nozna', 0, 150.00),
(3, N'Sala Treningowa A', N'koszykowka', 1, 140.00),
(4, N'Kort Panoramiczny', N'tenis', 0, 110.00),
(5, N'Boisko Wschodnie', N'pilka nozna', 0, 130.00);

INSERT INTO dbo.Klient (Imie, Nazwisko, Email, Telefon, DataUrodzenia)
VALUES
(N'Adam', N'Nowak', N'adam.nowak@example.com', N'600-100-001', '1992-01-10'),
(N'Kasia', N'Wisniewska', N'kasia.wisniewska@example.com', N'600-100-002', '1995-03-21'),
(N'Piotr', N'Kowalski', N'piotr.kowalski@example.com', N'600-100-003', '1989-09-11'),
(N'Magda', N'Zielinska', N'magda.zielinska@example.com', N'600-100-004', '1998-12-04'),
(N'Jan', N'Wojcik', N'jan.wojcik@example.com', N'600-100-005', '1991-07-18');

INSERT INTO dbo.Pracownik (LokalizacjaId, Imie, Nazwisko, Stanowisko, Email)
VALUES
(1, N'Anna', N'Kaczmarek', N'kierownik', N'anna.kaczmarek@club.example'),
(2, N'Bartek', N'Lewandowski', N'recepcja', N'bartek.lewandowski@club.example'),
(3, N'Celina', N'Pawlak', N'menedzer', N'celina.pawlak@club.example'),
(4, N'Damian', N'Sikora', N'recepcja', N'damian.sikora@club.example'),
(5, N'Ewa', N'Krupa', N'kierownik', N'ewa.krupa@club.example');

INSERT INTO dbo.Trener (Imie, Nazwisko, Specjalizacja, Telefon, StawkaZaGodzine)
VALUES
(N'Robert', N'Adamski', N'pilka nozna', N'700-200-001', 120.00),
(N'Natalia', N'Pietrzak', N'tenis', N'700-200-002', 130.00),
(N'Marcin', N'Gorski', N'koszykowka', N'700-200-003', 115.00),
(N'Ola', N'Jankowska', N'fitness', N'700-200-004', 110.00),
(N'Tomasz', N'Zawadzki', N'rehabilitacja ruchowa', N'700-200-005', 140.00);

INSERT INTO dbo.Trener_Lokalizacja (TrenerId, LokalizacjaId, DataOd)
VALUES
(1, 1, '2024-01-01'),
(1, 2, '2024-01-01'),
(2, 1, '2024-01-01'),
(2, 4, '2024-01-01'),
(3, 3, '2024-01-01'),
(4, 4, '2024-01-01'),
(5, 5, '2024-01-01');

INSERT INTO dbo.Sprzet (LokalizacjaId, Nazwa, Kategoria, NumerInwentarzowy)
VALUES
(1, N'Pilka meczowa', N'pilki', N'INV-FOOT-001'),
(1, N'Siatka tenisowa', N'akcesoria', N'INV-TENN-002'),
(2, N'Pilka treningowa', N'pilki', N'INV-FOOT-003'),
(3, N'Kosz zapasowy', N'osprzet', N'INV-BASK-004'),
(4, N'Rakiety zestaw', N'sprzet treningowy', N'INV-TENN-005'),
(5, N'Pachołki treningowe', N'akcesoria', N'INV-GEN-006');

INSERT INTO dbo.Rezerwacja (KlientId, BoiskoId, TrenerId, PracownikDecyzjaId, StartAt, EndAt, Status, CzyPilna, Uwagi, DataUtworzenia, DataDecyzji)
VALUES
(1, 1, 1, 1, '2026-05-21T09:00:00', '2026-05-21T10:00:00', N'potwierdzona', 0, N'Trening poranny', '2026-04-01T08:00:00', '2026-04-01T08:10:00'),
(2, 2, 2, NULL, '2026-05-21T10:30:00', '2026-05-21T11:30:00', N'oczekujaca', 1, N'Szybka rezerwacja z trenerem', '2026-04-02T08:00:00', NULL),
(3, 3, NULL, 2, '2026-05-22T12:00:00', '2026-05-22T13:00:00', N'potwierdzona', 0, N'Mecz firmowy', '2026-04-03T08:00:00', '2026-04-03T08:20:00'),
(4, 4, 3, 3, '2026-05-23T14:00:00', '2026-05-23T15:30:00', N'odrzucona', 1, N'Za duzo sprzetu', '2026-04-04T08:00:00', '2026-04-04T08:30:00'),
(5, 5, 5, 5, '2026-05-24T18:00:00', '2026-05-24T19:30:00', N'anulowana', 0, N'Klient odwolal', '2026-04-05T08:00:00', '2026-04-05T09:00:00');

INSERT INTO dbo.Rezerwacja_Sprzet (RezerwacjaId, SprzetId)
VALUES
(1, 1),
(1, 2),
(2, 3),
(3, 4),
(4, 5),
(5, 6);

INSERT INTO dbo.Historia_Statusu_Rezerwacji (RezerwacjaId, PoprzedniStatus, NowyStatus, ZmienionoAt, ZmienionePrzez, Powod)
VALUES
(1, NULL, N'potwierdzona', '2026-04-01T08:10:00', 1, N'Automatyczne potwierdzenie'),
(2, NULL, N'oczekujaca', '2026-04-02T08:00:05', NULL, N'Wymaga akceptacji'),
(3, NULL, N'potwierdzona', '2026-04-03T08:20:00', 2, N'Zatwierdzone przez pracownika'),
(4, NULL, N'odrzucona', '2026-04-04T08:30:00', 3, N'Kolizja zasobow'),
(5, NULL, N'anulowana', '2026-04-05T09:00:00', 5, N'Anulacja klienta');
