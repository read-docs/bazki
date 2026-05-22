USE KlubSportowyDB;
GO

CREATE TABLE dbo.Lokalizacja (
    LokalizacjaId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Lokalizacja PRIMARY KEY,
    Nazwa NVARCHAR(120) NOT NULL CONSTRAINT UQ_Lokalizacja_Nazwa UNIQUE,
    Miasto NVARCHAR(100) NOT NULL,
    Adres NVARCHAR(180) NOT NULL,
    Telefon NVARCHAR(20) NOT NULL CONSTRAINT UQ_Lokalizacja_Telefon UNIQUE,
    CzyAktywna BIT NOT NULL CONSTRAINT DF_Lokalizacja_CzyAktywna DEFAULT (1)
);

CREATE TABLE dbo.Boisko (
    BoiskoId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Boisko PRIMARY KEY,
    LokalizacjaId INT NOT NULL,
    Nazwa NVARCHAR(120) NOT NULL,
    Typ NVARCHAR(40) NOT NULL,
    CzyZadaszone BIT NOT NULL CONSTRAINT DF_Boisko_CzyZadaszone DEFAULT (0),
    CenaZaGodzine DECIMAL(10,2) NOT NULL,
    CONSTRAINT FK_Boisko_Lokalizacja FOREIGN KEY (LokalizacjaId) REFERENCES dbo.Lokalizacja(LokalizacjaId),
    CONSTRAINT UQ_Boisko_Lokalizacja_Nazwa UNIQUE (LokalizacjaId, Nazwa),
    CONSTRAINT CK_Boisko_Cena CHECK (CenaZaGodzine > 0)
);

CREATE TABLE dbo.Klient (
    KlientId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Klient PRIMARY KEY,
    Imie NVARCHAR(80) NOT NULL,
    Nazwisko NVARCHAR(80) NOT NULL,
    Email NVARCHAR(150) NOT NULL CONSTRAINT UQ_Klient_Email UNIQUE,
    Telefon NVARCHAR(20) NOT NULL CONSTRAINT UQ_Klient_Telefon UNIQUE,
    DataUrodzenia DATE NULL,
    CONSTRAINT CK_Klient_Email CHECK (Email LIKE N'%_@_%._%')
);

CREATE TABLE dbo.Pracownik (
    PracownikId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Pracownik PRIMARY KEY,
    LokalizacjaId INT NOT NULL,
    Imie NVARCHAR(80) NOT NULL,
    Nazwisko NVARCHAR(80) NOT NULL,
    Stanowisko NVARCHAR(80) NOT NULL,
    Email NVARCHAR(150) NOT NULL CONSTRAINT UQ_Pracownik_Email UNIQUE,
    Aktywny BIT NOT NULL CONSTRAINT DF_Pracownik_Aktywny DEFAULT (1),
    CONSTRAINT FK_Pracownik_Lokalizacja FOREIGN KEY (LokalizacjaId) REFERENCES dbo.Lokalizacja(LokalizacjaId)
);

CREATE TABLE dbo.Trener (
    TrenerId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Trener PRIMARY KEY,
    Imie NVARCHAR(80) NOT NULL,
    Nazwisko NVARCHAR(80) NOT NULL,
    Specjalizacja NVARCHAR(120) NOT NULL,
    Telefon NVARCHAR(20) NOT NULL CONSTRAINT UQ_Trener_Telefon UNIQUE,
    StawkaZaGodzine DECIMAL(10,2) NOT NULL,
    Aktywny BIT NOT NULL CONSTRAINT DF_Trener_Aktywny DEFAULT (1),
    CONSTRAINT CK_Trener_Stawka CHECK (StawkaZaGodzine > 0)
);

CREATE TABLE dbo.Trener_Lokalizacja (
    TrenerId INT NOT NULL,
    LokalizacjaId INT NOT NULL,
    DataOd DATE NOT NULL,
    CONSTRAINT PK_Trener_Lokalizacja PRIMARY KEY (TrenerId, LokalizacjaId),
    CONSTRAINT FK_TrenerLokalizacja_Trener FOREIGN KEY (TrenerId) REFERENCES dbo.Trener(TrenerId),
    CONSTRAINT FK_TrenerLokalizacja_Lokalizacja FOREIGN KEY (LokalizacjaId) REFERENCES dbo.Lokalizacja(LokalizacjaId),
    CONSTRAINT CK_TrenerLokalizacja_Data CHECK (DataOd <= CONVERT(date, GETDATE()))
);

CREATE TABLE dbo.Sprzet (
    SprzetId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Sprzet PRIMARY KEY,
    LokalizacjaId INT NOT NULL,
    Nazwa NVARCHAR(120) NOT NULL,
    Kategoria NVARCHAR(80) NOT NULL,
    NumerInwentarzowy NVARCHAR(40) NOT NULL CONSTRAINT UQ_Sprzet_Numer UNIQUE,
    CzyDostepny BIT NOT NULL CONSTRAINT DF_Sprzet_CzyDostepny DEFAULT (1),
    CONSTRAINT FK_Sprzet_Lokalizacja FOREIGN KEY (LokalizacjaId) REFERENCES dbo.Lokalizacja(LokalizacjaId),
    CONSTRAINT UQ_Sprzet_Lokalizacja_Nazwa UNIQUE (LokalizacjaId, Nazwa)
);

CREATE TABLE dbo.Rezerwacja (
    RezerwacjaId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Rezerwacja PRIMARY KEY,
    KlientId INT NOT NULL,
    BoiskoId INT NOT NULL,
    TrenerId INT NULL,
    PracownikDecyzjaId INT NULL,
    StartAt DATETIME2(0) NOT NULL,
    EndAt DATETIME2(0) NOT NULL,
    Status NVARCHAR(20) NOT NULL,
    CzyPilna BIT NOT NULL CONSTRAINT DF_Rezerwacja_CzyPilna DEFAULT (0),
    Uwagi NVARCHAR(400) NULL,
    DataUtworzenia DATETIME2(0) NOT NULL CONSTRAINT DF_Rezerwacja_DataUtworzenia DEFAULT (SYSDATETIME()),
    DataDecyzji DATETIME2(0) NULL,
    CONSTRAINT FK_Rezerwacja_Klient FOREIGN KEY (KlientId) REFERENCES dbo.Klient(KlientId),
    CONSTRAINT FK_Rezerwacja_Boisko FOREIGN KEY (BoiskoId) REFERENCES dbo.Boisko(BoiskoId),
    CONSTRAINT FK_Rezerwacja_Trener FOREIGN KEY (TrenerId) REFERENCES dbo.Trener(TrenerId),
    CONSTRAINT FK_Rezerwacja_Pracownik FOREIGN KEY (PracownikDecyzjaId) REFERENCES dbo.Pracownik(PracownikId),
    CONSTRAINT CK_Rezerwacja_Czas CHECK (EndAt > StartAt),
    CONSTRAINT CK_Rezerwacja_Status CHECK (Status IN (N'oczekujaca', N'potwierdzona', N'odrzucona', N'anulowana'))
);

CREATE TABLE dbo.Rezerwacja_Sprzet (
    RezerwacjaId INT NOT NULL,
    SprzetId INT NOT NULL,
    CONSTRAINT PK_Rezerwacja_Sprzet PRIMARY KEY (RezerwacjaId, SprzetId),
    CONSTRAINT FK_Rezerwacja_Sprzet_Rezerwacja FOREIGN KEY (RezerwacjaId) REFERENCES dbo.Rezerwacja(RezerwacjaId),
    CONSTRAINT FK_Rezerwacja_Sprzet_Sprzet FOREIGN KEY (SprzetId) REFERENCES dbo.Sprzet(SprzetId)
);

CREATE TABLE dbo.Historia_Statusu_Rezerwacji (
    HistoriaId INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_Historia_Statusu PRIMARY KEY,
    RezerwacjaId INT NOT NULL,
    PoprzedniStatus NVARCHAR(20) NULL,
    NowyStatus NVARCHAR(20) NOT NULL,
    ZmienionoAt DATETIME2(0) NOT NULL CONSTRAINT DF_Historia_Statusu_ZmienionoAt DEFAULT (SYSDATETIME()),
    ZmienionePrzez INT NULL,
    Powod NVARCHAR(300) NULL,
    CONSTRAINT FK_Historia_Statusu_Rezerwacja FOREIGN KEY (RezerwacjaId) REFERENCES dbo.Rezerwacja(RezerwacjaId),
    CONSTRAINT FK_Historia_Statusu_Pracownik FOREIGN KEY (ZmienionePrzez) REFERENCES dbo.Pracownik(PracownikId),
    CONSTRAINT CK_Historia_Statusu CHECK (NowyStatus IN (N'oczekujaca', N'potwierdzona', N'odrzucona', N'anulowana'))
);

CREATE INDEX IX_Rezerwacja_Boisko_Terminy ON dbo.Rezerwacja (BoiskoId, StartAt, EndAt, Status);
CREATE INDEX IX_Rezerwacja_Trener_Terminy ON dbo.Rezerwacja (TrenerId, StartAt, EndAt, Status) WHERE TrenerId IS NOT NULL;
CREATE INDEX IX_Rezerwacja_Sprzet_SprzetId ON dbo.Rezerwacja_Sprzet (SprzetId);
