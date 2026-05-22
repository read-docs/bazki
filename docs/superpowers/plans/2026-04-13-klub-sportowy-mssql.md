# Klub Sportowy MSSQL Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build a reusable MSSQL database project for a multi-location sports club reservation system that fully satisfies `projekt.pdf` and is strong enough for grade 6.

**Architecture:** The solution is SQL-first and split into focused files: schema, seed data, business objects, and SQL test scripts. Business rules are enforced primarily in stored procedures and triggers, with constraints for structural integrity. Documentation artifacts mirror school requirements: system description, use cases, ERD reference, constraint rationale, and object explanations.

**Tech Stack:** MSSQL Server, T-SQL, SQLCMD/SSMS/Azure Data Studio, Markdown docs

---

## File Structure

- Create: `sql/00_rebuild_database.sql` - idempotent drop/create entry script
- Create: `sql/01_schema.sql` - tables, PK/FK/UNIQUE/CHECK/NOT NULL
- Create: `sql/02_seed_data.sql` - realistic seed data (>=5 records per table)
- Create: `sql/03_business_objects.sql` - procedures, trigger, view/CTE helper queries
- Create: `sql/04_demo_queries.sql` - presentation/demo queries
- Create: `tests/sql/01_constraints_fail_then_pass.sql` - negative/positive constraint checks
- Create: `tests/sql/02_business_flow_fail_then_pass.sql` - reservation workflow tests
- Create: `docs/project-description.md` - Etap 1 description
- Create: `docs/use-cases.md` - Etap 2 (>=4 use cases)
- Create: `docs/erd-reference.md` - instructions and link/path to hand-drawn ERD scan
- Create: `docs/constraints-rationale.md` - why relations/constraints are chosen
- Create: `docs/sql-objects-explained.md` - code snippets + purpose for each SQL object
- Create: `docs/presentation-checklist.md` - Q&A prep + live task rehearsal plan

### Task 1: Scaffold project files and idempotent rebuild script

**Files:**
- Create: `sql/00_rebuild_database.sql`
- Test: `tests/sql/01_constraints_fail_then_pass.sql`

- [ ] **Step 1: Write failing smoke test (database does not exist yet)**

```sql
USE master;
GO

IF DB_ID('KlubSportowyDB') IS NOT NULL
    THROW 51000, 'Expected missing DB before first run test.', 1;
GO
```

- [ ] **Step 2: Run smoke test to verify initial failure path exists**

Run: `sqlcmd -S localhost -E -d master -i tests/sql/01_constraints_fail_then_pass.sql`
Expected: first section indicates DB not created yet.

- [ ] **Step 3: Write minimal rebuild script**

```sql
USE master;
GO

IF DB_ID('KlubSportowyDB') IS NOT NULL
BEGIN
    ALTER DATABASE KlubSportowyDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE KlubSportowyDB;
END
GO

CREATE DATABASE KlubSportowyDB;
GO
```

- [ ] **Step 4: Run rebuild script twice to prove reusability start**

Run: `sqlcmd -S localhost -E -d master -i sql/00_rebuild_database.sql`
Expected: PASS (no errors)

Run again: `sqlcmd -S localhost -E -d master -i sql/00_rebuild_database.sql`
Expected: PASS (no errors)

- [ ] **Step 5: Commit**

```bash
git add sql/00_rebuild_database.sql tests/sql/01_constraints_fail_then_pass.sql
git commit -m "feat: add idempotent database rebuild script"
```

### Task 2: Implement schema with all required constraints

**Files:**
- Create: `sql/01_schema.sql`
- Modify: `sql/00_rebuild_database.sql`
- Test: `tests/sql/01_constraints_fail_then_pass.sql`

- [ ] **Step 1: Write failing constraint test for overlapping status value and invalid date range**

```sql
USE KlubSportowyDB;
GO

INSERT INTO Rezerwacja (RezerwacjaId, KlientId, BoiskoId, StartAt, EndAt, Status)
VALUES (1, 1, 1, '2026-05-20T10:00:00', '2026-05-20T09:00:00', 'BLEDNY');
GO
```

- [ ] **Step 2: Run test to verify it fails before schema exists**

Run: `sqlcmd -S localhost -E -d master -i tests/sql/01_constraints_fail_then_pass.sql`
Expected: FAIL with "Invalid object name 'Rezerwacja'".

- [ ] **Step 3: Add schema with keys and constraints**

```sql
USE KlubSportowyDB;
GO

CREATE TABLE Lokalizacja (
    LokalizacjaId INT IDENTITY(1,1) PRIMARY KEY,
    Nazwa NVARCHAR(120) NOT NULL,
    Miasto NVARCHAR(100) NOT NULL,
    Adres NVARCHAR(180) NOT NULL,
    IsActive BIT NOT NULL CONSTRAINT DF_Lokalizacja_IsActive DEFAULT 1
);

CREATE TABLE Klient (
    KlientId INT IDENTITY(1,1) PRIMARY KEY,
    Imie NVARCHAR(80) NOT NULL,
    Nazwisko NVARCHAR(80) NOT NULL,
    Email NVARCHAR(150) NOT NULL UNIQUE,
    Telefon NVARCHAR(20) NOT NULL UNIQUE
);

CREATE TABLE Rezerwacja (
    RezerwacjaId INT IDENTITY(1,1) PRIMARY KEY,
    KlientId INT NOT NULL,
    BoiskoId INT NOT NULL,
    TrenerId INT NULL,
    PracownikDecyzjaId INT NULL,
    StartAt DATETIME2 NOT NULL,
    EndAt DATETIME2 NOT NULL,
    Status NVARCHAR(20) NOT NULL,
    CONSTRAINT CK_Rezerwacja_Czas CHECK (EndAt > StartAt),
    CONSTRAINT CK_Rezerwacja_Status CHECK (Status IN ('oczekujaca','potwierdzona','odrzucona','anulowana'))
);
```

- [ ] **Step 4: Wire schema execution into rebuild flow**

Run sequence:
`sqlcmd -S localhost -E -d KlubSportowyDB -i sql/01_schema.sql`

After wiring into `sql/00_rebuild_database.sql`, validate orchestration with:
`sqlcmd -S localhost -E -d master -i sql/00_rebuild_database.sql`

Expected: PASS and objects visible in `sys.tables`.

- [ ] **Step 5: Commit**

```bash
git add sql/00_rebuild_database.sql sql/01_schema.sql tests/sql/01_constraints_fail_then_pass.sql
git commit -m "feat: add relational schema with core constraints"
```

### Task 3: Seed realistic data (>=5 rows per required table)

**Files:**
- Create: `sql/02_seed_data.sql`
- Test: `tests/sql/01_constraints_fail_then_pass.sql`

- [ ] **Step 1: Write failing row-count assertions before seed**

```sql
USE KlubSportowyDB;
GO

IF (SELECT COUNT(*) FROM Lokalizacja) < 5 THROW 51000, 'Lokalizacja < 5', 1;
IF (SELECT COUNT(*) FROM Klient) < 5 THROW 51000, 'Klient < 5', 1;
GO
```

- [ ] **Step 2: Run count test and confirm fail**

Run: `sqlcmd -S localhost -E -d KlubSportowyDB -i tests/sql/01_constraints_fail_then_pass.sql`
Expected: FAIL on row count check.

- [ ] **Step 3: Add minimal realistic seed inserts**

```sql
USE KlubSportowyDB;
GO

INSERT INTO Lokalizacja (Nazwa, Miasto, Adres)
VALUES
('Klub Polnoc', 'Gdansk', 'ul. Morska 12'),
('Klub Poludnie', 'Krakow', 'ul. Zielona 44'),
('Klub Centrum', 'Warszawa', 'ul. Srodkowa 5'),
('Klub Zachod', 'Wroclaw', 'ul. Lesna 19'),
('Klub Wschod', 'Lublin', 'ul. Debowa 7');
```

- [ ] **Step 4: Re-run seed and count checks**

Run: `sqlcmd -S localhost -E -d KlubSportowyDB -i sql/02_seed_data.sql`
Expected: PASS when validating `sql/02_seed_data.sql` in isolation.

In the final integrated flow, `sql/02_seed_data.sql` is loaded by `sql/00_rebuild_database.sql`, so the end-to-end run should use rebuild + tests instead of re-running seed separately.

Run: `sqlcmd -S localhost -E -d KlubSportowyDB -i tests/sql/01_constraints_fail_then_pass.sql`
Expected: PASS for minimum counts.

- [ ] **Step 5: Commit**

```bash
git add sql/02_seed_data.sql tests/sql/01_constraints_fail_then_pass.sql
git commit -m "feat: add realistic seed data for all core tables"
```

### Task 4: Add procedure for reservation creation with transaction

**Files:**
- Create: `sql/03_business_objects.sql`
- Test: `tests/sql/02_business_flow_fail_then_pass.sql`

- [ ] **Step 1: Write failing test for duplicate booking interval**

```sql
USE KlubSportowyDB;
GO

EXEC dbo.usp_Rezerwacja_Utworz
    @KlientId = 1,
    @BoiskoId = 1,
    @StartAt = '2026-05-21T10:00:00',
    @EndAt = '2026-05-21T11:00:00',
    @TrenerId = NULL;
GO
```

- [ ] **Step 2: Run test and verify fail because proc missing**

Run: `sqlcmd -S localhost -E -d KlubSportowyDB -i tests/sql/02_business_flow_fail_then_pass.sql`
Expected: FAIL with "Could not find stored procedure".

- [ ] **Step 3: Implement minimal procedure with transaction and conflict checks**

```sql
CREATE OR ALTER PROCEDURE dbo.usp_Rezerwacja_Utworz
    @KlientId INT,
    @BoiskoId INT,
    @StartAt DATETIME2,
    @EndAt DATETIME2,
    @TrenerId INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;

    IF EXISTS (
        SELECT 1
        FROM Rezerwacja r
        WHERE r.BoiskoId = @BoiskoId
          AND r.Status IN ('oczekujaca','potwierdzona')
          AND @StartAt < r.EndAt
          AND @EndAt > r.StartAt
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 51000, 'Konflikt terminu boiska.', 1;
    END;

    INSERT INTO Rezerwacja (KlientId, BoiskoId, TrenerId, StartAt, EndAt, Status)
    VALUES (@KlientId, @BoiskoId, @TrenerId, @StartAt, @EndAt, 'oczekujaca');

    COMMIT TRANSACTION;
END;
```

- [ ] **Step 4: Run business flow test to verify first pass path**

Run: `sqlcmd -S localhost -E -d KlubSportowyDB -i tests/sql/02_business_flow_fail_then_pass.sql`
Expected: first booking PASS, second overlapping booking FAIL.

- [ ] **Step 5: Commit**

```bash
git add sql/03_business_objects.sql tests/sql/02_business_flow_fail_then_pass.sql
git commit -m "feat: add transactional reservation creation procedure"
```

### Task 5: Add decision procedure and status-history trigger

**Files:**
- Modify: `sql/03_business_objects.sql`
- Test: `tests/sql/02_business_flow_fail_then_pass.sql`

- [ ] **Step 1: Write failing test for status history row insertion**

```sql
USE KlubSportowyDB;
GO

EXEC dbo.usp_Rezerwacja_Decyzja
    @RezerwacjaId = 1,
    @PracownikId = 1,
    @NowyStatus = 'potwierdzona';

IF NOT EXISTS (
    SELECT 1
    FROM Historia_Statusu_Rezerwacji
    WHERE RezerwacjaId = 1 AND Status = 'potwierdzona'
)
    THROW 51000, 'Brak wpisu w historii statusu.', 1;
GO
```

- [ ] **Step 2: Run test to verify missing objects fail**

Run: `sqlcmd -S localhost -E -d KlubSportowyDB -i tests/sql/02_business_flow_fail_then_pass.sql`
Expected: FAIL on missing decision proc/trigger behavior.

- [ ] **Step 3: Implement decision procedure and update trigger**

```sql
CREATE OR ALTER PROCEDURE dbo.usp_Rezerwacja_Decyzja
    @RezerwacjaId INT,
    @PracownikId INT,
    @NowyStatus NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE Rezerwacja
    SET Status = @NowyStatus,
        PracownikDecyzjaId = @PracownikId
    WHERE RezerwacjaId = @RezerwacjaId;
END;
GO

CREATE OR ALTER TRIGGER dbo.trg_Rezerwacja_Status_Historia
ON Rezerwacja
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO Historia_Statusu_Rezerwacji (RezerwacjaId, Status, ZmienionoAt)
    SELECT i.RezerwacjaId, i.Status, SYSDATETIME()
    FROM inserted i
    INNER JOIN deleted d ON d.RezerwacjaId = i.RezerwacjaId
    WHERE i.Status <> d.Status;
END;
```

- [ ] **Step 4: Re-run test and verify history writes correctly**

Run: `sqlcmd -S localhost -E -d KlubSportowyDB -i tests/sql/02_business_flow_fail_then_pass.sql`
Expected: PASS and at least one row in `Historia_Statusu_Rezerwacji`.

- [ ] **Step 5: Commit**

```bash
git add sql/03_business_objects.sql tests/sql/02_business_flow_fail_then_pass.sql
git commit -m "feat: add decision procedure and reservation status audit trigger"
```

### Task 6: Add reporting view and demo query set

**Files:**
- Modify: `sql/03_business_objects.sql`
- Create: `sql/04_demo_queries.sql`
- Test: `tests/sql/02_business_flow_fail_then_pass.sql`

- [ ] **Step 1: Write failing test for reporting view output**

```sql
USE KlubSportowyDB;
GO

SELECT TOP (1) * FROM dbo.vw_Rezerwacje_Aktywne_WgLokalizacji;
GO
```

- [ ] **Step 2: Run test to confirm view missing**

Run: `sqlcmd -S localhost -E -d KlubSportowyDB -i tests/sql/02_business_flow_fail_then_pass.sql`
Expected: FAIL with "Invalid object name 'dbo.vw_Rezerwacje_Aktywne_WgLokalizacji'".

- [ ] **Step 3: Implement view and demo queries for presentation**

```sql
CREATE OR ALTER VIEW dbo.vw_Rezerwacje_Aktywne_WgLokalizacji
AS
SELECT
    l.Nazwa AS Lokalizacja,
    b.Nazwa AS Boisko,
    r.RezerwacjaId,
    r.StartAt,
    r.EndAt,
    r.Status
FROM Rezerwacja r
JOIN Boisko b ON b.BoiskoId = r.BoiskoId
JOIN Lokalizacja l ON l.LokalizacjaId = b.LokalizacjaId
WHERE r.Status IN ('oczekujaca','potwierdzona');
GO
```

- [ ] **Step 4: Re-run view check and demo query script**

Run: `sqlcmd -S localhost -E -d KlubSportowyDB -i sql/04_demo_queries.sql`
Expected: PASS with non-empty result sets.

- [ ] **Step 5: Commit**

```bash
git add sql/03_business_objects.sql sql/04_demo_queries.sql tests/sql/02_business_flow_fail_then_pass.sql
git commit -m "feat: add reporting view and presentation query pack"
```

### Task 7: Complete delivery documentation package

**Files:**
- Create: `docs/project-description.md`
- Create: `docs/use-cases.md`
- Create: `docs/erd-reference.md`
- Create: `docs/constraints-rationale.md`
- Create: `docs/sql-objects-explained.md`
- Create: `docs/presentation-checklist.md`

- [ ] **Step 1: Write failing review checklist test (all required docs must exist)**

```sql
-- Manual fail condition checklist:
-- Missing any of the six required docs = FAIL.
-- Missing ERD scan reference path in docs/erd-reference.md = FAIL.
```

- [ ] **Step 2: Run manual checklist and confirm it fails before docs creation**

Run: `ls docs`
Expected: missing required files.

- [ ] **Step 3: Write docs with exact project-specific content**

```md
# Przypadki uzycia

## PU1 Wyszukanie wolnych boisk
- Aktor: Klient
- Tabele: Lokalizacja, Boisko, Rezerwacja
- Implementacja: widok raportowy
```

- [ ] **Step 4: Validate docs against `projekt.pdf` requirements**

Run: `grep -n "PU1\|PU2\|PU3\|PU4" docs/use-cases.md`
Expected: 4+ use cases present.

Run: `grep -n "procedura\|trigger\|transakcja\|widok\|CTE" docs/sql-objects-explained.md`
Expected: 5 different SQL elements documented.

- [ ] **Step 5: Commit**

```bash
git add docs/project-description.md docs/use-cases.md docs/erd-reference.md docs/constraints-rationale.md docs/sql-objects-explained.md docs/presentation-checklist.md
git commit -m "docs: add complete submission and presentation documentation"
```

### Task 8: Final verification and submission bundle

**Files:**
- Modify: `sql/00_rebuild_database.sql` (optional orchestration calls)
- Modify: `docs/presentation-checklist.md`

- [ ] **Step 1: Write failing end-to-end verification script**

```sql
-- fail if any command in full pipeline errors:
-- 00_rebuild (includes schema + seed + business objects) -> tests
```

- [ ] **Step 2: Run full pipeline and capture failures**

Run from the repository root: `sqlcmd -S localhost -E -d master -i sql/00_rebuild_database.sql && sqlcmd -S localhost -E -d KlubSportowyDB -i tests/sql/01_constraints_fail_then_pass.sql && sqlcmd -S localhost -E -d KlubSportowyDB -i tests/sql/02_business_flow_fail_then_pass.sql`
Expected: initially at least one failure until all prior tasks are complete.

- [ ] **Step 3: Fix remaining issues and make pipeline pass**

```sql
-- apply smallest SQL changes needed to satisfy failing checks.
```

- [ ] **Step 4: Re-run full pipeline for green state**

Run the same command as Step 2.
Expected: PASS with no SQL errors.

- [ ] **Step 5: Commit and prepare classroom package**

```bash
git add sql docs tests
git commit -m "chore: finalize verified MSSQL project package for submission"
```

## Coverage Check (self-review)

- Etap 0: covered by scoped topic and grade-6 extras in Tasks 6-7.
- Etap 1: covered in `docs/project-description.md` (Task 7).
- Etap 2: covered in `docs/use-cases.md` with actor/tables/implementation (Task 7).
- Etap 3: covered in `docs/erd-reference.md` + hand-drawn scan link (Task 7).
- Etap 4: covered by `sql/00..02` and rationale doc (Tasks 1-3, 7).
- Etap 5: covered by procedures/trigger/transaction/view/tests/object doc (Tasks 4-7).
- Etap 6: covered by `sql/04_demo_queries.sql` and `docs/presentation-checklist.md` (Tasks 6-8).
