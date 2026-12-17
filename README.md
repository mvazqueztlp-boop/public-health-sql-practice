# Public Health Program Visits & Utilization — SQL Analysis

## Overview
A SQL Server (T-SQL) portfolio repository analyzing synthetic public health program visits, care follow-up referrals, and service utilization across NYC boroughs.

*Note: All datasets in this repository are 100% synthetic/practice data created for demonstration purposes.*

## Files
- `program_visits_summary.sql` — Creates a practice visit table, inserts sample records, and calculates total visits and completion rates by borough and service type.
- `referral_and_retention_audit.sql` — Joins synthetic care episodes with follow-up actions to flag missing follow-ups and calculate follow-up rates and average days from intake.
- `utilization_and_follow_up_audit.sql` — Audits synthetic service visits against linked care referrals using a `LEFT JOIN`, identifies missing follow-ups, and summarizes completion, no-show, and follow-up timing metrics via a CTE.

## Key SQL Skills Demonstrated
- Schema & data setup (`CREATE DATABASE`, `CREATE TABLE`, `INSERT`, `DROP TABLE`)
- Filtering, grouping, and sorting (`WHERE`, `GROUP BY`, `ORDER BY`)
- Multi-table joins & data-quality gap checks (`LEFT JOIN`, `IS NULL`, `NULLIF`)
- Conditional aggregation & Common Table Expressions (`CASE WHEN`, `COUNT`, `SUM`, `AVG`, `CAST`, `WITH`)
