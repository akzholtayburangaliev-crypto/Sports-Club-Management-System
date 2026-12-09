# Case 19 — Sports Club Management System

PostgreSQL 18, pgAdmin 4.

## Құрылымы

- `database/` — базаны, кестелерді құру және деректер (00, 01, 02), деректерді басқару (04), бизнес-функциялар (05)
- `queries/` — сұраулар (03_queries.sql)
- `docs/` — есеп (Word) және ER-диаграмма
- `presentation/` — презентация
- `results/` — pgAdmin скриншоттары
- `run_all.sql` — барлық скрипттерді реті бойынша іске қосады (psql үшін)

## Іске қосу реті

1. `database/00_create_database.sql` — `postgres` базасында
2. `database/01_schema.sql`, `database/02_data.sql`, `queries/03_queries.sql`, `database/04_data_management.sql`, `database/05_business_functions.sql` — `sports_club_db` базасында
