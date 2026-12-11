USE hospital_erp;

-- Sample data for the Hospital ERP schema (run after task1_schema.sql)

INSERT INTO departments (name, floor) VALUES
('Cardiology', 2), ('Orthopedics', 3), ('Pediatrics', 1), ('General Medicine', 1);

INSERT INTO doctors (first_name, last_name, department_id, specialization, email, hire_date) VALUES
('Ayesha', 'Khan',   1, 'Interventional Cardiology', 'ayesha.khan@hospital.pk', '2018-03-01'),
('Bilal',  'Ahmed',  1, 'Electrophysiology',         'bilal.ahmed@hospital.pk', '2020-07-15'),
('Sara',   'Malik',  2, 'Sports Medicine',           'sara.malik@hospital.pk',  '2019-01-10'),
('Usman',  'Raza',   3, 'General Pediatrics',        'usman.raza@hospital.pk',  '2021-05-20'),
('Hina',   'Shah',   4, 'Internal Medicine',         'hina.shah@hospital.pk',   '2017-09-01'),
('Omar',   'Farooq', 4, 'Family Medicine',           'omar.farooq@hospital.pk', '2022-02-14');

INSERT INTO patients (first_name, last_name, date_of_birth, gender, phone, address) VALUES
('Ali',    'Hassan',  '1965-04-12', 'M', '0300-1111111', 'Lahore'),
('Fatima', 'Noor',    '1990-08-23', 'F', '0300-2222222', 'Karachi'),
('Zain',   'Abbas',   '2018-02-05', 'M', '0300-3333333', 'Islamabad'),
('Maryam', 'Iqbal',   '1972-11-30', 'F', '0300-4444444', 'Lahore'),
('Tariq',  'Mehmood', '1958-06-18', 'M', '0300-5555555', 'Multan'),
('Sana',   'Javed',   '1995-01-09', 'F', '0300-6666666', 'Karachi'),
('Ahmed',  'Siddiqui','2020-10-14', 'M', '0300-7777777', 'Peshawar'),
('Nadia',  'Rehman',  '1980-03-27', 'F', '0300-8888888', 'Quetta');

INSERT INTO rooms (room_number, department_id, room_type, daily_rate) VALUES
('101', 4, 'General', 3000), ('102', 1, 'Private', 8000), ('201', 1, 'ICU', 15000),
('202', 2, 'General', 3500), ('301', 3, 'Private', 7000);

INSERT INTO appointments (patient_id, doctor_id, appointment_time, status, reason) VALUES
(1, 1, '2026-09-03 10:00', 'Completed', 'Chest pain'),
(2, 3, '2026-09-05 11:30', 'Completed', 'Knee injury'),
(3, 4, '2026-09-10 09:00', 'Completed', 'Fever'),
(1, 1, '2026-09-24 10:00', 'Completed', 'Follow-up'),
(4, 5, '2026-10-01 14:00', 'Completed', 'Diabetes check'),
(5, 2, '2026-10-04 12:00', 'Completed', 'Palpitations'),
(6, 6, '2026-10-08 16:00', 'Cancelled', 'Headache'),
(2, 3, '2026-10-12 11:00', 'Completed', 'Physiotherapy review'),
(7, 4, '2026-10-15 10:30', 'Completed', 'Vaccination'),
(8, 5, '2026-10-20 15:00', 'Completed', 'Hypertension'),
(4, 5, '2026-11-02 14:00', 'Completed', 'Diabetes follow-up'),
(5, 1, '2026-11-06 09:30', 'Completed', 'ECG review'),
(3, 4, '2026-11-10 09:00', 'Completed', 'Cough'),
(6, 6, '2026-11-18 16:00', 'Completed', 'Migraine'),
(1, 2, '2026-12-14 10:00', 'Scheduled', 'Routine check');

INSERT INTO admissions (patient_id, room_id, attending_doctor_id, admitted_at, discharged_at) VALUES
(1, 2, 1, '2026-09-03 13:00', '2026-09-07 10:00'),
(2, 4, 3, '2026-09-05 15:00', '2026-09-08 09:00'),
(5, 3, 2, '2026-10-04 14:00', '2026-10-10 11:00'),
(3, 5, 4, '2026-11-10 12:00', '2026-11-12 10:00'),
(8, 1, 5, '2026-11-25 18:00', NULL);

INSERT INTO medications (name, unit_price) VALUES
('Aspirin', 25), ('Atorvastatin', 60), ('Ibuprofen', 20),
('Paracetamol', 10), ('Metformin', 35), ('Amoxicillin', 45);

-- one prescription per completed appointment (appointments 1,2,3,4,5,6,8,10,11,12,13,14)
INSERT INTO prescriptions (appointment_id, prescribed_at)
SELECT appointment_id, appointment_time + INTERVAL 30 MINUTE
FROM appointments
WHERE status = 'Completed' AND appointment_id <> 9
ORDER BY appointment_id;

INSERT INTO prescription_items (prescription_id, medication_id, dosage, quantity) VALUES
(1, 1, '75mg daily', 30), (1, 2, '20mg nightly', 30),
(2, 3, '400mg TDS', 15),
(3, 4, '500mg QID', 12), (3, 6, '250mg TDS', 15),
(4, 2, '20mg nightly', 30),
(5, 5, '500mg BD', 60),
(6, 1, '75mg daily', 30),
(7, 3, '400mg BD', 10),
(8, 1, '75mg daily', 30),
(9, 5, '500mg BD', 60),
(10, 2, '40mg nightly', 30),
(11, 4, '500mg TDS', 10), (11, 6, '250mg TDS', 15),
(12, 4, '500mg PRN', 10);

INSERT INTO bills (patient_id, bill_date) VALUES
(1, '2026-09-07'), (2, '2026-09-08'), (3, '2026-09-10'), (1, '2026-09-24'),
(4, '2026-10-01'), (5, '2026-10-10'), (2, '2026-10-12'), (7, '2026-10-15'),
(8, '2026-10-20'), (4, '2026-11-02'), (5, '2026-11-06'), (3, '2026-11-12'),
(6, '2026-11-18');

INSERT INTO bill_items (bill_id, item_type, description, amount) VALUES
(1, 'Consultation', 'Cardiology consultation', 3000),
(1, 'Room', 'Private room x4 nights', 32000),
(1, 'Medication', 'Aspirin, Atorvastatin', 2550),
(2, 'Consultation', 'Orthopedic consultation', 2500),
(2, 'Room', 'General ward x3 nights', 10500),
(2, 'Procedure', 'Knee X-ray', 4000),
(3, 'Consultation', 'Pediatric consultation', 2000),
(3, 'Medication', 'Paracetamol, Amoxicillin', 795),
(4, 'Consultation', 'Cardiology follow-up', 2000),
(4, 'Medication', 'Atorvastatin', 1800),
(5, 'Consultation', 'General consultation', 1500),
(5, 'Procedure', 'HbA1c test', 2500),
(6, 'Consultation', 'Cardiology consultation', 3000),
(6, 'Room', 'ICU x6 nights', 90000),
(6, 'Procedure', 'Angiography', 45000),
(7, 'Procedure', 'Physiotherapy session', 3000),
(8, 'Procedure', 'Vaccination', 1800),
(9, 'Consultation', 'General consultation', 1500),
(10, 'Consultation', 'General follow-up', 1200),
(10, 'Medication', 'Metformin', 2100),
(11, 'Procedure', 'ECG', 2500),
(12, 'Room', 'Private room x2 nights', 14000),
(12, 'Medication', 'Paracetamol, Amoxicillin', 775),
(13, 'Consultation', 'General consultation', 1500);

INSERT INTO payments (bill_id, amount, paid_at, method) VALUES
(1, 37550, '2026-09-07 11:00', 'Card'),
(2, 17000, '2026-09-08 10:00', 'Cash'),
(3, 2795,  '2026-09-10 10:00', 'Cash'),
(4, 3800,  '2026-09-24 11:00', 'Card'),
(5, 4000,  '2026-10-01 15:00', 'Insurance'),
(6, 100000,'2026-10-10 12:00', 'Insurance'),
(6, 20000, '2026-10-25 12:00', 'Card'),
(7, 3000,  '2026-10-12 12:00', 'Cash'),
(8, 1800,  '2026-10-15 11:00', 'Cash'),
(10, 3300, '2026-11-02 15:00', 'Card'),
(11, 2500, '2026-11-06 10:00', 'Card'),
(12, 14775,'2026-11-12 11:00', 'Insurance');
