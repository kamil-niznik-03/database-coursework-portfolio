-- CREATE DATABASE up2206709_adcon_cw1;

CREATE TYPE staff_title_enum AS ENUM('Mr', 'Dr', 'Mrs', 'Ms', 'Prof');
CREATE TYPE appt_status_enum AS ENUM('Scheduled', 'Completed', 'Cancelled', 'No-Show');
CREATE TYPE appt_type_enum AS ENUM('Consultation', 'Physiotherapy', 'Diagnostic Imaging', 'Minor Surgery', 'Follow-Up', 'Other');
CREATE TYPE room_type_enum AS ENUM('Consultation', 'Theatre', 'Imaging', 'Physiotherapy', 'Recovery', 'Office');
CREATE TYPE payment_status_enum AS ENUM('Pending', 'Paid', 'Partially Paid', 'Overdue', 'Waived');
CREATE TYPE payment_method_enum AS ENUM('Cash', 'Card', 'Bank Transfer', 'Insurance', 'Other');
CREATE TYPE dispensing_status_enum AS ENUM('Pending', 'Dispensed', 'Cancelled');
CREATE TYPE referral_type_enum AS ENUM('Internal', 'External');
CREATE TYPE referral_outcome_enum AS ENUM('Pending', 'Accepted', 'Declined', 'Completed');
CREATE TYPE clinic_status_enum AS ENUM('Active', 'Planned', 'Closed');
CREATE TYPE employment_status_enum AS ENUM('Active', 'On Leave', 'Terminated', 'Suspended');
CREATE TYPE severity_enum AS ENUM('Mild', 'Moderate', 'Severe', 'Critical');
CREATE TYPE flag_type_enum AS ENUM('Allergy', 'Chronic Condition', 'Surgical History', 'Other');

CREATE TABLE country (
    country_code CHAR(3) PRIMARY KEY,
    country_name VARCHAR(50) NOT NULL
);

CREATE TABLE address (
    add_id SERIAL PRIMARY KEY,
    country_code CHAR(3) NOT NULL,
    add_line_1 VARCHAR(50) NOT NULL,
    add_line_2 VARCHAR(50),
    add_city VARCHAR(30) NOT NULL,
    add_postcode VARCHAR(10) NOT NULL,
    FOREIGN KEY (country_code) REFERENCES country(country_code)
);

CREATE TABLE emergency_contact (
    emer_id SERIAL PRIMARY KEY,
    add_id INT NOT NULL,
    emer_first_name VARCHAR(50) NOT NULL,
    emer_mid_name VARCHAR(50),
    emer_last_name VARCHAR(50) NOT NULL,
    emer_email VARCHAR(150) NOT NULL UNIQUE,
    emer_phone_number VARCHAR(15) NOT NULL UNIQUE,
    FOREIGN KEY (add_id) REFERENCES address(add_id)
);

CREATE TABLE role (
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL,
    role_description TEXT
);

CREATE TABLE medical_flag (
    flag_id SERIAL PRIMARY KEY,
    flag_type flag_type_enum NOT NULL,
    flag_name VARCHAR(100) NOT NULL,
    flag_description TEXT
);

CREATE TABLE clinic (
    clinic_id SERIAL PRIMARY KEY,
    add_id INT NOT NULL,
    country_code CHAR(3) NOT NULL,
    clinic_name VARCHAR(100) NOT NULL,
    clinic_status clinic_status_enum NOT NULL DEFAULT 'Active',
    FOREIGN KEY (add_id) REFERENCES address(add_id),
    FOREIGN KEY (country_code) REFERENCES country(country_code)
);

CREATE TABLE building (
    building_id SERIAL PRIMARY KEY,
    add_id INT NOT NULL,
    clinic_id INT NOT NULL,
    building_name VARCHAR(50) NOT NULL,
    FOREIGN KEY (add_id) REFERENCES address(add_id),
    FOREIGN KEY (clinic_id) REFERENCES clinic(clinic_id)
);

CREATE TABLE department (
    dept_id SERIAL PRIMARY KEY,
    dept_head INT[],
    dept_name VARCHAR(100) NOT NULL,
    dept_description TEXT
);

CREATE TABLE department_clinic (
    dept_id INT NOT NULL,
    clinic_id INT NOT NULL,
    PRIMARY KEY(dept_id, clinic_id),
    FOREIGN KEY (dept_id) REFERENCES department(dept_id),
    FOREIGN KEY (clinic_id) REFERENCES clinic(clinic_id)
);

CREATE TABLE equipment (
    equip_id SERIAL PRIMARY KEY,
    equip_name VARCHAR(50) NOT NULL,
    equip_type VARCHAR(50) NOT NULL,
    equip_description TEXT
);

CREATE TABLE room (
    room_id SERIAL PRIMARY KEY,
    building_id INT NOT NULL,
    room_capacity INT NOT NULL DEFAULT 1,
    room_type room_type_enum NOT NULL,
    FOREIGN KEY (building_id) REFERENCES building(building_id)
);

CREATE TABLE room_equipment (
    room_id INT NOT NULL,
    equip_id INT NOT NULL,
    equip_quantity INT NOT NULL DEFAULT 1,
    PRIMARY KEY (room_id, equip_id),
    FOREIGN KEY (room_id) REFERENCES room(room_id),
    FOREIGN KEY (equip_id) REFERENCES equipment(equip_id)
);

CREATE TABLE schedule (
    schedule_id SERIAL PRIMARY KEY,
    schedule_code VARCHAR(10) NOT NULL
);

CREATE TABLE staff (
    staff_id SERIAL PRIMARY KEY,
    dept_id INT NOT NULL,
    role_id INT[],
    emer_id INT,
    add_id INT NOT NULL,
    schedule_id INT NOT NULL,
    staff_title staff_title_enum NOT NULL,
    staff_first_name VARCHAR(50) NOT NULL,
    staff_mid_name VARCHAR(50),
    staff_last_name VARCHAR(50) NOT NULL,
    staff_work_email VARCHAR(150),
    staff_personal_email VARCHAR(150) NOT NULL UNIQUE,
    staff_phone_number VARCHAR(15) NOT NULL UNIQUE,
    staff_date_of_birth DATE NOT NULL,
    staff_qualifications VARCHAR(150),
    staff_gmc_number VARCHAR(20) UNIQUE,
    staff_specialisation VARCHAR(100),
    staff_employment_start_date DATE NOT NULL,
    staff_employment_status employment_status_enum NOT NULL DEFAULT 'Active',
    FOREIGN KEY (dept_id) REFERENCES department(dept_id),
    FOREIGN KEY (emer_id) REFERENCES emergency_contact(emer_id),
    FOREIGN KEY (add_id) REFERENCES address(add_id),
    FOREIGN KEY (schedule_id) REFERENCES schedule(schedule_id)
);

-- Trigger: validate role_id array + auto-generate work email
CREATE OR REPLACE FUNCTION check_staff() RETURNS TRIGGER AS $$
DECLARE rol_id INT;
BEGIN
    FOREACH rol_id IN ARRAY NEW.role_id LOOP
        IF NOT EXISTS (SELECT 1 FROM role WHERE role_id = rol_id) THEN
            RAISE EXCEPTION 'Role ID % not found', rol_id;
        END IF;
    END LOOP;
    NEW.staff_work_email := CONCAT(LOWER(NEW.staff_first_name), '.', LOWER(NEW.staff_last_name), '@bayviewmedical.co.uk');
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER staff_trigger BEFORE INSERT OR UPDATE ON staff
FOR EACH ROW EXECUTE FUNCTION check_staff();

-- Trigger: validate dept_head array in department
CREATE OR REPLACE FUNCTION check_department_head() RETURNS TRIGGER AS $$
DECLARE sta_id INT;
BEGIN
    IF NEW.dept_head IS NOT NULL THEN
        FOREACH sta_id IN ARRAY NEW.dept_head LOOP
            IF NOT EXISTS (SELECT 1 FROM staff WHERE staff_id = sta_id) THEN
                RAISE EXCEPTION 'Staff ID % not found', sta_id;
            END IF;
        END LOOP;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_check_department_head BEFORE INSERT OR UPDATE ON department
FOR EACH ROW EXECUTE FUNCTION check_department_head();

CREATE TABLE treatment (
    treatment_id SERIAL PRIMARY KEY,
    dept_id INT NOT NULL,
    treatment_code VARCHAR(20) NOT NULL UNIQUE,
    treatment_name VARCHAR(100) NOT NULL,
    treatment_description TEXT,
    treatment_duration_mins INT NOT NULL,
    treatment_cost DECIMAL(10, 2) NOT NULL,
    treatment_equipment_notes TEXT,
    FOREIGN KEY (dept_id) REFERENCES department(dept_id)
);

CREATE TABLE patient (
    pat_id SERIAL PRIMARY KEY,
    assigned_gp INT,
    add_id INT NOT NULL,
    emer_id INT,
    pat_first_name VARCHAR(50) NOT NULL,
    pat_mid_name VARCHAR(50),
    pat_last_name VARCHAR(50) NOT NULL,
    pat_email VARCHAR(150) NOT NULL UNIQUE,
    pat_phone_number VARCHAR(15) NOT NULL UNIQUE,
    pat_date_of_birth DATE NOT NULL,
    pat_gender VARCHAR(20),
    pat_nhs_number VARCHAR(15) UNIQUE,
    pat_registration_date DATE NOT NULL DEFAULT CURRENT_DATE,
    FOREIGN KEY (assigned_gp) REFERENCES staff(staff_id),
    FOREIGN KEY (add_id) REFERENCES address(add_id),
    FOREIGN KEY (emer_id) REFERENCES emergency_contact(emer_id)
);

CREATE TABLE patient_flag (
    pat_id INT NOT NULL,
    flag_id INT NOT NULL,
    severity severity_enum,
    flag_notes TEXT,
    PRIMARY KEY (pat_id, flag_id),
    FOREIGN KEY (pat_id) REFERENCES patient(pat_id),
    FOREIGN KEY (flag_id) REFERENCES medical_flag(flag_id)
);

CREATE TABLE appointment (
    appt_id SERIAL PRIMARY KEY,
    pat_id INT NOT NULL,
    staff_id INT NOT NULL,
    room_id INT NOT NULL,
    treatment_id INT NOT NULL,
    appt_date DATE NOT NULL,
    appt_time TIME NOT NULL,
    appt_duration INT NOT NULL,
    appt_type appt_type_enum NOT NULL,
    appt_status appt_status_enum NOT NULL DEFAULT 'Scheduled',
    appt_notes TEXT,
    FOREIGN KEY (pat_id) REFERENCES patient(pat_id),
    FOREIGN KEY (staff_id) REFERENCES staff(staff_id),
    FOREIGN KEY (room_id) REFERENCES room(room_id),
    FOREIGN KEY (treatment_id) REFERENCES treatment(treatment_id)
);

-- Prevent double-booking of practitioner (same staff, overlapping time)
CREATE OR REPLACE FUNCTION check_practitioner_availability() RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM appointment
        WHERE staff_id = NEW.staff_id
            AND appt_date = NEW.appt_date
            AND appt_status NOT IN ('Cancelled', 'No-Show')
            AND appt_id != COALESCE(NEW.appt_id, 0)
            AND (
                NEW.appt_time < (appt_time + (appt_duration || ' minutes')::INTERVAL)
                AND (NEW.appt_time + (NEW.appt_duration || ' minutes')::INTERVAL) > appt_time
            )
    ) THEN
        RAISE EXCEPTION 'Practitioner is already booked during this time slot';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_check_practitioner BEFORE INSERT OR UPDATE ON appointment
FOR EACH ROW EXECUTE FUNCTION check_practitioner_availability();

-- Prevent double-booking of room
CREATE OR REPLACE FUNCTION check_room_availability() RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM appointment
        WHERE room_id = NEW.room_id
            AND appt_date = NEW.appt_date
            AND appt_status NOT IN ('Cancelled', 'No-Show')
            AND appt_id != COALESCE(NEW.appt_id, 0)
            AND (
                NEW.appt_time < (appt_time + (appt_duration || ' minutes')::INTERVAL)
                AND (NEW.appt_time + (NEW.appt_duration || ' minutes')::INTERVAL) > appt_time
            )
    ) THEN
        RAISE EXCEPTION 'Room is already booked during this time slot';
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_check_room BEFORE INSERT OR UPDATE ON appointment
FOR EACH ROW EXECUTE FUNCTION check_room_availability();

CREATE TABLE schedule_appointment (
    schedule_id INT NOT NULL,
    appt_id INT NOT NULL,
    PRIMARY KEY (schedule_id, appt_id),
    FOREIGN KEY (schedule_id) REFERENCES schedule(schedule_id),
    FOREIGN KEY (appt_id) REFERENCES appointment(appt_id)
);

CREATE TABLE consultation (
    consult_id SERIAL PRIMARY KEY,
    appt_id INT NOT NULL,
    symptoms TEXT,
    diagnosis TEXT,
    advice_given TEXT,
    follow_up_required BOOLEAN NOT NULL DEFAULT FALSE,
    follow_up_notes TEXT,
    consult_date DATE NOT NULL DEFAULT CURRENT_DATE,
    FOREIGN KEY (appt_id) REFERENCES appointment(appt_id)
);

CREATE TABLE prescription (
    presc_id SERIAL PRIMARY KEY,
    consult_id INT NOT NULL,
    pat_id INT NOT NULL,
    issued_by INT NOT NULL,
    medication_name VARCHAR(100) NOT NULL,
    dosage VARCHAR(50) NOT NULL,
    quantity INT NOT NULL,
    dispensing_status dispensing_status_enum NOT NULL DEFAULT 'Pending',
    issue_date DATE NOT NULL DEFAULT CURRENT_DATE,
    notes TEXT,
    FOREIGN KEY (consult_id) REFERENCES consultation(consult_id),
    FOREIGN KEY (pat_id) REFERENCES patient(pat_id),
    FOREIGN KEY (issued_by) REFERENCES staff(staff_id)
);

CREATE TABLE invoice (
    invoice_id SERIAL PRIMARY KEY,
    pat_id INT NOT NULL,
    appt_id INT NOT NULL,
    total_amount DECIMAL(10, 2) NOT NULL,
    amount_paid DECIMAL(10, 2) NOT NULL DEFAULT 0.00,
    outstanding_balance DECIMAL(10, 2) GENERATED ALWAYS AS (total_amount - amount_paid) STORED,
    payment_status payment_status_enum NOT NULL DEFAULT 'Pending',
    payment_method payment_method_enum,
    invoice_date DATE NOT NULL DEFAULT CURRENT_DATE,
    notes TEXT,
    FOREIGN KEY (pat_id) REFERENCES patient(pat_id),
    FOREIGN KEY (appt_id) REFERENCES appointment(appt_id)
);

CREATE TABLE referral (
    referral_id SERIAL PRIMARY KEY,
    pat_id INT NOT NULL,
    referring_staff_id INT NOT NULL,
    appt_id INT,
    referral_type referral_type_enum NOT NULL,
    referral_destination VARCHAR(150) NOT NULL,
    referral_reason TEXT,
    referral_date DATE NOT NULL DEFAULT CURRENT_DATE,
    referral_outcome referral_outcome_enum NOT NULL DEFAULT 'Pending',
    referral_outcome_notes TEXT,
    FOREIGN KEY (pat_id) REFERENCES patient(pat_id),
    FOREIGN KEY (referring_staff_id) REFERENCES staff(staff_id),
    FOREIGN KEY (appt_id) REFERENCES appointment(appt_id)
);

CREATE TABLE patient_feedback (
    feedback_id SERIAL PRIMARY KEY,
    pat_id INT NOT NULL,
    appt_id INT NOT NULL,
    satisfaction_score INT CHECK (satisfaction_score BETWEEN 1 AND 5),
    comments TEXT,
    feedback_date DATE NOT NULL DEFAULT CURRENT_DATE,
    FOREIGN KEY (pat_id) REFERENCES patient(pat_id),
    FOREIGN KEY (appt_id) REFERENCES appointment(appt_id)
);

CREATE INDEX idx_address_country ON address(country_code);

-- clinic
CREATE INDEX idx_clinic_add_id ON clinic(add_id);

-- building
CREATE INDEX idx_building_clinic_id ON building(clinic_id);
CREATE INDEX idx_building_add_id ON building(add_id);

-- room
CREATE INDEX idx_room_building_id ON room(building_id);

-- department_clinic
CREATE INDEX idx_dept_clinic_dept_id   ON department_clinic(dept_id);
CREATE INDEX idx_dept_clinic_clinic_id ON department_clinic(clinic_id);

-- staff
CREATE INDEX idx_staff_dept_id      ON staff(dept_id);
CREATE INDEX idx_staff_schedule_id  ON staff(schedule_id);

-- patient
CREATE INDEX idx_patient_assigned_gp ON patient(assigned_gp);
CREATE INDEX idx_patient_add_id      ON patient(add_id);

-- appointment
CREATE INDEX idx_appt_pat_id      ON appointment(pat_id);
CREATE INDEX idx_appt_staff_id    ON appointment(staff_id);
CREATE INDEX idx_appt_room_id     ON appointment(room_id);
CREATE INDEX idx_appt_treatment_id ON appointment(treatment_id);
CREATE INDEX idx_appt_date        ON appointment(appt_date);

-- consultation
CREATE INDEX idx_consult_appt_id ON consultation(appt_id);

-- prescription
CREATE INDEX idx_presc_consult_id ON prescription(consult_id);
CREATE INDEX idx_presc_pat_id     ON prescription(pat_id);

-- invoice
CREATE INDEX idx_invoice_pat_id  ON invoice(pat_id);
CREATE INDEX idx_invoice_appt_id ON invoice(appt_id);

-- referral
CREATE INDEX idx_referral_pat_id ON referral(pat_id);
CREATE INDEX idx_referral_appt_id ON referral(appt_id);

-- MOCK DATA INSERTS

INSERT INTO country (country_code, country_name) VALUES
('GBR', 'United Kingdom'),
('IRL', 'Ireland'),
('USA', 'United States of America');

INSERT INTO address (country_code, add_line_1, add_line_2, add_city, add_postcode) VALUES
('GBR', '1 Guildhall Walk',    NULL,     'Portsmouth', 'PO1 2DD'),
('GBR', '14 Commercial Road',  'Unit 2', 'Portsmouth', 'PO1 1AL'),
('GBR', '7 Elm Grove',         NULL,     'Portsmouth', 'PO5 1JF'),
('GBR', '22 London Road',      NULL,     'Portsmouth', 'PO2 9AA'),
('GBR', '5 Fratton Road',      'Flat 3', 'Portsmouth', 'PO1 5EZ'),
('GBR', '88 Albert Road',      NULL,     'Southsea',   'PO4 0JT'),
('GBR', '3 Palmerston Road',   NULL,     'Southsea',   'PO5 3PS'),
('GBR', '19 Kings Road',       NULL,     'Southsea',   'PO5 4DN'),
('GBR', '6 Osborne Road',      'Apt 1',  'Southsea',   'PO5 3LR'),
('GBR', '42 Victoria Road',    NULL,     'Southsea',   'PO5 2BT'),
('GBR', '11 Arundel Street',   NULL,     'Portsmouth', 'PO1 1NF'),
('GBR', '77 Festing Road',     NULL,     'Southsea',   'PO4 0NQ'),
('GBR', '33 Highland Road',    NULL,     'Southsea',   'PO4 9NH'),
('GBR', '55 Clarence Road',    NULL,     'Southsea',   'PO5 2LQ'),
('GBR', '9 Marmion Road',      NULL,     'Southsea',   'PO5 2AT'),
('GBR', '66 Waverley Road',    NULL,     'Southsea',   'PO4 0EX'),
('GBR', '28 Castle Road',      NULL,     'Southsea',   'PO5 3DE'),
('GBR', '4 Jubilee Terrace',   NULL,     'Portsmouth', 'PO1 3EX'),
('GBR', '101 Goldsmith Avenue',NULL,     'Portsmouth', 'PO4 8RE'),
('GBR', '15 Milton Road',      NULL,     'Portsmouth', 'PO3 6AL'),
('GBR', '37 St Andrews Road',  NULL,     'Portsmouth', 'PO5 1EY'),
('GBR', '62 Lawrence Road',    NULL,     'Southsea',   'PO4 6JE'),
('GBR', '8 Lorne Road',        NULL,     'Southsea',   'PO4 8LT'),
('GBR', '20 Havelock Road',    NULL,     'Southsea',   'PO5 3PA'),
('GBR', '50 Granada Road',     NULL,     'Southsea',   'PO4 0RD');

INSERT INTO emergency_contact (add_id, emer_first_name, emer_mid_name, emer_last_name, emer_email, emer_phone_number) VALUES
(1,  'Margaret', NULL,    'Clarke',   'margaret.clarke@example.com',  '07700900001'),
(2,  'David',    'James', 'Patel',    'david.patel@example.com',      '07700900002'),
(3,  'Susan',    NULL,    'Hughes',   'susan.hughes@example.com',     '07700900003'),
(4,  'Robert',   'Alan',  'Foster',   'robert.foster@example.com',    '07700900004'),
(5,  'Linda',    NULL,    'Barnes',   'linda.barnes@example.com',     '07700900005'),
(6,  'Andrew',   NULL,    'Cox',      'andrew.cox@example.com',       '07700900006'),
(7,  'Patricia', NULL,    'Murphy',   'patricia.murphy@example.com',  '07700900007'),
(8,  'James',    NULL,    'Bell',     'james.bell@example.com',       '07700900008'),
(9,  'Helen',    NULL,    'Ward',     'helen.ward@example.com',       '07700900009'),
(10, 'Thomas',   NULL,    'Brooks',   'thomas.brooks@example.com',    '07700900010'),
(11, 'Karen',    NULL,    'Wood',     'karen.wood@example.com',       '07700900011'),
(12, 'Steven',   NULL,    'Russell',  'steven.russell@example.com',   '07700900012'),
(13, 'Julie',    NULL,    'Price',    'julie.price@example.com',      '07700900013'),
(14, 'Paul',     NULL,    'Sanders',  'paul.sanders@example.com',     '07700900014'),
(15, 'Donna',    NULL,    'Griffin',  'donna.griffin@example.com',    '07700900015');

INSERT INTO role (role_name, role_description) VALUES
('GP',              'General Practitioner providing primary care consultations.'),
('Physiotherapist', 'Specialist in physical rehabilitation and musculoskeletal treatments.'),
('Nurse',           'Registered nurse providing clinical support and patient care.'),
('Radiographer',    'Specialist in diagnostic imaging procedures.'),
('Receptionist',    'Administrative staff managing appointments and patient registration.');

INSERT INTO medical_flag (flag_type, flag_name, flag_description) VALUES
('Allergy',           'Penicillin Allergy',      'Allergic reaction to penicillin-based antibiotics.'),
('Allergy',           'Latex Allergy',            'Allergic reaction to latex materials.'),
('Allergy',           'Aspirin Sensitivity',      'Adverse reaction to aspirin or NSAIDs.'),
('Chronic Condition', 'Type 2 Diabetes',          'Ongoing management of Type 2 diabetes mellitus.'),
('Chronic Condition', 'Hypertension',             'Elevated blood pressure requiring ongoing monitoring.'),
('Chronic Condition', 'Asthma',                   'Chronic respiratory condition managed with inhalers.'),
('Surgical History',  'Appendectomy',             'Previous removal of the appendix.'),
('Surgical History',  'Knee Replacement',         'Previous total or partial knee replacement surgery.'),
('Other',             'Warfarin Anticoagulation', 'Patient on warfarin; extra care required before procedures.');

INSERT INTO clinic (add_id, country_code, clinic_name, clinic_status) VALUES
(1, 'GBR', 'BayView Medical Practice - Portsmouth', 'Active'),
(2, 'GBR', 'BayView Medical Practice - Southsea',   'Active');

INSERT INTO building (add_id, clinic_id, building_name) VALUES
(1, 1, 'Main Clinic Building'),
(2, 1, 'Imaging Wing'),
(6, 2, 'Southsea Clinic');

INSERT INTO department (dept_head, dept_name, dept_description) VALUES
(NULL, 'General Practice',   'Primary care consultations and general health services.'),
(NULL, 'Physiotherapy',      'Physical rehabilitation and musculoskeletal treatments.'),
(NULL, 'Diagnostic Imaging', 'X-ray, MRI, ultrasound and other imaging services.'),
(NULL, 'Administration',     'Reception, scheduling and clinic administration.');

INSERT INTO department_clinic (dept_id, clinic_id) VALUES
(1, 1),
(2, 1),
(3, 1),
(4, 1),
(1, 2),
(2, 2),
(4, 2);

INSERT INTO equipment (equip_name, equip_type, equip_description) VALUES
('Examination Table',   'Furniture',   'Padded table for patient examinations.'),
('Blood Pressure Cuff', 'Diagnostic',  'Digital sphygmomanometer for BP measurement.'),
('ECG Machine',         'Diagnostic',  '12-lead electrocardiogram machine.'),
('X-Ray Machine',       'Imaging',     'Digital X-ray unit for diagnostic imaging.'),
('Physiotherapy Bed',   'Furniture',   'Height-adjustable treatment bed.'),
('TENS Machine',        'Therapeutic', 'Transcutaneous electrical nerve stimulation unit.'),
('Autoclave',           'Sterilisation','Steam sterilisation unit for surgical instruments.');

INSERT INTO room (building_id, room_capacity, room_type) VALUES
(1, 2, 'Consultation'),
(1, 2, 'Consultation'),
(1, 2, 'Consultation'),
(1, 1, 'Office'),
(2, 1, 'Imaging'),
(2, 3, 'Physiotherapy'),
(2, 2, 'Recovery'),
(3, 2, 'Consultation'),
(3, 2, 'Consultation'),
(3, 1, 'Office');

INSERT INTO room_equipment (room_id, equip_id, equip_quantity) VALUES
(1, 1, 1),
(1, 2, 1),
(2, 1, 1),
(2, 2, 1),
(3, 1, 1),
(3, 3, 1),
(5, 4, 1),
(6, 5, 2),
(6, 6, 2),
(8, 1, 1),
(9, 1, 1);

INSERT INTO schedule (schedule_code) VALUES
('SCH-001'),
('SCH-002'),
('SCH-003'),
('SCH-004'),
('SCH-005'),
('SCH-006'),
('SCH-007'),
('SCH-008'),
('SCH-009'),
('SCH-010'),
('SCH-011'),
('SCH-012'),
('SCH-013'),
('SCH-014'),
('SCH-015');

INSERT INTO staff (dept_id, role_id, emer_id, add_id, schedule_id, staff_title, staff_first_name, staff_mid_name, staff_last_name, staff_personal_email, staff_phone_number, staff_date_of_birth, staff_qualifications, staff_gmc_number, staff_specialisation, staff_employment_start_date) VALUES
(1, ARRAY[1],    1,  11, 1,  'Dr',  'Oliver',  'James',  'Hartley',  'oliver.hartley@personal.com',  '07800100001', '1975-03-12', 'MBChB, MRCGP',              '1234567', 'General Practice',      '2018-01-15'),
(1, ARRAY[1],    2,  12, 2,  'Dr',  'Priya',   NULL,     'Sharma',   'priya.sharma@personal.com',    '07800100002', '1980-07-24', 'MBChB, MRCGP',              '2345678', 'General Practice',      '2019-03-01'),
(2, ARRAY[2],    3,  13, 3,  'Mr',  'Daniel',  NULL,     'Walsh',    'daniel.walsh@personal.com',    '07800100003', '1985-11-05', 'BSc Physiotherapy, MCSP',   NULL,      'Musculoskeletal',       '2020-06-01'),
(2, ARRAY[2],    4,  14, 4,  'Ms',  'Sophie',  NULL,     'Brennan',  'sophie.brennan@personal.com',  '07800100004', '1990-02-18', 'BSc Physiotherapy, MCSP',   NULL,      'Sports Rehabilitation', '2021-02-14'),
(3, ARRAY[4],    5,  15, 5,  'Mrs', 'Claire',  'Ann',    'Nguyen',   'claire.nguyen@personal.com',   '07800100005', '1978-09-30', 'DCR(R), FRCR',              '3456789', 'Diagnostic Imaging',    '2017-09-01'),
(1, ARRAY[1, 3], 6,  16, 6,  'Dr',  'Marcus',  NULL,     'Okafor',   'marcus.okafor@personal.com',   '07800100006', '1972-06-15', 'MBChB, FRCS',               '4567890', 'Minor Surgery',         '2016-04-01'),
(1, ARRAY[3],    7,  17, 7,  'Ms',  'Hannah',  NULL,     'Clarke',   'hannah.clarke@personal.com',   '07800100007', '1992-04-22', 'BSc Nursing, RN',           NULL,      'Practice Nursing',      '2022-01-10'),
(4, ARRAY[5],    8,  18, 8,  'Mr',  'Thomas',  NULL,     'Reed',     'thomas.reed@personal.com',     '07800100008', '1995-08-08', 'BA Healthcare Admin',       NULL,      NULL,                    '2023-05-01'),
(1, ARRAY[1],    9,  19, 9,  'Dr',  'Fatima',  'Zara',   'Ahmed',    'fatima.ahmed@personal.com',    '07800100009', '1983-12-01', 'MBChB, MRCGP',              '5678901', 'General Practice',      '2015-11-15'),
(2, ARRAY[2, 3], 10, 20, 10, 'Mrs', 'Laura',   NULL,     'Mitchell', 'laura.mitchell@personal.com',  '07800100010', '1988-05-14', 'BSc Physiotherapy, MSc',    NULL,      'Neurological Rehab',    '2019-08-01');

UPDATE department SET dept_head = ARRAY[1] WHERE dept_id = 1;
UPDATE department SET dept_head = ARRAY[3] WHERE dept_id = 2;
UPDATE department SET dept_head = ARRAY[5] WHERE dept_id = 3;
UPDATE department SET dept_head = ARRAY[8] WHERE dept_id = 4;

INSERT INTO treatment (dept_id, treatment_code, treatment_name, treatment_description, treatment_duration_mins, treatment_cost, treatment_equipment_notes) VALUES
(1, 'GP-001',    'General Consultation',           'Standard GP consultation for diagnosis and advice.',            20,  75.00,  NULL),
(1, 'GP-002',    'Extended Consultation',          'Longer GP consultation for complex or multiple issues.',        40,  120.00, NULL),
(1, 'GP-003',    'Blood Pressure Check',           'Routine blood pressure monitoring and assessment.',             15,  35.00,  'Blood Pressure Cuff required'),
(1, 'GP-004',    'ECG Recording',                  'Electrocardiogram to assess heart rhythm.',                     20,  85.00,  'ECG Machine required'),
(2, 'PHYSIO-001','Initial Physiotherapy Assessment','Full musculoskeletal assessment and treatment plan.',           60,  90.00,  'Physiotherapy Bed required'),
(2, 'PHYSIO-002','Physiotherapy Follow-Up',        'Follow-up treatment session based on existing care plan.',      45,  65.00,  'Physiotherapy Bed, TENS Machine'),
(3, 'IMG-001',   'Chest X-Ray',                    'Standard chest radiograph for respiratory assessment.',         15,  120.00, 'X-Ray Machine required'),
(3, 'IMG-002',   'Ultrasound Scan',                'Soft tissue ultrasound for abdominal or musculoskeletal imaging.',30, 180.00, NULL),
(1, 'GP-005',    'Travel Vaccination Consultation','Consultation and administration of travel vaccines.',            30,  95.00,  NULL),
(1, 'GP-006',    'Contraception Review',           'Review and management of contraception.',                       30,  110.00, NULL);

INSERT INTO patient (assigned_gp, add_id, emer_id, pat_first_name, pat_mid_name, pat_last_name, pat_email, pat_phone_number, pat_date_of_birth, pat_gender, pat_nhs_number, pat_registration_date) VALUES
(1,  3,  1,  'James',   NULL,    'Thornton',   'james.thornton@email.com',   '07900200001', '1985-04-12', 'Male',   '123 456 0001', '2024-01-10'),
(2,  4,  2,  'Aisha',   NULL,    'Rahman',     'aisha.rahman@email.com',     '07900200002', '1992-09-07', 'Female', '123 456 0002', '2024-01-15'),
(9,  5,  3,  'Connor',  NULL,    'Murphy',     'connor.murphy@email.com',    '07900200003', '1978-12-25', 'Male',   '123 456 0003', '2024-01-20'),
(1,  6,  4,  'Olivia',  'Grace', 'Bennett',    'olivia.bennett@email.com',   '07900200004', '2000-06-30', 'Female', '123 456 0004', '2024-02-01'),
(2,  7,  5,  'Ravi',    NULL,    'Patel',      'ravi.patel@email.com',       '07900200005', '1968-03-18', 'Male',   '123 456 0005', '2024-02-05'),
(9,  8,  6,  'Sarah',   NULL,    'Fitzgerald', 'sarah.fitzgerald@email.com', '07900200006', '1990-11-14', 'Female', '123 456 0006', '2024-02-10'),
(1,  9,  7,  'David',   NULL,    'Osei',       'david.osei@email.com',       '07900200007', '1975-08-02', 'Male',   '123 456 0007', '2024-02-12'),
(6,  10, 8,  'Lucy',    NULL,    'Chen',       'lucy.chen@email.com',        '07900200008', '1988-01-22', 'Female', '123 456 0008', '2024-02-18'),
(1,  11, 9,  'Michael', NULL,    'O''Brien',   'michael.obrien@email.com',   '07900200009', '1955-07-04', 'Male',   NULL,           '2024-03-01'),
(2,  12, 10, 'Zara',    NULL,    'Malik',      'zara.malik@email.com',       '07900200010', '2003-02-28', 'Female', '123 456 0010', '2024-03-05'),
(9,  13, 11, 'Patrick', NULL,    'Devlin',     'patrick.devlin@email.com',   '07900200011', '1982-10-16', 'Male',   '123 456 0011', '2024-03-08'),
(6,  14, 12, 'Nia',     NULL,    'Williams',   'nia.williams@email.com',     '07900200012', '1995-05-05', 'Female', '123 456 0012', '2024-03-12'),
(1,  15, 13, 'Hugo',    NULL,    'Laurent',    'hugo.laurent@email.com',     '07900200013', '1971-09-09', 'Male',   NULL,           '2024-03-15'),
(2,  16, 14, 'Natasha', NULL,    'Kowalski',   'natasha.kowalski@email.com', '07900200014', '1987-04-17', 'Female', '123 456 0014', '2024-03-20'),
(9,  17, 15, 'Aaron',   NULL,    'Griffiths',  'aaron.griffiths@email.com',  '07900200015', '1999-12-31', 'Male',   '123 456 0015', '2024-03-25');

INSERT INTO patient_flag (pat_id, flag_id, severity, flag_notes) VALUES
(1,  1, 'Mild',     'Rash on forearms; avoid all penicillin derivatives.'),
(2,  4, 'Moderate', 'HbA1c monitored every 3 months; on Metformin 500mg.'),
(3,  5, 'Severe',   'BP regularly exceeds 160/100; on Amlodipine.'),
(4,  6, 'Mild',     'Well-controlled with Salbutamol inhaler.'),
(5,  4, 'Moderate', 'Type 2 diabetes; also on Atorvastatin.'),
(6,  3, 'Moderate', 'Avoid NSAIDs; use paracetamol as alternative.'),
(7,  7, 'Mild',     'Appendectomy 2008; no current complications.'),
(8,  8, 'Mild',     'Right knee replacement 2020; physiotherapy ongoing.'),
(9,  9, 'Severe',   'On warfarin for AF; INR must be checked before any procedure.');

INSERT INTO appointment (pat_id, staff_id, room_id, treatment_id, appt_date, appt_time, appt_duration, appt_type, appt_status, appt_notes) VALUES
(1,  1, 1, 1,  '2025-01-06', '09:00', 20, 'Consultation',     'Completed', 'Patient presented with persistent cough.'),
(2,  2, 2, 1,  '2025-01-06', '09:30', 20, 'Consultation',     'Completed', 'Annual review for Type 2 diabetes.'),
(3,  9, 3, 2,  '2025-01-07', '10:00', 40, 'Consultation',     'Completed', 'Hypertension review and medication check.'),
(4,  3, 6, 5,  '2025-01-07', '11:00', 60, 'Physiotherapy',    'Completed', 'Initial assessment for lower back pain.'),
(5,  1, 1, 4,  '2025-01-08', '09:00', 20, 'Consultation',     'Completed', 'Routine ECG for cardiovascular review.'),
(6,  2, 2, 1,  '2025-01-08', '10:00', 20, 'Consultation',     'Completed', 'Aspirin sensitivity management.'),
(7,  6, 3, 1,  '2025-01-09', '11:00', 20, 'Consultation',     'Completed', 'Post-op follow-up after appendectomy scar check.'),
(8,  4, 6, 6,  '2025-01-09', '14:00', 45, 'Physiotherapy',    'Completed', 'Physiotherapy for knee replacement recovery.'),
(9,  1, 1, 1,  '2025-01-10', '09:00', 20, 'Consultation',     'Completed', 'INR check required before planned procedure.'),
(10, 2, 2, 1,  '2025-01-10', '10:30', 20, 'Consultation',     'Completed', 'Penicillin allergy documented.'),
(11, 9, 3, 3,  '2025-01-13', '09:00', 15, 'Consultation',     'Completed', 'Routine BP check.'),
(12, 6, 3, 1,  '2025-01-13', '10:00', 20, 'Consultation',     'Completed', 'Follow-up after knee replacement review.'),
(13, 1, 1, 1,  '2025-01-14', '09:00', 20, 'Consultation',     'Completed', 'Patient presented with skin rash.'),
(14, 2, 2, 2,  '2025-01-14', '11:00', 40, 'Consultation',     'Completed', 'Extended consultation for anxiety and sleep issues.'),
(15, 9, 3, 3,  '2025-01-15', '09:00', 15, 'Consultation',     'Completed', 'Monthly BP check.'),
(1,  9, 3, 1,  '2025-01-16', '09:00', 20, 'Consultation',     'Completed', 'Asthma review.'),
(4,  3, 6, 6,  '2025-01-16', '11:00', 45, 'Physiotherapy',    'Completed', 'Physio session 2 for lower back pain.'),
(5,  5, 5, 7,  '2025-01-17', '09:00', 15, 'Diagnostic Imaging','Completed','Chest X-ray for cardiovascular review.'),
(6,  6, 3, 1,  '2025-01-17', '10:00', 20, 'Consultation',     'Completed', 'Aspirin alternative review.'),
(7,  2, 2, 1,  '2025-01-20', '09:00', 20, 'Consultation',     'Completed', 'Follow-up scar review.'),
(2,  9, 3, 1,  '2025-02-03', '09:00', 20, 'Consultation',     'Scheduled', '3-month diabetes review.'),
(4,  3, 6, 6,  '2025-02-03', '11:00', 45, 'Physiotherapy',    'Scheduled', 'Physio follow-up for lower back pain.'),
(8,  4, 6, 6,  '2025-02-05', '14:00', 45, 'Physiotherapy',    'Scheduled', 'Ongoing knee rehabilitation.'),
(10, 2, 2, 1,  '2025-02-06', '09:30', 20, 'Consultation',     'Scheduled', 'Allergy review appointment.'),
(1,  1, 1, 1,  '2024-11-01', '09:00', 20, 'Consultation',     'No-Show',   'Patient did not attend.'),
(3,  2, 2, 1,  '2024-11-05', '10:00', 20, 'Consultation',     'Cancelled', 'Appointment cancelled by patient.'),
(2, 1, 1, 1, '2026-03-26', '09:00', 20, 'Consultation', 'Completed', 'End-of-month GP consult'),
(5, 2, 2, 2, '2026-03-26', '10:00', 40, 'Consultation', 'Completed', 'Extended consultation'),
(8, 3, 6, 5, '2026-03-27', '11:00', 60, 'Physiotherapy', 'Completed', 'Physio session'),
(6, 5, 5, 7, '2026-03-28', '14:00', 15, 'Diagnostic Imaging', 'Completed', 'Chest X-ray'),
(11, 1, 1, 3, '2026-03-29', '09:30', 15, 'Consultation', 'No-Show', 'Missed BP check'),
(12, 2, 2, 1, '2026-03-30', '11:00', 20, 'Consultation', 'Cancelled', 'Cancelled by patient'),
(1, 9, 3, 1, '2026-03-27', '09:00', 20, 'Consultation', 'Scheduled', 'Asthma review'),
(4, 3, 6, 6, '2026-03-28', '11:00', 45, 'Physiotherapy', 'Scheduled', 'Back pain physio'),
(10, 2, 2, 1, '2026-03-29', '10:30', 20, 'Consultation', 'Scheduled', 'Allergy review'),
(6, 5, 5, 7, '2026-03-30', '14:00', 15, 'Diagnostic Imaging', 'Scheduled', 'X-ray follow-up'),
(14, 1, 1, 2, '2026-04-01', '15:00', 40, 'Consultation', 'Scheduled', 'Extended consult'),
(3, 1, 1, 1, '2026-04-05', '09:00', 20, 'Consultation', 'Scheduled', 'Routine review'),
(7, 2, 2, 1, '2026-04-07', '10:00', 20, 'Consultation', 'Scheduled', 'Follow-up'),
(8, 3, 6, 6, '2026-04-10', '11:00', 45, 'Physiotherapy', 'Scheduled', 'Rehab session'),
(2, 9, 3, 3, '2026-04-12', '09:00', 15, 'Consultation', 'Scheduled', 'BP check');

INSERT INTO schedule_appointment (schedule_id, appt_id) VALUES
(1,  1),  (2,  2),  (9,  3),  (3,  4),  (1,  5),
(2,  6),  (6,  7),  (4,  8),  (1,  9),  (2,  10),
(9,  11), (6,  12), (1,  13), (2,  14), (9,  15),
(1,  16), (3,  17), (5,  18), (6,  19), (2,  20),
(1, currval('appointment_appt_id_seq') - 5),
(2, currval('appointment_appt_id_seq') - 4),
(3, currval('appointment_appt_id_seq') - 3),
(5, currval('appointment_appt_id_seq') - 2);

INSERT INTO consultation (appt_id, symptoms, diagnosis, advice_given, follow_up_required, follow_up_notes, consult_date) VALUES
(1,  'Persistent dry cough lasting 3 weeks.',          'Viral post-infectious cough.',          'Rest and fluids. Return if symptoms worsen.',             TRUE,  'Chest X-ray if cough persists.',              '2025-01-06'),
(2,  'Fatigue, increased thirst, blurred vision.',     'Type 2 diabetes - poorly controlled.',  'Increase Metformin to 1g twice daily.',                   TRUE,  '3-month HbA1c review booked.',                '2025-01-06'),
(3,  'Headaches, dizziness, BP above 160/100.',        'Hypertension - uncontrolled.',          'Increase Amlodipine to 10mg.',                            TRUE,  'Review in 4 weeks.',                          '2025-01-07'),
(4,  'Lower back pain for 6 weeks.',                   'Mechanical lower back pain.',           'Core strengthening exercises prescribed.',                TRUE,  '6-session physiotherapy plan commenced.',     '2025-01-07'),
(5,  'Routine ECG requested by GP.',                   'Normal sinus rhythm.',                  'No abnormalities detected.',                              FALSE, NULL,                                          '2025-01-08'),
(6,  'Stomach pain after taking aspirin.',             'Aspirin sensitivity confirmed.',        'Avoid all NSAIDs. Paracetamol prescribed.',               TRUE,  'Allergy flag updated.',                       '2025-01-08'),
(7,  'Scar from appendectomy; occasional discomfort.', 'Healing scar tissue - normal.',         'Scar massage technique demonstrated.',                    FALSE, NULL,                                          '2025-01-09'),
(8,  'Pain and stiffness in right knee.',              'Post-surgical rehabilitation required.','Progressive loading exercises commenced.',                TRUE,  '8-session rehabilitation plan.',              '2025-01-09'),
(9,  'Routine INR check prior to planned procedure.',  'INR within therapeutic range (2.4).',   'Warfarin dose unchanged.',                                TRUE,  'Procedure check-in with surgical team.',      '2025-01-10'),
(10, 'Query antibiotic options; penicillin allergy.',  'Documented penicillin anaphylaxis.',    'Clarithromycin prescribed as alternative.',               FALSE, NULL,                                          '2025-01-10'),
(11, 'Routine BP monitoring.',                         'BP 148/92 - elevated but improving.',   'Continue Ramipril.',                                      TRUE,  'Monthly BP check continued.',                 '2025-01-13'),
(12, 'Stiffness after physio session.',                'Normal post-rehabilitation soreness.',  'Ice and elevation advised.',                              TRUE,  'Next session in 2 weeks.',                    '2025-01-13'),
(13, 'Itchy rash on arms.',                            'Allergic contact dermatitis.',          'Hydrocortisone cream prescribed.',                        TRUE,  'Return if rash spreads.',                     '2025-01-14'),
(14, 'Difficulty sleeping, persistent anxiety.',       'Generalised anxiety disorder.',         'CBT referral arranged. Sertraline 50mg commenced.',       TRUE,  'Review in 6 weeks.',                          '2025-01-14'),
(15, 'Monthly BP check.',                              'BP 136/86 - improving trend.',          'Continue Ramipril.',                                      TRUE,  'Continue monthly monitoring.',                '2025-01-15'),
(16, 'Increased Seretide inhaler use.',                'Asthma - partially controlled.',        'Add Montelukast 10mg. Inhaler technique reviewed.',       TRUE,  'Asthma review in 6 weeks.',                   '2025-01-16'),
(17, 'Physio session 2; pain improving.',              'Good progress on rehab.',               'Continue home exercise programme.',                       TRUE,  'Session 3 in 2 weeks.',                       '2025-01-16'),
(18, 'Chest X-ray for cardiovascular review.',         'Mild bronchial thickening noted.',      'Refer to respiratory medicine if no improvement.',        TRUE,  'Respiratory referral drafted.',               '2025-01-17'),
(19, 'Follow-up for aspirin sensitivity.',             'Allergy confirmed; plan updated.',      'Latex-free protocol applied.',                            FALSE, NULL,                                          '2025-01-17'),
(20, 'Follow-up scar check.',                          'Scar fully healed.',                   'No further action required.',                             FALSE, NULL,                                          '2025-01-20');

INSERT INTO prescription (consult_id, pat_id, issued_by, medication_name, dosage, quantity, dispensing_status, issue_date, notes) VALUES
(2,  2,  2, 'Metformin',      '1g twice daily',       56,  'Dispensed', '2025-01-06', 'Increased from 500mg.'),
(3,  3,  9, 'Amlodipine',     '10mg once daily',      28,  'Dispensed', '2025-01-07', 'Increased from 5mg.'),
(6,  6,  2, 'Paracetamol',    '500mg up to 4x daily', 100, 'Dispensed', '2025-01-08', 'Replacement for aspirin.'),
(10, 10, 2, 'Clarithromycin', '500mg twice daily',    14,  'Dispensed', '2025-01-10', 'Alternative to penicillin.'),
(13, 13, 1, 'Hydrocortisone', '1% cream twice daily', 1,   'Dispensed', '2025-01-14', 'For contact dermatitis.'),
(14, 14, 2, 'Sertraline',     '50mg once daily',      28,  'Pending',   '2025-01-14', 'New prescription. Review in 6 weeks.'),
(16, 1,  9, 'Montelukast',    '10mg once daily',      28,  'Dispensed', '2025-01-16', 'Step-up therapy for asthma.'),
(6,  6,  2, 'Ibuprofen',      '400mg three times daily', 21, 'Pending', '2025-01-20', 'Short course for inflammation.');

INSERT INTO invoice (pat_id, appt_id, total_amount, amount_paid, payment_status, payment_method, invoice_date, notes) VALUES
(1,  1,  75.00,  75.00,  'Paid',           'Card',          '2025-01-06', NULL),
(2,  2,  75.00,  75.00,  'Paid',           'Card',          '2025-01-06', NULL),
(3,  3,  120.00, 120.00, 'Paid',           'Bank Transfer', '2025-01-07', NULL),
(4,  4,  90.00,  90.00,  'Paid',           'Card',          '2025-01-07', NULL),
(5,  5,  85.00,  85.00,  'Paid',           'Cash',          '2025-01-08', NULL),
(6,  6,  75.00,  75.00,  'Paid',           'Card',          '2025-01-08', NULL),
(7,  7,  75.00,  75.00,  'Paid',           'Insurance',     '2025-01-09', 'Bupa BUP-0001234.'),
(8,  8,  65.00,  65.00,  'Paid',           'Card',          '2025-01-09', NULL),
(9,  9,  75.00,  0.00,   'Pending',        NULL,            '2025-01-10', 'Invoice sent to patient.'),
(10, 10, 75.00,  75.00,  'Paid',           'Card',          '2025-01-10', NULL),
(11, 11, 35.00,  35.00,  'Paid',           'Cash',          '2025-01-13', NULL),
(12, 12, 75.00,  75.00,  'Paid',           'Card',          '2025-01-13', NULL),
(13, 13, 75.00,  75.00,  'Paid',           'Card',          '2025-01-14', NULL),
(14, 14, 120.00, 60.00,  'Partially Paid', 'Card',          '2025-01-14', 'Patient paying in two instalments.'),
(15, 15, 35.00,  35.00,  'Paid',           'Cash',          '2025-01-15', NULL),
(1,  16, 75.00,  75.00,  'Paid',           'Insurance',     '2025-01-16', 'AXA AXA-9987.'),
(4,  17, 65.00,  65.00,  'Paid',           'Card',          '2025-01-16', NULL),
(5,  18, 120.00, 120.00, 'Paid',           'Bank Transfer', '2025-01-17', NULL),
(6,  19, 75.00,  75.00,  'Paid',           'Card',          '2025-01-17', NULL),
(7,  20, 75.00,  0.00,   'Overdue',        NULL,            '2025-01-20', 'No payment received.'),
(2, currval('appointment_appt_id_seq') - 5, 75.00, 75.00, 'Paid', 'Card', '2026-03-26', NULL),
(5, currval('appointment_appt_id_seq') - 4, 120.00, 60.00, 'Partially Paid', 'Card', '2026-03-26', NULL),
(8, currval('appointment_appt_id_seq') - 3, 90.00, 90.00, 'Paid', 'Bank Transfer', '2026-03-27', NULL),
(6, currval('appointment_appt_id_seq') - 2, 120.00, 0.00, 'Pending', NULL, '2026-03-28', NULL);

INSERT INTO referral (pat_id, referring_staff_id, appt_id, referral_type, referral_destination, referral_reason, referral_date, referral_outcome) VALUES
(1,  1,  18, 'Internal',  'Diagnostic Imaging',                   'Chest X-ray ordered for persistent cough.',       '2025-01-06', 'Completed'),
(14, 2,  14, 'External',  'Talking Therapies Portsmouth',         'CBT referral for generalised anxiety disorder.',  '2025-01-14', 'Accepted'),
(5,  1,  18, 'External',  'Portsmouth Hospitals - Respiratory',   'Mild bronchial thickening on chest X-ray.',       '2025-01-17', 'Pending');

INSERT INTO patient_feedback (pat_id, appt_id, satisfaction_score, comments, feedback_date) VALUES
(1,  1,  5, 'Dr Hartley was very thorough.',                               '2025-01-07'),
(2,  2,  4, 'Short wait time and friendly staff.',                         '2025-01-07'),
(3,  3,  5, 'Very professional. Clear advice about medication change.',    '2025-01-08'),
(4,  4,  5, 'Daniel explained the exercises really well.',                 '2025-01-08'),
(6,  6,  4, 'Quick and efficient.',                                        '2025-01-09'),
(7,  7,  5, 'Reassuring appointment.',                                     '2025-01-10'),
(8,  8,  5, 'Sophie was excellent. Real progress after one session.',      '2025-01-10'),
(10, 10, 3, 'Had to wait 20 minutes past my slot.',                        '2025-01-11'),
(13, 13, 5, 'Very kind and thorough.',                                     '2025-01-15'),
(14, 14, 4, 'Difficult subject handled sensitively.',                      '2025-01-15');

-- VIEWS

--View: daily appointments schedule
CREATE VIEW daily_appointments AS
SELECT
    a.appt_date AS "Date",
    a.appt_time AS "Time",
    a.appt_duration AS "Duration (mins)",
    CONCAT(p.pat_first_name, ' ', p.pat_last_name) AS "Patient",
    CONCAT(s.staff_title, ' ', s.staff_first_name, ' ', s.staff_last_name) AS "Practitioner",
    t.treatment_name AS "Treatment",
    r.room_type AS "Room Type",
    a.appt_status AS "Status"
FROM appointment a
    JOIN patient p ON a.pat_id = p.pat_id
    JOIN staff s ON a.staff_id = s.staff_id
    JOIN treatment t ON a.treatment_id = t.treatment_id
    JOIN room r ON a.room_id = r.room_id
ORDER BY 
    a.appt_date,
    a.appt_time;

--View: outstanding invoices
CREATE VIEW outstanding_invoices AS
SELECT
    i.invoice_id AS "Invoice ID",
    CONCAT(p.pat_first_name, ' ', p.pat_last_name) AS "Patient",
    p.pat_email AS "Email",
    p.pat_phone_number AS "Phone",
    t.treatment_name AS "Treatment",
    i.total_amount AS "Total (£)",
    i.amount_paid AS "Paid (£)",
    i.outstanding_balance AS "Outstanding (£)",
    i.payment_status AS "Status",
    i.invoice_date AS "Invoice Date"
FROM invoice i
    JOIN patient p ON i.pat_id = p.pat_id
    JOIN appointment a ON i.appt_id = a.appt_id
    JOIN treatment t ON a.treatment_id = t.treatment_id
WHERE 
    i.payment_status IN ('Pending', 'Partially Paid', 'Overdue')
ORDER BY 
    i.invoice_date;

-- View: Staff directory with roles and department information
CREATE VIEW patient_profile AS
SELECT
    p.pat_id,
    CONCAT(p.pat_first_name, ' ', p.pat_last_name) AS patient_name,
    p.pat_date_of_birth,
    p.pat_phone_number,
    p.pat_email,
    STRING_AGG(DISTINCT mf.flag_name, ', ') AS medical_flags
FROM patient p
    LEFT JOIN patient_flag pf ON p.pat_id = pf.pat_id
    LEFT JOIN medical_flag mf ON pf.flag_id = mf.flag_id
GROUP BY 
    p.pat_id, p.pat_first_name, p.pat_last_name,
    p.pat_date_of_birth, p.pat_phone_number, p.pat_email;

-- View: Staff directory with roles and department information
CREATE VIEW staff_directory AS
SELECT
    s.staff_id,
    CONCAT(s.staff_title, ' ', s.staff_first_name, ' ', s.staff_last_name) AS staff_name,
    d.dept_name,
    STRING_AGG(r.role_name, ', ') AS roles,
    s.staff_work_email,
    s.staff_phone_number
FROM staff s
    JOIN department d ON s.dept_id = d.dept_id
    JOIN role r ON r.role_id = ANY(s.role_id)
GROUP BY 
    s.staff_id, s.staff_title, s.staff_first_name,
    s.staff_last_name, d.dept_name,
    s.staff_work_email, s.staff_phone_number;

-- QUERIES

-- Query 1:
-- Upcoming appointments in the next 7 days.
-- Used by reception staff to prepare patient files and send reminders.
SELECT
    a.appt_date AS "Date",
    a.appt_time AS "Time",
    CONCAT(p.pat_first_name, ' ', p.pat_last_name) AS "Patient",
    p.pat_phone_number AS "Phone",
    t.treatment_name AS "Treatment",
    CONCAT(s.staff_title, ' ', s.staff_last_name) AS "Practitioner"
FROM 
    appointment a
    JOIN patient p ON a.pat_id = p.pat_id
    JOIN treatment t ON a.treatment_id = t.treatment_id
    JOIN staff s ON a.staff_id = s.staff_id
WHERE 
    a.appt_date BETWEEN CURRENT_DATE AND CURRENT_DATE + INTERVAL '7 days'
    AND a.appt_status = 'Scheduled'
ORDER BY 
    a.appt_date, 
    a.appt_time;

-- Query 2:
-- Monthly revenue breakdown by treatment type.
-- Used by clinic management at month-end to review financial performance.
SELECT
    t.treatment_name AS "Treatment",
    COUNT(i.invoice_id) AS "Appointments",
    SUM(i.total_amount) AS "Total Billed (£)",
    SUM(i.amount_paid) AS "Received (£)",
    SUM(i.outstanding_balance) AS "Outstanding (£)",
    ROUND(AVG(i.total_amount), 2) AS "Avg Invoice (£)"
FROM 
    invoice i
    JOIN appointment a ON i.appt_id = a.appt_id
    JOIN treatment t ON a.treatment_id = t.treatment_id
WHERE 
    DATE_TRUNC('month', i.invoice_date) = DATE_TRUNC('month', CURRENT_DATE)
GROUP BY 
    t.treatment_name
ORDER BY 
    "Total Billed (£)" DESC;

-- Query 3:
-- Practitioner appointment statistics for the current month.
-- Shows total appointments, completion rate, and no-show count per practitioner.
-- Used by management for workload balancing and performance review.
SELECT
    CONCAT(s.staff_title, ' ', s.staff_first_name, ' ', s.staff_last_name) AS "Practitioner",
    STRING_AGG(DISTINCT r.role_name, ', ') AS "Role(s)",
    COUNT(a.appt_id) AS "Total Appointments",
    COUNT(CASE WHEN a.appt_status = 'Completed' THEN 1 END) AS "Completed",
    COUNT(CASE WHEN a.appt_status = 'No-Show' THEN 1 END) AS "No-Shows",
    COUNT(CASE WHEN a.appt_status = 'Cancelled' THEN 1 END) AS "Cancelled",
    ROUND(
        100.0 * COUNT(CASE WHEN a.appt_status = 'Completed' THEN 1 END)
        / NULLIF(COUNT(a.appt_id), 0),
        1
    ) AS "Completion Rate %"
FROM 
    appointment a
    JOIN staff s ON a.staff_id = s.staff_id
    JOIN role r ON r.role_id = ANY(s.role_id)
WHERE 
    DATE_TRUNC('month', a.appt_date) = DATE_TRUNC('month', CURRENT_DATE)
GROUP BY 
    s.staff_id, 
    s.staff_title, 
    s.staff_first_name, 
    s.staff_last_name
ORDER BY 
    "Total Appointments" DESC;

-- Query 4:
-- Pending prescriptions queue.
-- Used by the dispensing team to identify all prescriptions awaiting collection.
-- Includes 'Days Waiting' to prioritise longest-waiting patients.
SELECT
    CONCAT(p.pat_first_name, ' ', p.pat_last_name) AS "Patient",
    p.pat_phone_number AS "Phone",
    pr.medication_name AS "Medication",
    pr.dosage AS "Dosage",
    pr.quantity AS "Qty",
    CONCAT(s.staff_title, ' ', s.staff_last_name) AS "Prescribed By",
    pr.issue_date AS "Issued",
    CURRENT_DATE - pr.issue_date AS "Days Waiting"
FROM 
    prescription pr
    JOIN patient p ON pr.pat_id = p.pat_id
    JOIN staff s ON pr.issued_by = s.staff_id
WHERE 
    pr.dispensing_status = 'Pending'
ORDER BY 
    pr.issue_date;

-- Query 5:
-- Patient medical history summary for a named patient.
-- Shows medical flags, consultation count, prescription count,
-- and whether any follow-up is outstanding.
-- Used by GPs and nurses before consultations.
SELECT
    CONCAT(p.pat_first_name, ' ', p.pat_last_name) AS "Patient",
    p.pat_date_of_birth AS "DOB",
    p.pat_nhs_number AS "NHS No.",
    STRING_AGG(DISTINCT mf.flag_name, '; ') AS "Medical Flags",
    COUNT(DISTINCT co.consult_id) AS "Total Consultations",
    COUNT(DISTINCT pr.presc_id) AS "Total Prescriptions",
    MAX(co.consult_date) AS "Last Consultation",
    CASE
        WHEN MAX(CASE WHEN co.follow_up_required = TRUE THEN 1 ELSE 0 END) = 1
        THEN 'YES'
        ELSE 'No'
    END AS "Follow-Up Needed"
FROM 
    patient p
    LEFT JOIN patient_flag pf ON p.pat_id = pf.pat_id
    LEFT JOIN medical_flag mf ON pf.flag_id = mf.flag_id
    LEFT JOIN appointment a ON p.pat_id = a.pat_id
    LEFT JOIN consultation co ON a.appt_id = co.appt_id
    LEFT JOIN prescription pr ON co.consult_id = pr.consult_id
WHERE 
    CONCAT(p.pat_first_name, ' ', p.pat_last_name) ILIKE '%James Thornton%'
GROUP BY 
    p.pat_id, p.pat_first_name, p.pat_last_name,
    p.pat_date_of_birth, p.pat_nhs_number;

-- Query 6:
-- Average patient satisfaction score per practitioner.
-- Compares each practitioner against the clinic-wide average.
-- Uses CASE to assign a performance band.
-- Used by management for staff review.
SELECT
    CONCAT(s.staff_title, ' ', s.staff_first_name, ' ', s.staff_last_name) AS "Practitioner",
    COUNT(pf.feedback_id) AS "Reviews",
    ROUND(AVG(pf.satisfaction_score), 2) AS "Avg Score",
    ROUND((SELECT AVG(satisfaction_score) FROM patient_feedback), 2) AS "Clinic Avg",
    CASE
        WHEN AVG(pf.satisfaction_score) >= 4.5 THEN 'Excellent'
        WHEN AVG(pf.satisfaction_score) >= 3.5 THEN 'Good'
        WHEN AVG(pf.satisfaction_score) >= 2.5 THEN 'Average'
        ELSE 'Needs Review'
    END AS "Performance Band"
FROM 
    patient_feedback pf
    JOIN appointment a ON pf.appt_id = a.appt_id
    JOIN staff s ON a.staff_id = s.staff_id
GROUP BY 
    s.staff_id, s.staff_title, s.staff_first_name, s.staff_last_name
HAVING 
    COUNT(pf.feedback_id) >= 2
ORDER BY 
    "Avg Score" DESC;
