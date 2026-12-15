# sunrise-hospital-sql-dashboard
PostgreSQL database design and Metabase dashboard for a fictional hospital (class project)
# Sunrise General Hospital: Database & Analytics Dashboard

A class project (ISM 4212) where I designed a relational database for a fictional hospital and built a Metabase dashboard on top of it. All data is fictional; no real patient information is used.

## What I built
- A PostgreSQL database (hosted on Neon) with 7 tables: department, doctor, patient, appointment, diagnosis, appointment_diagnosis, billing
- Primary keys, foreign keys, and CHECK constraints to enforce data integrity
- Data cleaning (e.g., converting empty insurance values to NULL)
- SQL queries using joins, aggregation, and anti-joins
- A 4-chart Metabase dashboard

## Key findings
- Emergency is the busiest department (1,395 appointments)
- Most appointments (3,700) are completed
- Billing: amounts paid trail amounts charged in every department

## Tools
PostgreSQL, DBeaver, Metabase, Neon

## Files
- `Orujova_Tahira_sunrise.sql`: table creation, data checks, and queries
