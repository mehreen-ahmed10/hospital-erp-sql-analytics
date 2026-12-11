# Hospital ERP: SQL Database Project

Arrowstack Internship, Database Management (SQL) track.

| Task | File | What it covers |
|------|------|----------------|
| Task 1: 3NF Relational Schema for Hospital ERP | `task1_schema_mysql.sql`, `task1_sample_data_mysql.sql` | 12 normalized tables, PK/FK, CHECK and UNIQUE constraints, indexes, sample data |
| Task 2: Business Analytics with Window Functions & CTEs | `task2_queries_mysql.sql` | 8 analytics queries using RANK, DENSE_RANK, NTILE, LAG, ROW_NUMBER, running SUM, AVG OVER, and a recursive CTE |

## How to run

Requires MySQL 8.0 or newer. From the `mysql>` prompt:

```sql
SOURCE path/to/task1_schema_mysql.sql;
SOURCE path/to/task1_sample_data_mysql.sql;
SOURCE path/to/task2_queries_mysql.sql;
```

The schema script creates the `hospital_erp` database itself.

## Entity-relationship diagram

```mermaid
erDiagram
    DEPARTMENTS ||--o{ DOCTORS : employs
    DEPARTMENTS ||--o{ ROOMS : has
    PATIENTS ||--o{ APPOINTMENTS : books
    DOCTORS ||--o{ APPOINTMENTS : attends
    PATIENTS ||--o{ ADMISSIONS : admitted
    ROOMS ||--o{ ADMISSIONS : hosts
    DOCTORS ||--o{ ADMISSIONS : supervises
    APPOINTMENTS ||--o{ PRESCRIPTIONS : produces
    PRESCRIPTIONS ||--|{ PRESCRIPTION_ITEMS : contains
    MEDICATIONS ||--o{ PRESCRIPTION_ITEMS : listed_in
    PATIENTS ||--o{ BILLS : receives
    BILLS ||--|{ BILL_ITEMS : contains
    BILLS ||--o{ PAYMENTS : settled_by
```

## Normalization (why the schema is in 3NF)

- **1NF:** every column is atomic. A prescription with several medicines is stored as several rows in `prescription_items`, not as a comma-separated list.
- **2NF:** the only composite key, `(prescription_id, medication_id)`, has no partial dependency, because dosage and quantity depend on the full key.
- **3NF:** no non-key column depends on another non-key column:
  - Department names live only in `departments`; doctors and rooms hold just the foreign key.
  - Medication prices live only in `medications`.
  - Bill totals and payment status are not stored. They are derived from `bill_items` and `payments` (Task 2, Q3), so they can never go out of sync.

## Task 2 queries

1. **Doctor workload ranking** within each department (`RANK`, share of department total)
2. **Monthly revenue**, with running total and month-over-month growth (`SUM OVER`, `LAG`)
3. **Outstanding balance and payment status** per bill (multiple CTEs)
4. **Patient spending quartiles** and cumulative revenue share (`NTILE`, Pareto)
5. **Visit history**, with visit number and days since last visit (`ROW_NUMBER`, `LAG`, named `WINDOW`)
6. **Top 2 medications** per department (`DENSE_RANK`)
7. **Length of stay** compared with the department average (`AVG OVER PARTITION`)
8. **Daily inpatient census** for a month, including zero days (recursive CTE)

## Tools

MySQL 8.0, MySQL command-line client
