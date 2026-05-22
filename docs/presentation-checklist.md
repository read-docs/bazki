# Checklista prezentacji

## Przed prezentacja
- uruchom skrypt `sql/00_rebuild_database.sql` z katalogu glownego repo (tworzy baze, schema, dane i obiekty biznesowe)
- uruchom test `tests/sql/01_constraints_fail_then_pass.sql`
- uruchom test `tests/sql/02_business_flow_fail_then_pass.sql`
- sprawdz liczniki rekordow
- otworz widok aktywnych rezerwacji

## Co umiec pokazac
- roznice miedzy FK i CHECK
- dlaczego kolizje sa w procedurze, a nie w samym constraint
- jak dziala trigger audytowy
- jak transakcja chroni spojnosc danych
- jak ERD odpowiada tabelom w SQL

## Pytania kontrolne
- Jakie sa glowne encje?
- Jak system chroni przed podwojna rezerwacja?
- Co sie stanie przy zmianie statusu?
- Po co jest tabela historii?
- Jakie obiekty SQL zostaly uzyte?
