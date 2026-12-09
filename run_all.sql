\set ON_ERROR_STOP on
DROP DATABASE IF EXISTS sports_club_db;
\i database/00_create_database.sql
\c sports_club_db
\i database/01_schema.sql
\i database/02_data.sql
\i queries/03_queries.sql
\i database/04_data_management.sql
\i database/05_business_functions.sql
