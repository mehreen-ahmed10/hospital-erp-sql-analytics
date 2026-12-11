# Hospital ERP: Business Analytics with Window Functions & CTEs

Arrowstack Internship, Database Management (SQL) track. **Task 2: Complex Business Analytics Queries with Window Functions & CTEs.**

The queries run on the Hospital ERP schema from Task 1, so the schema and sample data files are included in this repo.

## Files

| File | Purpose |
|------|---------|
| `task1_schema_mysql.sql` | Creates the `hospital_erp` database and tables |
| `task1_sample_data_mysql.sql` | Loads the sample data |
| `task2_queries_mysql.sql` | The 8 analytics queries |

## How to run

Requires MySQL 8.0 or newer. Run the files in this order from the `mysql>` prompt:

```sql
SOURCE path/to/task1_schema_mysql.sql;
SOURCE path/to/task1_sample_data_mysql.sql;
SOURCE path/to/task2_queries_mysql.sql;
```

## Queries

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
