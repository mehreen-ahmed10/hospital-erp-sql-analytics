-- =====================================================================
-- Task 1: 3NF Relational Database Schema for a Hospital ERP
-- Database: MySQL 8.0+
-- =====================================================================
-- Normalization notes
--  1NF: every column holds one atomic value; no repeating groups
--       (medications on a prescription live in prescription_items rows).
--  2NF: the only composite key (prescription_items) has no partial
--       dependencies: dosage/quantity depend on the whole key.
--  3NF: no transitive dependencies:
--       * department name lives only in departments (doctors keep an FK)
--       * medication price lives only in medications
--       * bill totals and payment status are NOT stored; they are derived
--         from bill_items and payments (see task2_queries.sql)
-- =====================================================================

CREATE DATABASE IF NOT EXISTS hospital_erp;
USE hospital_erp;

DROP TABLE IF EXISTS payments, bill_items, bills, prescription_items,
    prescriptions, medications, admissions, appointments, rooms,
    patients, doctors, departments;

CREATE TABLE departments (
    department_id  INT AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(100) NOT NULL UNIQUE,
    floor          SMALLINT
);

CREATE TABLE doctors (
    doctor_id      INT AUTO_INCREMENT PRIMARY KEY,
    first_name     VARCHAR(50)  NOT NULL,
    last_name      VARCHAR(50)  NOT NULL,
    department_id  INT NOT NULL,
    specialization VARCHAR(100),
    email          VARCHAR(120) UNIQUE,
    hire_date      DATE NOT NULL,
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

CREATE TABLE patients (
    patient_id     INT AUTO_INCREMENT PRIMARY KEY,
    first_name     VARCHAR(50) NOT NULL,
    last_name      VARCHAR(50) NOT NULL,
    date_of_birth  DATE NOT NULL,
    gender         CHAR(1) CHECK (gender IN ('M', 'F', 'O')),
    phone          VARCHAR(20) UNIQUE,
    address        TEXT
);

CREATE TABLE rooms (
    room_id        INT AUTO_INCREMENT PRIMARY KEY,
    room_number    VARCHAR(10) NOT NULL UNIQUE,
    department_id  INT NOT NULL,
    room_type      VARCHAR(20) NOT NULL CHECK (room_type IN ('General', 'Private', 'ICU')),
    daily_rate     NUMERIC(10,2) NOT NULL CHECK (daily_rate >= 0),
    FOREIGN KEY (department_id) REFERENCES departments(department_id)
);

CREATE TABLE appointments (
    appointment_id   INT AUTO_INCREMENT PRIMARY KEY,
    patient_id       INT NOT NULL,
    doctor_id        INT NOT NULL,
    appointment_time DATETIME NOT NULL,
    status           VARCHAR(20) NOT NULL DEFAULT 'Scheduled'
                     CHECK (status IN ('Scheduled', 'Completed', 'Cancelled')),
    reason           VARCHAR(200),
    UNIQUE (doctor_id, appointment_time),         -- no double booking
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES doctors(doctor_id)
);

CREATE TABLE admissions (
    admission_id        INT AUTO_INCREMENT PRIMARY KEY,
    patient_id          INT NOT NULL,
    room_id             INT NOT NULL,
    attending_doctor_id INT NOT NULL,
    admitted_at         DATETIME NOT NULL,
    discharged_at       DATETIME,
    CHECK (discharged_at IS NULL OR discharged_at >= admitted_at),
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id),
    FOREIGN KEY (room_id) REFERENCES rooms(room_id),
    FOREIGN KEY (attending_doctor_id) REFERENCES doctors(doctor_id)
);

CREATE TABLE medications (
    medication_id  INT AUTO_INCREMENT PRIMARY KEY,
    name           VARCHAR(100) NOT NULL UNIQUE,
    unit_price     NUMERIC(10,2) NOT NULL CHECK (unit_price >= 0)
);

CREATE TABLE prescriptions (
    prescription_id INT AUTO_INCREMENT PRIMARY KEY,
    appointment_id  INT NOT NULL,
    prescribed_at   DATETIME NOT NULL,
    FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id)
);

CREATE TABLE prescription_items (
    prescription_id INT NOT NULL,
    medication_id   INT NOT NULL,
    dosage          VARCHAR(50) NOT NULL,
    quantity        INT NOT NULL CHECK (quantity > 0),
    PRIMARY KEY (prescription_id, medication_id),
    FOREIGN KEY (prescription_id) REFERENCES prescriptions(prescription_id) ON DELETE CASCADE,
    FOREIGN KEY (medication_id) REFERENCES medications(medication_id)
);

CREATE TABLE bills (
    bill_id     INT AUTO_INCREMENT PRIMARY KEY,
    patient_id  INT NOT NULL,
    bill_date   DATE NOT NULL,
    FOREIGN KEY (patient_id) REFERENCES patients(patient_id)
);

CREATE TABLE bill_items (
    bill_item_id INT AUTO_INCREMENT PRIMARY KEY,
    bill_id      INT NOT NULL,
    item_type    VARCHAR(20) NOT NULL
                 CHECK (item_type IN ('Consultation', 'Room', 'Medication', 'Procedure')),
    description  VARCHAR(200) NOT NULL,
    amount       NUMERIC(12,2) NOT NULL CHECK (amount >= 0),
    FOREIGN KEY (bill_id) REFERENCES bills(bill_id) ON DELETE CASCADE
);

CREATE TABLE payments (
    payment_id  INT AUTO_INCREMENT PRIMARY KEY,
    bill_id     INT NOT NULL,
    amount      NUMERIC(12,2) NOT NULL CHECK (amount > 0),
    paid_at     DATETIME NOT NULL,
    method      VARCHAR(20) NOT NULL CHECK (method IN ('Cash', 'Card', 'Insurance', 'Transfer')),
    FOREIGN KEY (bill_id) REFERENCES bills(bill_id)
);

-- Composite index for patient visit-history queries
-- (MySQL creates an index for every foreign key automatically)
CREATE INDEX idx_appointments_patient_time ON appointments(patient_id, appointment_time);
