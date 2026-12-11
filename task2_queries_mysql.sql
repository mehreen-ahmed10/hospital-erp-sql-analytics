-- =====================================================================
-- Task 2: Business Analytics Queries with Window Functions & CTEs
-- Runs against the Hospital ERP schema from Task 1 (MySQL 8.0+)
-- =====================================================================
USE hospital_erp;

-- Q1. Doctor workload ranking within each department
--     (CTE + RANK + share of department total)
WITH doctor_load AS (
    SELECT d.department_id,
           CONCAT(d.first_name, ' ', d.last_name) AS doctor,
           SUM(CASE WHEN a.status = 'Completed' THEN 1 ELSE 0 END) AS completed_visits
    FROM doctors d
    LEFT JOIN appointments a ON a.doctor_id = d.doctor_id
    GROUP BY d.department_id, d.doctor_id, d.first_name, d.last_name
)
SELECT dep.name AS department,
       dl.doctor,
       dl.completed_visits,
       RANK() OVER (PARTITION BY dl.department_id ORDER BY dl.completed_visits DESC) AS rank_in_dept,
       ROUND(100.0 * dl.completed_visits
             / NULLIF(SUM(dl.completed_visits) OVER (PARTITION BY dl.department_id), 0), 1) AS pct_of_dept
FROM doctor_load dl
JOIN departments dep ON dep.department_id = dl.department_id
ORDER BY department, rank_in_dept;


-- Q2. Monthly revenue with running total and month-over-month growth
--     (CTE + SUM OVER + LAG)
WITH monthly AS (
    SELECT DATE_FORMAT(paid_at, '%Y-%m') AS month_label,
           SUM(amount) AS revenue
    FROM payments
    GROUP BY DATE_FORMAT(paid_at, '%Y-%m')
)
SELECT month_label,
       revenue,
       SUM(revenue) OVER (ORDER BY month_label) AS running_total,
       LAG(revenue) OVER (ORDER BY month_label) AS prev_month_revenue,
       ROUND(100.0 * (revenue - LAG(revenue) OVER (ORDER BY month_label))
             / NULLIF(LAG(revenue) OVER (ORDER BY month_label), 0), 1) AS mom_growth_pct
FROM monthly
ORDER BY month_label;


-- Q3. Outstanding balance and payment status per bill
--     (multiple CTEs; status is derived, not stored -> keeps schema in 3NF)
WITH bill_totals AS (
    SELECT bill_id, SUM(amount) AS total FROM bill_items GROUP BY bill_id
),
paid AS (
    SELECT bill_id, SUM(amount) AS paid FROM payments GROUP BY bill_id
)
SELECT b.bill_id,
       CONCAT(p.first_name, ' ', p.last_name) AS patient,
       b.bill_date,
       bt.total,
       COALESCE(pd.paid, 0)            AS paid,
       bt.total - COALESCE(pd.paid, 0) AS balance,
       CASE WHEN COALESCE(pd.paid, 0) = 0        THEN 'Unpaid'
            WHEN COALESCE(pd.paid, 0) < bt.total THEN 'Partially Paid'
            ELSE 'Paid' END              AS payment_status
FROM bills b
JOIN patients p     ON p.patient_id = b.patient_id
JOIN bill_totals bt ON bt.bill_id   = b.bill_id
LEFT JOIN paid pd   ON pd.bill_id   = b.bill_id
ORDER BY balance DESC, b.bill_id;


-- Q4. Patient spending quartiles and cumulative revenue share (Pareto)
--     (CTE + NTILE + running SUM / total SUM)
WITH spend AS (
    SELECT b.patient_id, SUM(bi.amount) AS total_billed
    FROM bills b
    JOIN bill_items bi ON bi.bill_id = b.bill_id
    GROUP BY b.patient_id
)
SELECT CONCAT(p.first_name, ' ', p.last_name) AS patient,
       s.total_billed,
       NTILE(4) OVER (ORDER BY s.total_billed DESC) AS spend_quartile,
       ROUND(100.0 * SUM(s.total_billed) OVER (ORDER BY s.total_billed DESC
                                               ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW)
             / SUM(s.total_billed) OVER (), 1) AS cumulative_pct
FROM spend s
JOIN patients p ON p.patient_id = s.patient_id
ORDER BY s.total_billed DESC;


-- Q5. Visit history: visit number and days since previous visit per patient
--     (ROW_NUMBER + LAG with a named WINDOW)
SELECT CONCAT(p.first_name, ' ', p.last_name) AS patient,
       a.appointment_time,
       ROW_NUMBER() OVER w AS visit_number,
       LAG(a.appointment_time) OVER w AS previous_visit,
       DATEDIFF(a.appointment_time, LAG(a.appointment_time) OVER w) AS days_since_last
FROM appointments a
JOIN patients p ON p.patient_id = a.patient_id
WHERE a.status = 'Completed'
WINDOW w AS (PARTITION BY a.patient_id ORDER BY a.appointment_time)
ORDER BY patient, a.appointment_time;


-- Q6. Top 2 most-prescribed medications per department
--     (chained CTEs + DENSE_RANK)
WITH med_usage AS (
    SELECT dep.name AS department,
           m.name   AS medication,
           SUM(pi.quantity) AS units_prescribed
    FROM prescription_items pi
    JOIN prescriptions pr ON pr.prescription_id = pi.prescription_id
    JOIN appointments a   ON a.appointment_id   = pr.appointment_id
    JOIN doctors d        ON d.doctor_id        = a.doctor_id
    JOIN departments dep  ON dep.department_id  = d.department_id
    JOIN medications m    ON m.medication_id    = pi.medication_id
    GROUP BY dep.name, m.name
),
ranked AS (
    SELECT department, medication, units_prescribed,
           DENSE_RANK() OVER (PARTITION BY department ORDER BY units_prescribed DESC) AS rnk
    FROM med_usage
)
SELECT department, medication, units_prescribed, rnk
FROM ranked
WHERE rnk <= 2
ORDER BY department, rnk;


-- Q7. Length of stay per admission compared with the department average
--     (CTE + AVG OVER PARTITION; ongoing stays measured to now)
WITH stays AS (
    SELECT r.department_id,
           CONCAT(p.first_name, ' ', p.last_name) AS patient,
           ad.admitted_at,
           ad.discharged_at,
           TIMESTAMPDIFF(HOUR, ad.admitted_at, COALESCE(ad.discharged_at, NOW())) / 24 AS stay_days
    FROM admissions ad
    JOIN rooms r    ON r.room_id    = ad.room_id
    JOIN patients p ON p.patient_id = ad.patient_id
)
SELECT dep.name AS department,
       s.patient,
       s.admitted_at,
       s.discharged_at,
       ROUND(s.stay_days, 1) AS stay_days,
       ROUND(AVG(s.stay_days) OVER (PARTITION BY s.department_id), 1) AS dept_avg_stay,
       ROUND(s.stay_days - AVG(s.stay_days) OVER (PARTITION BY s.department_id), 1) AS diff_from_avg
FROM stays s
JOIN departments dep ON dep.department_id = s.department_id
ORDER BY department, s.admitted_at;


-- Q8. Daily inpatient census for November 2026, including zero days
--     (RECURSIVE CTE to generate a calendar)
WITH RECURSIVE calendar AS (
    SELECT DATE('2026-11-01') AS cal_date
    UNION ALL
    SELECT cal_date + INTERVAL 1 DAY FROM calendar WHERE cal_date < '2026-11-30'
)
SELECT c.cal_date,
       COUNT(ad.admission_id) AS patients_in_house
FROM calendar c
LEFT JOIN admissions ad
       ON DATE(ad.admitted_at) <= c.cal_date
      AND (ad.discharged_at IS NULL OR DATE(ad.discharged_at) > c.cal_date)
GROUP BY c.cal_date
ORDER BY c.cal_date;
