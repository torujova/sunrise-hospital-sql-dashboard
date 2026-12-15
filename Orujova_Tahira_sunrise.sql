-- ISM 4212 Final Project: Sunrise General Hospital
-- Student: Orujova, Tahira
-- Database: sunrise (PostgreSQL on Neon)

-- create database sunrise;   (done once in DBeaver before running this script)
select current_database();


-- 1. department
CREATE TABLE department (
    dept_id    integer PRIMARY KEY,
    dept_name  varchar(50) NOT NULL UNIQUE
);

-- 2. doctor
CREATE TABLE doctor (
    doctor_id   integer PRIMARY KEY,
    first_name  varchar(50) NOT NULL,
    last_name   varchar(50) NOT NULL,
    dept_id     integer NOT NULL REFERENCES department(dept_id)
);

-- 3. patient
CREATE TABLE patient (
    patient_id      integer PRIMARY KEY,
    first_name      varchar(50) NOT NULL,
    last_name       varchar(50) NOT NULL,
    date_of_birth   date NOT NULL,
    sex             char(1) NOT NULL CHECK (sex IN ('F', 'M', 'O')),
    phone           varchar(30),
    email           varchar(100),
    insurance_plan  varchar(100)
);

-- 4. appointment
CREATE TABLE appointment (
    appt_id       integer PRIMARY KEY,
    patient_id    integer NOT NULL REFERENCES patient(patient_id),
    doctor_id     integer NOT NULL REFERENCES doctor(doctor_id),
    dept_id       integer NOT NULL REFERENCES department(dept_id),
    start_time    timestamp NOT NULL,
    status        varchar(20) NOT NULL
                  CHECK (status IN ('Scheduled', 'Completed', 'No-Show', 'Cancelled')),
    duration_min  integer
);

-- 5. diagnosis
CREATE TABLE diagnosis (
    diagnosis_code  varchar(20) PRIMARY KEY,
    description     varchar(100) NOT NULL
);

-- 6. appointment_diagnosis (linking table)
CREATE TABLE appointment_diagnosis (
    appt_id         integer NOT NULL REFERENCES appointment(appt_id),
    diagnosis_code  varchar(20) NOT NULL REFERENCES diagnosis(diagnosis_code),
    PRIMARY KEY (appt_id, diagnosis_code)
);

-- 7. billing
CREATE TABLE billing (
    bill_id       integer PRIMARY KEY,
    appt_id       integer NOT NULL UNIQUE REFERENCES appointment(appt_id),
    total_charge  numeric(10,2) NOT NULL,
    amount_paid   numeric(10,2) NOT NULL,
    payer         varchar(100) NOT NULL,
    bill_date     date NOT NULL
);

-- To check if imported in correct order

SELECT 1 AS load_order, 'department' AS table_name, count(*) AS row_count FROM department
UNION ALL
SELECT 2, 'doctor', count(*) FROM doctor
UNION ALL
SELECT 3, 'patient', count(*) FROM patient
UNION ALL
SELECT 4, 'appointment', count(*) FROM appointment
UNION ALL
SELECT 5, 'diagnosis', count(*) FROM diagnosis
UNION ALL
SELECT 6, 'appointment_diagnosis', count(*) FROM appointment_diagnosis
UNION ALL
SELECT 7, 'billing', count(*) FROM billing
ORDER BY load_order;


SELECT table_name FROM information_schema.tables
WHERE table_schema = 'public' ORDER BY table_name;

SELECT conrelid::regclass AS table_name, conname, contype
FROM pg_constraint
WHERE connamespace = 'public'::regnamespace
ORDER BY contype, table_name;

SELECT count(*) FROM patient WHERE insurance_plan IS NULL;

SELECT count(*) FROM patient WHERE insurance_plan = '';

SELECT count(*) FROM appointment;

SELECT count(*) FROM appointment WHERE appt_id IN (999991, 999992);


-- Fix: uninsured patients must be NULL, not empty text
UPDATE patient SET insurance_plan = NULL WHERE insurance_plan = '';
-- Re-check after the fix. Expected: 167
SELECT count(*) FROM patient WHERE insurance_plan IS NULL;




-- Failing insert 1: an appointment with the invalid status 'Maybe'
-- INSERT INTO appointment (appt_id, patient_id, doctor_id, dept_id, start_time, status, duration_min)
-- VALUES (999991, (SELECT min(patient_id) FROM patient), (SELECT min(doctor_id) FROM doctor),
--         (SELECT min(dept_id) FROM department), '2026-12-10 09:00', 'Maybe', NULL);
-- Error: new row for relation "appointment" violates check constraint "appointment_status_check"
-- Why it failed: the CHECK rule only allows Scheduled, Completed, No-Show and Cancelled.


-- Failing insert 2: an appointment for a patient who does not exist (patient 999999)
-- INSERT INTO appointment (appt_id, patient_id, doctor_id, dept_id, start_time, status, duration_min)
-- VALUES (999992, 999999,
--         (SELECT min(doctor_id) FROM doctor),
--         (SELECT min(dept_id) FROM department),
--         '2026-12-10 09:00', 'Scheduled', NULL);
-- Error: insert or update on table "appointment" violates foreign key constraint "appointment_patient_id_fkey"
-- Detail: Key (patient_id)=(999999) is not present in table "patient".
-- Why it failed: the foreign key on appointment.patient_id only accepts ids that exist in patient.




--Q1
-- How many appointments has each department had, busiest first?

SELECT d.dept_name, count(*) AS appointment_count
FROM appointment a
JOIN department d USING (dept_id)
GROUP BY d.dept_name
ORDER BY appointment_count DESC;

-- answer: each department has had:
-- emergency:1,395; cardiology:1,007; orthopedics:853; radiology:718; neurology:566; oncology:461


--Q2
-- How many appointments are there in each status?
SELECT status, count(*) AS appointment_count
FROM appointment
GROUP BY status
ORDER BY appointment_count DESC;

-- completed:3,700; scheduled:500; no-show:469; cancelled:331


--Q3
-- What are the ten most frequent diagnoses, with their descriptions?
SELECT dg.diagnosis_code, dg.description, count(*) AS times_used
FROM appointment_diagnosis ad
JOIN diagnosis dg USING (diagnosis_code)
GROUP BY dg.diagnosis_code, dg.description
ORDER BY times_used DESC
LIMIT 10;

-- answer: Essential hypertension I10, Low back pain M54.5, Chest pain R07.9, Concussion S06.0X0, Pneumonia J18.9, Abnormal finding R91.8
--Osteoarthritis of the knee M17.11, Coronary artery disease I25.10, Atrial fibrillation I48.91, Migraine G43.909


--Q4
-- Which doctors have never had an appointment?
SELECT d.doctor_id, d.first_name, d.last_name
FROM doctor d
LEFT JOIN appointment a USING (doctor_id)
WHERE a.appt_id IS NULL
ORDER BY d.doctor_id;

-- 20 Tara Tran and 25 Yara Young


--Q5
-- For each department, how much was charged in total and how much was paid?
SELECT d.dept_name,
       sum(b.total_charge) AS total_charged,
       sum(b.amount_paid)  AS total_paid
FROM billing b
JOIN appointment a USING (appt_id)
JOIN department d USING (dept_id)
GROUP BY d.dept_name
ORDER BY total_charged DESC;

-- Emergency: 1439948.46; 1148016.73
-- Cardiology: 721334.03; 580978.50
-- Oncology: 670975.90; 538921.28
-- Orthopedics: 481191.80; 391417.81
-- Neurology: 363232.74; 301419.80
-- Radiology: 252444.67; 204613.37



























