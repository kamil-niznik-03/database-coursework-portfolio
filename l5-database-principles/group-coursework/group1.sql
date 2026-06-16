CREATE DATABASE group_1;

CREATE TYPE staff_title_enum AS ENUM('Mr', 'Dr', 'Mrs', 'Ms', 'Miss');
CREATE TYPE session_type_enum AS ENUM('Lecture', 'Seminar', 'Computer Aided Teaching', 'Tutorial', 'Self Directive Studies', 'Personal Tutorial', 'Assessment', 'Workshop');
CREATE TYPE attendance_enum AS ENUM('Attended', 'Absent', 'Scheduled');
CREATE TYPE branch_expansion_enum AS ENUM('Exists', 'Planned', 'In-Progress');
CREATE TYPE assessment_enum AS ENUM('In-class-test', 'Examination', 'Coursework', 'Presentation');
CREATE TYPE student_academic_level_enum AS ENUM('L4', 'L5', 'L6', 'L7');
CREATE TYPE room_type_enum AS ENUM('Lecture Hall', 'Computer Lab', 'Classroom', 'Seminar Hall', 'Science Lab', 'Robotics Lab', 'Office');

CREATE TABLE role(
    role_id SERIAL PRIMARY KEY,
    role_name VARCHAR(50) NOT NULL,
    role_description TEXT
);

CREATE TABLE country (
    country_code CHAR(3) PRIMARY KEY,
    country_name VARCHAR(50) NOT NULL
);

CREATE TABLE address(
    add_id SERIAL PRIMARY KEY,
    country_code CHAR(3) NOT NULL,
    add_line_1 VARCHAR(50) NOT NULL,
    add_line_2 VARCHAR(50),
    add_city VARCHAR(30) NOT NULL,
    add_postcode VARCHAR(10) NOT NULL,
    FOREIGN KEY (country_code) REFERENCES country(country_code)
);

CREATE TABLE emergency_contact(
    emer_id SERIAL PRIMARY KEY,
    add_id INT NOT NULL,
    emer_first_name VARCHAR(50) NOT NULL,
    emer_mid_name VARCHAR(50),
    emer_last_name VARCHAR(50) NOT NULL,
    emer_email VARCHAR(150) NOT NULL UNIQUE,
    emer_phone_number VARCHAR(15) NOT NULL UNIQUE,
    FOREIGN KEY (add_id) REFERENCES address(add_id)
);

CREATE TABLE timetable(
    timetable_id SERIAL PRIMARY KEY,
    timetable_code VARCHAR(10) NOT NULL
);

CREATE TABLE department (
    dept_id SERIAL PRIMARY KEY,
    dept_head INT[],
    dept_name VARCHAR(100) NOT NULL,
    dept_description TEXT
);

--Create function for array integrity
CREATE OR REPLACE FUNCTION check_department_head() RETURNS TRIGGER AS $$
DECLARE sta_id INT;
BEGIN IF NEW.dept_head IS NOT NULL THEN
        FOREACH sta_id IN ARRAY NEW.dept_head LOOP 
        IF NOT EXISTS (
            SELECT 1
            FROM staff
            WHERE staff_id = sta_id
        ) THEN RAISE EXCEPTION 'Staff ID % not found',
        sta_id;
        END IF;
        
        IF EXISTS (
            SELECT 1
            FROM department
            WHERE sta_id = ANY (dept_head)
        ) THEN RAISE EXCEPTION 'Staff ID % already exists', sta_id;
        END IF;
        END LOOP;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

--The trigger for the function
CREATE TRIGGER trigger_check_department_head BEFORE
INSERT
    OR
UPDATE ON department FOR EACH ROW EXECUTE FUNCTION check_department_head();

CREATE TABLE staff(
    staff_id SERIAL PRIMARY KEY,
    dept_id INT NOT NULL,
    role_id INT[],
    emer_id INT,
    add_id INT NOT NULL,
    timetable_id INT NOT NULL,
    staff_title staff_title_enum NOT NULL,
    staff_first_name VARCHAR(50) NOT NULL,
    staff_mid_name VARCHAR(50),
    staff_last_name VARCHAR(50) NOT NULL,
    staff_academic_email VARCHAR(150),
    staff_personal_email VARCHAR(150) NOT NULL UNIQUE,
    staff_phone_number VARCHAR(15) NOT NULL UNIQUE,
    staff_date_of_birth DATE NOT NULL,
    staff_qualifications VARCHAR(150),
    FOREIGN KEY (dept_id) REFERENCES department(dept_id),
    FOREIGN KEY (emer_id) REFERENCES emergency_contact(emer_id),
    FOREIGN KEY (add_id) REFERENCES address(add_id),
    FOREIGN KEY (timetable_id) REFERENCES timetable(timetable_id)
);

--Create function for array integrity
CREATE OR REPLACE FUNCTION check_staff() RETURNS TRIGGER AS $$
DECLARE rol_id INT;
BEGIN FOREACH rol_id IN ARRAY NEW.role_id LOOP IF NOT EXISTS (
    SELECT 1
    FROM role
    WHERE role_id = rol_id
) THEN RAISE EXCEPTION 'Role ID % not found',
rol_id;
END IF;
END LOOP;
NEW.staff_academic_email := CONCAT(NEW.staff_first_name, '.', NEW.staff_last_name, '@', 'port.ac.uk');
RETURN NEW;
END;
$$ LANGUAGE plpgsql;

--The trigger for the function
CREATE TRIGGER staff_trigger BEFORE
INSERT 
    OR 
UPDATE ON staff FOR EACH ROW EXECUTE FUNCTION check_staff();

CREATE TABLE course(
    course_id SERIAL PRIMARY KEY,
    dept_id INT NOT NULL,
    course_head INT[],
    course_name VARCHAR(100) NOT NULL,
    course_description TEXT
);

--Create function for array integrity
CREATE OR REPLACE FUNCTION check_course_head() RETURNS TRIGGER AS $$
DECLARE sta_id INT;
BEGIN FOREACH sta_id IN ARRAY NEW.course_head LOOP IF NOT EXISTS (
    SELECT 1
    FROM staff
    WHERE staff_id = sta_id
) THEN RAISE EXCEPTION 'Staff ID % not found',
sta_id;
END IF;
END LOOP;
RETURN NEW;
END;
$$ LANGUAGE plpgsql;

--The trigger for the function
CREATE TRIGGER trigger_check_course_head BEFORE
INSERT
    OR
UPDATE ON course FOR EACH ROW EXECUTE FUNCTION check_course_head();

CREATE TABLE subject(
    subject_id SERIAL PRIMARY KEY,
    subject_coordinator INT[],
    subject_name VARCHAR(100) NOT NULL,
    subject_credits INT NOT NULL,
    subject_description TEXT
);

--Create function for array integrity
CREATE OR REPLACE FUNCTION check_subject_head() RETURNS TRIGGER AS $$
DECLARE sta_id INT;
BEGIN FOREACH sta_id IN ARRAY NEW.subject_coordinator LOOP IF NOT EXISTS (
    SELECT 1
    FROM staff
    WHERE staff_id = sta_id
) THEN RAISE EXCEPTION 'Staff ID % not found',
sta_id;
END IF;
END LOOP;
RETURN NEW;
END;
$$ LANGUAGE plpgsql;

--The trigger for the function
CREATE TRIGGER trigger_check_subject_head BEFORE
INSERT
    OR
UPDATE ON subject FOR EACH ROW EXECUTE FUNCTION check_subject_head();

CREATE TABLE course_subject(
   course_id INT NOT NULL,
   subject_id INT NOT NULL,
   PRIMARY KEY (course_id, subject_id),
   FOREIGN KEY (course_id) REFERENCES course(course_id),
   FOREIGN KEY (subject_id) REFERENCES subject(subject_id)
);

CREATE TABLE branch (
    branch_id SERIAL PRIMARY KEY,
    branch_head INT NOT NULL,
    country_code CHAR(3) NOT NULL,
    branch_name VARCHAR(100) NOT NULL,
    branch_expansion branch_expansion_enum NOT NULL,
    FOREIGN KEY (branch_head) REFERENCES staff(staff_id),
    FOREIGN KEY (country_code) REFERENCES country(country_code)
);

CREATE OR REPLACE FUNCTION check_branch_head() RETURNS TRIGGER AS $$
BEGIN IF NEW.branch_head IS NOT NULL THEN
        IF NOT EXISTS (
            SELECT 1
            FROM staff
            WHERE staff_id = NEW.branch_head
        ) THEN RAISE EXCEPTION 'Staff ID % not found',
        NEW.branch_head;
        END IF;

        IF EXISTS (
            SELECT 1
            FROM branch
            WHERE NEW.branch_head = branch_head
        ) THEN RAISE EXCEPTION 'Staff member % is already a Head of Branch', 
        NEW.branch_head;
        END IF;

        IF EXISTS (
            SELECT 1
            FROM department
            WHERE NEW.branch_head = ANY(dept_head)
        ) THEN RAISE EXCEPTION 'Staff member % is already a Head of Department', 
        NEW.branch_head;
        END IF;

        IF EXISTS (
            SELECT 1
            FROM course
            WHERE NEW.branch_head = ANY(course_head)
        ) THEN RAISE EXCEPTION 'Staff member % is already a Head of Course', 
        NEW.branch_head;
        END IF;

        IF EXISTS (
            SELECT 1
            FROM subject
            WHERE NEW.branch_head = ANY(subject_coordinator)
        ) THEN RAISE EXCEPTION 'Staff member % is already a Head of Subject', 
        NEW.branch_head;
        END IF;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_check_branch_head BEFORE
INSERT 
    OR 
UPDATE ON branch FOR EACH ROW EXECUTE FUNCTION check_branch_head(); 

CREATE TABLE building (
    building_id SERIAL PRIMARY KEY,
    add_id INT NOT NULL,
    branch_id INT NOT NULL,
    building_name VARCHAR(50) NOT NULL,
    FOREIGN KEY (add_id) REFERENCES address(add_id),
    FOREIGN KEY (branch_id) REFERENCES branch(branch_id)
);

CREATE TABLE room (
    room_id SERIAL PRIMARY KEY,
    building_id INT NOT NULL,
    room_capacity INT NOT NULL,
    room_type room_type_enum NOT NULL,
    FOREIGN KEY (building_id) REFERENCES building(building_id)
);

CREATE TABLE session(
    session_id SERIAL PRIMARY KEY,
    subject_id INT NOT NULL,
    room_id INT NOT NULL,
    session_type session_type_enum NOT NULL,
    session_date DATE NOT NULL,
    session_start_time TIME NOT NULL,
    session_end_time TIME NOT NULL,
    session_feedback TEXT,
    FOREIGN KEY (subject_id) REFERENCES subject(subject_id),
    FOREIGN KEY (room_id) REFERENCES room(room_id),
    CONSTRAINT valid_session_start_time CHECK (session_start_time BETWEEN '09:00:00' AND '17:00:00'),
    CONSTRAINT valid_session_end_time CHECK (session_end_time BETWEEN '10:00:00' AND '18:00:00')
);

CREATE TABLE student(
    stu_id SERIAL PRIMARY KEY,
    tutor_id INT NOT NULL,
    course_id INT NOT NULL,
    emer_id INT,
    add_id INT NOT NULL,
    timetable_id INT NOT NULL,
    stu_number VARCHAR(20) UNIQUE,
    stu_first_name VARCHAR(50) NOT NULL,
    stu_mid_name VARCHAR(50),
    stu_last_name VARCHAR(50) NOT NULL,
    stu_personal_email VARCHAR(150) NOT NULL UNIQUE,
    stu_academic_email VARCHAR(150),
    stu_phone_number VARCHAR(15) NOT NULL UNIQUE,
    stu_date_of_birth DATE NOT NULL,
    stu_enrollment_date DATE NOT NULL,
    stu_academic_level student_academic_level_enum NOT NULL,
    stu_international BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (course_id) REFERENCES course(course_id),
    FOREIGN KEY (emer_id) REFERENCES emergency_contact(emer_id),
    FOREIGN KEY (add_id) REFERENCES address(add_id),
    FOREIGN KEY (timetable_id) REFERENCES timetable(timetable_id),
    FOREIGN KEY (tutor_id) REFERENCES staff(staff_id)
);

CREATE OR REPLACE FUNCTION create_academic_email() RETURNS TRIGGER AS $$ 
BEGIN IF NEW.stu_academic_email IS NULL THEN
    NEW.stu_academic_email := CONCAT('up', NEW.stu_id, '@', 'myport.ac.uk');
END IF;
IF NEW.stu_number IS NULL THEN
    NEW.stu_number := 'up' || NEW.stu_id;
END IF;
RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_create_academic_email BEFORE
INSERT 
    OR 
UPDATE ON student FOR EACH ROW EXECUTE FUNCTION create_academic_email(); 

CREATE TABLE timetable_session(
    timetable_id INT NOT NULL,
    session_id INT NOT NULL,
    PRIMARY KEY (timetable_id, session_id),
    FOREIGN KEY (timetable_id) REFERENCES timetable(timetable_id),
    FOREIGN KEY (session_id) REFERENCES session(session_id)
);

CREATE TABLE department_branch (
    dept_id INT NOT NULL,
    branch_id INT NOT NULL,
    PRIMARY KEY (dept_id, branch_id),
    FOREIGN KEY (dept_id) REFERENCES department(dept_id),
    FOREIGN KEY (branch_id) REFERENCES branch(branch_id)
);

CREATE TABLE assessment (
    assessment_id SERIAL PRIMARY KEY,
    assessment_type assessment_enum NOT NULL,
    assessment_set_date DATE NOT NULL, 
    assessment_due_date DATE NOT NULL CHECK (assessment_due_date > assessment_set_date),
    assessment_set_time TIME NOT NULL,
    assessment_due_time TIME NOT NULL
);

CREATE TABLE submission (
    submission_id INT NOT NULL,
    stu_id INT NOT NULL,
    assessment_id INT NOT NULL,
    subject_id INT NOT NULL,
    submission_weight DECIMAL(5,2) NOT NULL CHECK (submission_grade >= 0.00 AND submission_grade <= 100.00),
    submission_grade DECIMAL(5,2) CHECK (submission_grade >= 0.00 AND submission_grade <= 100.00),
    submission_date DATE NOT NULL,
    submission_on_time BOOLEAN NOT NULL,
    PRIMARY KEY (submission_id, stu_id, subject_id),
    FOREIGN KEY (stu_id) REFERENCES student(stu_id),
    FOREIGN KEY (assessment_id) REFERENCES assessment(assessment_id),
    FOREIGN KEY (subject_id) REFERENCES subject(subject_id)
);

CREATE OR REPLACE FUNCTION insert_submission()
RETURNS void AS
$$
DECLARE
    assess_id INT;
    var_subject RECORD; 
    num_submissions INT;
    submission_id INT;
    student_record RECORD;
    base_date DATE;
    increment_day INT;
    total_weight INT;
    remaining_weight INT;
    weight INT;
    weights INT[];
    is_ontime BOOLEAN;
BEGIN
    FOR var_subject IN SELECT DISTINCT subject_id FROM subject
    LOOP
        num_submissions := 4; -- Decides between 1 to 4 submissions for each module
        total_weight := 100; -- Reset total weight for the module
        remaining_weight := total_weight;
        weights := ARRAY[]::INT[];

        -- Generate weights for each submission
        FOR i IN 1..num_submissions-1
        LOOP
            -- Assign a random weight that is a multiple of 10 and does not exceed the remaining weight
            weight := (TRUNC(RANDOM() * (remaining_weight / 20)) * 10) + 10;
            weights := array_append(weights, weight);
            remaining_weight := remaining_weight - weight;
        END LOOP;
        weights[num_submissions] := remaining_weight; -- The last submission gets the remaining weight

        FOR student_record IN SELECT s.stu_id
                               FROM student s
                               JOIN course_subject cs ON s.course_id = cs.course_id
                               WHERE cs.subject_id = var_subject.subject_id
        
        LOOP
            base_date := CURRENT_DATE + (TRUNC(RANDOM() * 10)::int); -- Stagger the start dates
            increment_day := 0; -- Initialize the day increment for each student-module pair
            
            FOR submission_id IN 1..num_submissions
            LOOP
                -- 5% chance that submission is not on time
                is_ontime := RANDOM() > 0.05;
                assess_id := FLOOR(RANDOM() * (
                                        SELECT 
                                            COUNT(assessment_id)
                                        FROM assessment
                                    ) + 1);

                -- Insert the result with the calculated weight, ontime status, and feedback
                INSERT INTO submission (submission_id, stu_id, assessment_id, subject_id, submission_weight, submission_grade, submission_date, submission_on_time) 
                VALUES (
                    submission_id,
                    student_record.stu_id, 
                    assess_id,
                    var_subject.subject_id,
                    weights[submission_id], -- Assigned weight from the weights array
                    ROUND((RANDOM() * 100)::numeric, 2), -- Random mark up to 100
                    base_date + increment_day,
                    is_ontime -- Random on-time submission
                );

                increment_day := increment_day + 3; -- Increment for the next submission_id
            END LOOP;
        END LOOP;
    END LOOP;
END;
$$
LANGUAGE plpgsql;

CREATE TABLE facility (
    facility_id SERIAL PRIMARY KEY,
    facility_name VARCHAR(50) NOT NULL,
    facility_type VARCHAR(50) NOT NULL,
    facility_description TEXT
);

CREATE TABLE room_facility (
    room_id INT NOT NULL,
    facility_id INT NOT NULL,
    facility_quantity INT NOT NULL,
    PRIMARY KEY (room_id, facility_id),
    FOREIGN KEY (room_id) REFERENCES room(room_id),
    FOREIGN KEY (facility_id) REFERENCES facility(facility_id)
);

CREATE TABLE student_session (
    student_session_id SERIAL PRIMARY KEY,
    stu_id INT NOT NULL,
    session_id INT NOT NULL,
    attendance attendance_enum NOT NULL,
    FOREIGN KEY (stu_id) REFERENCES student(stu_id),
    FOREIGN KEY (session_id) REFERENCES session(session_id)
);

INSERT INTO role (role_name, role_description) VALUES
('Professor', 'A senior academic staff member who conducts research and teaches students.'),
('Associate Professor', 'An academic staff member who conducts research and teaches students, typically with tenure.'),
('Assistant Professor', 'An academic staff member who conducts research and teaches students, typically on a tenure track.'),
('Lecturer', 'An academic staff member who primarily teaches students and may conduct research.'),
('Teaching Assistant', 'A graduate student or junior academic staff member who assists with teaching duties.');

INSERT INTO country (country_code, country_name) VALUES
('UK', 'United Kingdom'),
('USA', 'United States of America');

INSERT INTO address (country_code, add_line_1, add_line_2, add_city, add_postcode) VALUES
('USA', '123 Main St', 'Apt 4B', 'New York', '10001'),
('UK', '456 High St', NULL, 'Portsmouth', 'PO1 2AB'),
('UK', '789 Elm St', NULL, 'Portsmouth', 'PO1 3CD'),
('UK', '101 Maple St', NULL, 'Portsmouth', 'PO1 4EF'),
('UK', '202 Oak St', NULL, 'Portsmouth', 'PO1 5GH'),
('UK', '303 Pine St', NULL, 'Portsmouth', 'PO1 6IJ'),
('UK', '404 Cedar St', NULL, 'Portsmouth', 'PO1 7KL'),
('UK', '505 Birch St', NULL, 'Portsmouth', 'PO1 8MN'),
('UK', '606 Walnut St', NULL, 'Portsmouth', 'PO1 9OP'),
('UK', '707 Chestnut St', NULL, 'Portsmouth', 'PO1 1QR'),
('UK', '808 Ash St', NULL, 'Portsmouth', 'PO1 2ST'),
('UK', '909 Fir St', NULL, 'Portsmouth', 'PO1 3UV'),
('UK', '1010 Spruce St', NULL, 'Portsmouth', 'PO1 4WX'),
('UK', '1111 Redwood St', NULL, 'Portsmouth', 'PO1 5YZ'),
('UK', '1212 Cypress St', NULL, 'Portsmouth', 'PO1 6AB'),
('UK', '1313 Palm St', NULL, 'Portsmouth', 'PO1 7CD'),
('UK', '1414 Willow St', NULL, 'Portsmouth', 'PO1 8EF'),
('UK', '1515 Poplar St', NULL, 'Portsmouth', 'PO1 9GH'),
('UK', '1616 Magnolia St', NULL, 'Portsmouth', 'PO1 1IJ'),
('UK', '1717 Dogwood St', NULL, 'Portsmouth', 'PO1 2KL'),
('UK', '1818 Sycamore St', NULL, 'Portsmouth', 'PO1 3MN'),
('UK', '1919 Hickory St', NULL, 'Portsmouth', 'PO1 4OP'),
('UK', '2020 Alder St', NULL, 'Portsmouth', 'PO1 5QR'),
('UK', '2121 Beech St', NULL, 'Portsmouth', 'PO1 6ST'),
('UK', '2222 Maple St', NULL, 'Portsmouth', 'PO1 7UV'),
('UK', '2323 Elm St', NULL, 'Portsmouth', 'PO1 8WX'),
('UK', '2424 Oak St', NULL, 'Portsmouth', 'PO1 9YZ'),
('UK', '2525 Pine St', NULL, 'Portsmouth', 'PO1 1AB'),
('UK', '2626 Cedar St', NULL, 'Portsmouth', 'PO1 2CD'),
('UK', '2727 Birch St', NULL, 'Portsmouth', 'PO1 3EF'),
('UK', '2828 Walnut St', NULL, 'Portsmouth', 'PO1 4GH'),
('UK', '2929 Chestnut St', NULL, 'Portsmouth', 'PO1 5IJ'),
('UK', '3030 Ash St', NULL, 'Portsmouth', 'PO1 6KL'),
('UK', '3131 Fir St', NULL, 'Portsmouth', 'PO1 7MN'),
('UK', '3232 Spruce St', NULL, 'Portsmouth', 'PO1 8OP'),
('UK', '3333 Redwood St', NULL, 'Portsmouth', 'PO1 9QR'),
('UK', '3434 Cypress St', NULL, 'Portsmouth', 'PO1 1ST'),
('UK', '3535 Palm St', NULL, 'Portsmouth', 'PO1 2UV'),
('UK', '3636 Willow St', NULL, 'Portsmouth', 'PO1 3WX'),
('UK', '3737 Poplar St', NULL, 'Portsmouth', 'PO1 4YZ'),
('UK', '3838 Magnolia St', NULL, 'Portsmouth', 'PO1 5AB'),
('UK', '3939 Dogwood St', NULL, 'Portsmouth', 'PO1 6CD'),
('UK', '4040 Sycamore St', NULL, 'Portsmouth', 'PO1 7EF'),
('UK', '4141 Hickory St', NULL, 'Portsmouth', 'PO1 8GH'),
('UK', '4242 Alder St', NULL, 'Portsmouth', 'PO1 9IJ'),
('UK', '4343 Beech St', NULL, 'Portsmouth', 'PO1 1KL'),
('UK', '4444 Maple St', NULL, 'Portsmouth', 'PO1 2MN'),
('UK', '4545 Elm St', NULL, 'Portsmouth', 'PO1 3OP'),
('UK', '4646 Oak St', NULL, 'Portsmouth', 'PO1 4QR'),
('UK', '4747 Pine St', NULL, 'Portsmouth', 'PO1 5ST'),
('UK', '4848 Cedar St', NULL, 'Portsmouth', 'PO1 6UV'),
('UK', '4949 Birch St', NULL, 'Portsmouth', 'PO1 7WX'),
('UK', '5050 Walnut St', NULL, 'Portsmouth', 'PO1 8YZ'),
('UK', '5151 Chestnut St', NULL, 'Portsmouth', 'PO1 9AB'),
('UK', '5252 Ash St', NULL, 'Portsmouth', 'PO1 1CD'),
('UK', '5353 Fir St', NULL, 'Portsmouth', 'PO1 2EF'),
('UK', '5454 Spruce St', NULL, 'Portsmouth', 'PO1 3GH'),
('UK', '5555 Redwood St', NULL, 'Portsmouth', 'PO1 4IJ'),
('UK', '5656 Cypress St', NULL, 'Portsmouth', 'PO1 5KL'),
('UK', '5757 Palm St', NULL, 'Portsmouth', 'PO1 6MN'),
('UK', '5858 Willow St', NULL, 'Portsmouth', 'PO1 7OP'),
('UK', '5959 Poplar St', NULL, 'Portsmouth', 'PO1 8QR'),
('UK', '6060 Magnolia St', NULL, 'Portsmouth', 'PO1 9ST'),
('UK', '6161 Dogwood St', NULL, 'Portsmouth', 'PO1 1UV'),
('UK', '6262 Sycamore St', NULL, 'Portsmouth', 'PO1 2WX'),
('UK', '6363 Hickory St', NULL, 'Portsmouth', 'PO1 3YZ'),
('UK', '6464 Alder St', NULL, 'Portsmouth', 'PO1 4AB'),
('UK', '6565 Beech St', NULL, 'Portsmouth', 'PO1 5CD'),
('UK', '6666 Maple St', NULL, 'Portsmouth', 'PO1 6EF'),
('UK', '6767 Elm St', NULL, 'Portsmouth', 'PO1 7GH'),
('UK', '6868 Oak St', NULL, 'Portsmouth', 'PO1 8IJ'),
('UK', '6969 Pine St', NULL, 'Portsmouth', 'PO1 9KL'),
('UK', '7070 Cedar St', NULL, 'Portsmouth', 'PO1 1MN'),
('UK', '7171 Birch St', NULL, 'Portsmouth', 'PO1 2OP'),
('UK', '7272 Walnut St', NULL, 'Portsmouth', 'PO1 3QR'),
('UK', '7373 Chestnut St', NULL, 'Portsmouth', 'PO1 4ST'),
('UK', '7474 Ash St', NULL, 'Portsmouth', 'PO1 5UV'),
('UK', '7575 Fir St', NULL, 'Portsmouth', 'PO1 6WX'),
('UK', '7676 Spruce St', NULL, 'Portsmouth', 'PO1 7YZ'),
('UK', '7777 Redwood St', NULL, 'Portsmouth', 'PO1 8AB'),
('UK', '7878 Cypress St', NULL, 'Portsmouth', 'PO1 9CD'),
('UK', '7979 Palm St', NULL, 'Portsmouth', 'PO1 1EF'),
('UK', '8080 Willow St', NULL, 'Portsmouth', 'PO1 2GH'),
('UK', '8181 Poplar St', NULL, 'Portsmouth', 'PO1 3IJ'),
('UK', '8282 Magnolia St', NULL, 'Portsmouth', 'PO1 4KL'),
('UK', '8383 Dogwood St', NULL, 'Portsmouth', 'PO1 5MN'),
('UK', '8484 Sycamore St', NULL, 'Portsmouth', 'PO1 6OP'),
('UK', '8585 Hickory St', NULL, 'Portsmouth', 'PO1 7QR'),
('UK', '8686 Alder St', NULL, 'Portsmouth', 'PO1 8ST'),
('UK', '8787 Beech St', NULL, 'Portsmouth', 'PO1 9UV'),
('UK', '8888 Maple St', NULL, 'Portsmouth', 'PO1 1WX'),
('UK', '8989 Elm St', NULL, 'Portsmouth', 'PO1 2YZ'),
('UK', '9090 Oak St', NULL, 'Portsmouth', 'PO1 3AB'),
('UK', '9191 Pine St', NULL, 'Portsmouth', 'PO1 4CD'),
('UK', '9292 Cedar St', NULL, 'Portsmouth', 'PO1 5EF'),
('UK', '9393 Birch St', NULL, 'Portsmouth', 'PO1 6GH'),
('UK', '9494 Walnut St', NULL, 'Portsmouth', 'PO1 7IJ'),
('UK', '9595 Chestnut St', NULL, 'Portsmouth', 'PO1 8KL'),
('UK', '9696 Ash St', NULL, 'Portsmouth', 'PO1 9MN'),
('UK', '9797 Fir St', NULL, 'Portsmouth', 'PO1 1OP'),
('UK', '9898 Spruce St', NULL, 'Portsmouth', 'PO1 2QR'),
('UK', '9999 Redwood St', NULL, 'Portsmouth', 'PO1 3ST'),
('UK', '10000 Cypress St', NULL, 'Portsmouth', 'PO1 4UV'),
('UK', '10101 Palm St', NULL, 'Portsmouth', 'PO1 5WX'),
('UK', '10202 Willow St', NULL, 'Portsmouth', 'PO1 6YZ'),
('UK', '10303 Poplar St', NULL, 'Portsmouth', 'PO1 7AB'),
('UK', '10404 Magnolia St', NULL, 'Portsmouth', 'PO1 8CD'),
('UK', '10505 Dogwood St', NULL, 'Portsmouth', 'PO1 9EF'),
('UK', '10606 Sycamore St', NULL, 'Portsmouth', 'PO1 1GH'),
('UK', '10707 Hickory St', NULL, 'Portsmouth', 'PO1 2IJ'),
('UK', '10808 Alder St', NULL, 'Portsmouth', 'PO1 3KL'),
('UK', '10909 Beech St', NULL, 'Portsmouth', 'PO1 4MN'),
('UK', '11010 Maple St', NULL, 'Portsmouth', 'PO1 5OP'),
('UK', '11111 Elm St', NULL, 'Portsmouth', 'PO1 6QR'),
('UK', '11212 Oak St', NULL, 'Portsmouth', 'PO1 7ST'),
('UK', '11313 Pine St', NULL, 'Portsmouth', 'PO1 8UV'),
('UK', '11414 Cedar St', NULL, 'Portsmouth', 'PO1 9WX'),
('UK', '11515 Birch St', NULL, 'Portsmouth', 'PO1 1YZ'),
('UK', '11616 Walnut St', NULL, 'Portsmouth', 'PO1 2AB'),
('UK', '11717 Chestnut St', NULL, 'Portsmouth', 'PO1 3CD'),
('UK', '11818 Ash St', NULL, 'Portsmouth', 'PO1 4EF'),
('UK', '11919 Fir St', NULL, 'Portsmouth', 'PO1 5GH'),
('UK', '12020 Spruce St', NULL, 'Portsmouth', 'PO1 6IJ'),
('UK', '12121 Redwood St', NULL, 'Portsmouth', 'PO1 7KL'),
('UK', '12222 Cypress St', NULL, 'Portsmouth', 'PO1 8MN'),
('UK', '12323 Palm St', NULL, 'Portsmouth', 'PO1 9OP'),
('UK', '12424 Willow St', NULL, 'Portsmouth', 'PO1 1QR'),
('UK', '12525 Poplar St', NULL, 'Portsmouth', 'PO1 2ST'),
('UK', '12626 Magnolia St', NULL, 'Portsmouth', 'PO1 3UV'),
('UK', '12727 Dogwood St', NULL, 'Portsmouth', 'PO1 4WX'),
('UK', '12828 Sycamore St', NULL, 'Portsmouth', 'PO1 5YZ'),
('UK', '12929 Hickory St', NULL, 'Portsmouth', 'PO1 6AB'),
('UK', '13030 Alder St', NULL, 'Portsmouth', 'PO1 7CD'),
('UK', '13131 Beech St', NULL, 'Portsmouth', 'PO1 8EF'),
('UK', '13232 Maple St', NULL, 'Portsmouth', 'PO1 9GH'),
('UK', '13333 Elm St', NULL, 'Portsmouth', 'PO1 1IJ'),
('UK', '13434 Oak St', NULL, 'Portsmouth', 'PO1 2KL'),
('UK', '13535 Pine St', NULL, 'Portsmouth', 'PO1 3MN'),
('UK', '13636 Cedar St', NULL, 'Portsmouth', 'PO1 4OP'),
('UK', '13737 Birch St', NULL, 'Portsmouth', 'PO1 5QR'),
('UK', '13838 Walnut St', NULL, 'Portsmouth', 'PO1 6ST'),
('UK', '13939 Chestnut St', NULL, 'Portsmouth', 'PO1 7UV'),
('UK', '14040 Ash St', NULL, 'Portsmouth', 'PO1 8WX'),
('UK', '14141 Fir St', NULL, 'Portsmouth', 'PO1 9YZ'),
('UK', '14242 Spruce St', NULL, 'Portsmouth', 'PO1 1AB'),
('UK', '14343 Redwood St', NULL, 'Portsmouth', 'PO1 2CD'),
('UK', '14444 Cypress St', NULL, 'Portsmouth', 'PO1 3EF'),
('UK', '14545 Palm St', NULL, 'Portsmouth', 'PO1 4GH'),
('UK', '14646 Willow St', NULL, 'Portsmouth', 'PO1 5IJ'),
('UK', '14747 Poplar St', NULL, 'Portsmouth', 'PO1 6KL'),
('UK', '14848 Magnolia St', NULL, 'Portsmouth', 'PO1 7MN'),
('UK', '14949 Dogwood St', NULL, 'Portsmouth', 'PO1 8OP'),
('UK', '15050 Sycamore St', NULL, 'Portsmouth', 'PO1 9QR');

INSERT INTO emergency_contact (add_id, emer_first_name, emer_mid_name, emer_last_name, emer_email, emer_phone_number) VALUES
(1, 'John', 'A', 'Doe', 'john.doe@example.com', '1234567890'),
(2, 'Jane', 'B', 'Smith', 'jane.smith@example.com', '2345678901'),
(3, 'Michael', 'C', 'Johnson', 'michael.johnson@example.com', '3456789012'),
(4, 'Emily', 'D', 'Williams', 'emily.williams@example.com', '4567890123'),
(5, 'David', 'E', 'Brown', 'david.brown@example.com', '5678901234'),
(6, 'Sarah', 'F', 'Jones', 'sarah.jones@example.com', '6789012345'),
(7, 'Robert', 'G', 'Garcia', 'robert.garcia@example.com', '7890123456'),
(8, 'Linda', 'H', 'Martinez', 'linda.martinez@example.com', '8901234567'),
(9, 'James', 'I', 'Rodriguez', 'james.rodriguez@example.com', '9012345678'),
(10, 'Patricia', 'J', 'Martinez', 'patricia.martinez@example.com', '0123456789'),
(11, 'Christopher', 'K', 'Hernandez', 'christopher.hernandez@example.com', '1234567891'),
(12, 'Barbara', 'L', 'Lopez', 'barbara.lopez@example.com', '2345678902'),
(13, 'Daniel', 'M', 'Gonzalez', 'daniel.gonzalez@example.com', '3456789013'),
(14, 'Elizabeth', 'N', 'Wilson', 'elizabeth.wilson@example.com', '4567890124'),
(15, 'Matthew', 'O', 'Anderson', 'matthew.anderson@example.com', '5678901235'),
(16, 'Jennifer', 'P', 'Thomas', 'jennifer.thomas@example.com', '6789012346'),
(17, 'Anthony', 'Q', 'Taylor', 'anthony.taylor@example.com', '7890123457'),
(18, 'Susan', 'R', 'Moore', 'susan.moore@example.com', '8901234568'),
(19, 'Mark', 'S', 'Jackson', 'mark.jackson@example.com', '9012345679'),
(20, 'Jessica', 'T', 'Martin', 'jessica.martin@example.com', '0123456780'),
(21, 'Paul', 'U', 'Lee', 'paul.lee@example.com', '1234567892'),
(22, 'Karen', 'V', 'Perez', 'karen.perez@example.com', '2345678903'),
(23, 'Steven', 'W', 'Thompson', 'steven.thompson@example.com', '3456789014'),
(24, 'Nancy', 'X', 'White', 'nancy.white@example.com', '4567890125'),
(25, 'Andrew', 'Y', 'Harris', 'andrew.harris@example.com', '5678901236'),
(26, 'Donna', 'Z', 'Sanchez', 'donna.sanchez@example.com', '6789012347'),
(27, 'Joshua', 'A', 'Clark', 'joshua.clark@example.com', '7890123458'),
(28, 'Carol', 'B', 'Ramirez', 'carol.ramirez@example.com', '8901234569'),
(29, 'Kevin', 'C', 'Lewis', 'kevin.lewis@example.com', '9012345670'),
(30, 'Michelle', 'D', 'Robinson', 'michelle.robinson@example.com', '0123456781'),
(31, 'Brian', 'E', 'Walker', 'brian.walker@example.com', '1234567893'),
(32, 'Dorothy', 'F', 'Young', 'dorothy.young@example.com', '2345678904'),
(33, 'Jason', 'G', 'Allen', 'jason.allen@example.com', '3456789015'),
(34, 'Sandra', 'H', 'King', 'sandra.king@example.com', '4567890126'),
(35, 'Jeffrey', 'I', 'Wright', 'jeffrey.wright@example.com', '5678901237'),
(36, 'Ashley', 'J', 'Scott', 'ashley.scott@example.com', '6789012348'),
(37, 'Ryan', 'K', 'Torres', 'ryan.torres@example.com', '7890123459'),
(38, 'Kimberly', 'L', 'Nguyen', 'kimberly.nguyen@example.com', '8901234570'),
(39, 'Jacob', 'M', 'Hill', 'jacob.hill@example.com', '9012345671'),
(40, 'Betty', 'N', 'Flores', 'betty.flores@example.com', '0123456782'),
(41, 'Gary', 'O', 'Green', 'gary.green@example.com', '1234567894'),
(42, 'Helen', 'P', 'Adams', 'helen.adams@example.com', '2345678905'),
(43, 'Nicholas', 'Q', 'Nelson', 'nicholas.nelson@example.com', '3456789016'),
(44, 'Deborah', 'R', 'Baker', 'deborah.baker@example.com', '4567890127'),
(45, 'Eric', 'S', 'Hall', 'eric.hall@example.com', '5678901238'),
(46, 'Stephanie', 'T', 'Rivera', 'stephanie.rivera@example.com', '6789012349'),
(47, 'Jonathan', 'U', 'Campbell', 'jonathan.campbell@example.com', '7890123460'),
(48, 'Rebecca', 'V', 'Mitchell', 'rebecca.mitchell@example.com', '8901234571'),
(49, 'Larry', 'W', 'Carter', 'larry.carter@example.com', '9012345672'),
(50, 'Laura', 'X', 'Roberts', 'laura.roberts@example.com', '0123456783'),
(51, 'Scott', 'Y', 'Gomez', 'scott.gomez@example.com', '1234567895'),
(52, 'Cynthia', 'Z', 'Phillips', 'cynthia.phillips@example.com', '2345678906'),
(53, 'Frank', 'A', 'Evans', 'frank.evans@example.com', '3456789017'),
(54, 'Angela', 'B', 'Turner', 'angela.turner@example.com', '4567890128'),
(55, 'Stephen', 'C', 'Diaz', 'stephen.diaz@example.com', '5678901239'),
(56, 'Melissa', 'D', 'Parker', 'melissa.parker@example.com', '6789012350'),
(57, 'Edward', 'E', 'Cruz', 'edward.cruz@example.com', '7890123461'),
(58, 'Rebecca', 'F', 'Edwards', 'rebecca.edwards@example.com', '8901234572'),
(59, 'George', 'G', 'Collins', 'george.collins@example.com', '9012345673'),
(60, 'Mary', 'H', 'Reyes', 'mary.reyes@example.com', '0123456784'),
(61, 'Kenneth', 'I', 'Stewart', 'kenneth.stewart@example.com', '1234567896'),
(62, 'Amy', 'J', 'Morris', 'amy.morris@example.com', '2345678907'),
(63, 'Joshua', 'K', 'Morales', 'joshua.morales@example.com', '3456789018'),
(64, 'Shirley', 'L', 'Murphy', 'shirley.murphy@example.com', '4567890129'),
(65, 'Patrick', 'M', 'Cook', 'patrick.cook@example.com', '5678901240'),
(66, 'Anna', 'N', 'Rogers', 'anna.rogers@example.com', '6789012351'),
(67, 'Raymond', 'O', 'Gutierrez', 'raymond.gutierrez@example.com', '7890123462'),
(68, 'Ruth', 'P', 'Ortiz', 'ruth.ortiz@example.com', '8901234573'),
(69, 'Samuel', 'Q', 'Morgan', 'samuel.morgan@example.com', '9012345674'),
(70, 'Katherine', 'R', 'Cooper', 'katherine.cooper@example.com', '0123456785'),
(71, 'Dennis', 'S', 'Peterson', 'dennis.peterson@example.com', '1234567897'),
(72, 'Pamela', 'T', 'Bailey', 'pamela.bailey@example.com', '2345678908'),
(73, 'Jerry', 'U', 'Reed', 'jerry.reed@example.com', '3456789019'),
(74, 'Martha', 'V', 'Kelly', 'martha.kelly@example.com', '4567890130'),
(75, 'Henry', 'W', 'Howard', 'henry.howard@example.com', '5678901241'),
(76, 'Diane', 'X', 'Ramos', 'diane.ramos@example.com', '6789012352'),
(77, 'Walter', 'Y', 'Kim', 'walter.kim@example.com', '7890123463'),
(78, 'Julie', 'Z', 'Cox', 'julie.cox@example.com', '8901234574'),
(79, 'Peter', 'A', 'Ward', 'peter.ward@example.com', '9012345675'),
(80, 'Janet', 'B', 'Richardson', 'janet.richardson@example.com', '0123456786'),
(81, 'Harold', 'C', 'Watson', 'harold.watson@example.com', '1234567898'),
(82, 'Rachel', 'D', 'Brooks', 'rachel.brooks@example.com', '2345678909'),
(83, 'Douglas', 'E', 'Chavez', 'douglas.chavez@example.com', '3456789020'),
(84, 'Catherine', 'F', 'Wood', 'catherine.wood@example.com', '4567890131'),
(85, 'Adam', 'G', 'James', 'adam.james@example.com', '5678901242'),
(86, 'Frances', 'H', 'Bennett', 'frances.bennett@example.com', '6789012353'),
(87, 'Patrick', 'I', 'Gray', 'patrick.gray@example.com', '7890123464'),
(88, 'Ann', 'J', 'Mendoza', 'ann.mendoza@example.com', '8901234575'),
(89, 'Jack', 'K', 'Ruiz', 'jack.ruiz@example.com', '9012345676'),
(90, 'Diane', 'L', 'Hughes', 'diane.hughes@example.com', '0123456787'),
(91, 'Gerald', 'M', 'Price', 'gerald.price@example.com', '1234567899'),
(92, 'Alice', 'N', 'Alvarez', 'alice.alvarez@example.com', '2345678910'),
(93, 'Terry', 'O', 'Castillo', 'terry.castillo@example.com', '3456789021'),
(94, 'Cheryl', 'P', 'Sanders', 'cheryl.sanders@example.com', '4567890132'),
(95, 'Sean', 'Q', 'Patel', 'sean.patel@example.com', '5678901243'),
(96, 'Megan', 'R', 'Myers', 'megan.myers@example.com', '6789012354'),
(97, 'Arthur', 'S', 'Long', 'arthur.long@example.com', '7890123465'),
(98, 'Kathleen', 'T', 'Ross', 'kathleen.ross@example.com', '8901234576'),
(99, 'Bruce', 'U', 'Foster', 'bruce.foster@example.com', '9012345677'),
(100, 'Theresa', 'V', 'Jimenez', 'theresa.jimenez@example.com', '0123456788');

INSERT INTO timetable (timetable_code) VALUES
('TT001'),
('TT002'),
('TT003'),
('TT004'),
('TT005'),
('TT006'),
('TT007'),
('TT008'),
('TT009'),
('TT010'),
('TT011'),
('TT012'),
('TT013'),
('TT014'),
('TT015'),
('TT016'),
('TT017'),
('TT018'),
('TT019'),
('TT020');

INSERT INTO department (dept_head, dept_name, dept_description) VALUES
(NULL, 'Computer Science', 'Department of Computer Science'),
(NULL, 'Mathematics', 'Department of Mathematics'),
(NULL, 'Physics', 'Department of Physics'),
(NULL, 'Chemistry', 'Department of Chemistry'),
(NULL, 'Biology', 'Department of Biology');

INSERT INTO staff (dept_id, role_id, emer_id, add_id, timetable_id, staff_title, staff_first_name, staff_mid_name, staff_last_name, staff_personal_email, staff_phone_number, staff_date_of_birth, staff_qualifications) VALUES
(1, ARRAY[1, 4], 1, 1, 1, 'Dr', 'Alice', 'B', 'Smith', 'alice.smith@example.com', '1234567890', '1970-01-01', 'PhD in Computer Science'),
(2, ARRAY[2], 2, 2, 2, 'Mr', 'Bob', 'C', 'Johnson', 'bob.johnson@example.com', '2345678901', '1980-02-02', 'PhD in Mathematics'),
(3, ARRAY[3], 3, 3, 3, 'Mrs', 'Carol', 'D', 'Williams', 'carol.williams@example.com', '3456789012', '1990-03-03', 'PhD in Physics'),
(4, ARRAY[4], 4, 4, 4, 'Ms', 'David', 'E', 'Brown', 'david.brown@example.com', '4567890123', '1985-04-04', 'PhD in Chemistry'),
(5, ARRAY[5], 5, 5, 5, 'Miss', 'Eve', 'F', 'Jones', 'eve.jones@example.com', '5678901234', '1975-05-05', 'PhD in Biology'),
(1, ARRAY[1, 4], 6, 6, 6, 'Dr', 'Frank', 'G', 'Garcia', 'frank.garcia@example.com', '6789012345', '1965-06-06', 'PhD in Engineering'),
(2, ARRAY[2], 7, 7, 7, 'Mr', 'Grace', 'H', 'Martinez', 'grace.martinez@example.com', '7890123456', '1978-07-07', 'PhD in Economics'),
(3, ARRAY[3], 8, 8, 8, 'Mrs', 'Hank', 'I', 'Rodriguez', 'hank.rodriguez@example.com', '8901234567', '1988-08-08', 'PhD in History'),
(4, ARRAY[4], 9, 9, 9, 'Ms', 'Ivy', 'J', 'Martinez', 'ivy.martinez@example.com', '9012345678', '1998-09-09', 'PhD in Literature'),
(5, ARRAY[5], 10, 10, 10, 'Miss', 'Jack', 'K', 'Hernandez', 'jack.hernandez@example.com', '0123456789', '1983-10-10', 'PhD in Philosophy');

INSERT INTO course (dept_id, course_head, course_name, course_description) VALUES
(1, ARRAY[1], 'BSc Computer Science', 'Bachelor of Science in Computer Science'),
(2, ARRAY[2], 'BSc Mathematics', 'Bachelor of Science in Mathematics'),
(3, ARRAY[3], 'BSc Physics', 'Bachelor of Science in Physics'),
(4, ARRAY[4], 'BSc Chemistry', 'Bachelor of Science in Chemistry'),
(5, ARRAY[5], 'BSc Biology', 'Bachelor of Science in Biology');

INSERT INTO subject (subject_coordinator, subject_name, subject_credits, subject_description) VALUES
(ARRAY[1], 'Introduction to Programming', 20, 'Basic concepts of programming using Python.'),
(ARRAY[2, 4], 'Data Structures and Algorithms', 20, 'Introduction to data structures and algorithms.'),
(ARRAY[3], 'Database Systems', 20, 'Introduction to database design and SQL.'),
(ARRAY[4], 'Operating Systems', 20, 'Introduction to operating systems and their concepts.'),
(ARRAY[5], 'Computer Networks', 20, 'Introduction to computer networks and protocols.'),
(ARRAY[6], 'Software Engineering', 20, 'Introduction to software development methodologies.'),
(ARRAY[7], 'Web Development', 20, 'Introduction to web development using HTML, CSS, and JavaScript.'),
(ARRAY[8, 2], 'Artificial Intelligence', 20, 'Introduction to artificial intelligence and machine learning.'),
(ARRAY[3], 'Computer Graphics', 20, 'Introduction to computer graphics and visualization.'),
(ARRAY[8], 'Cyber Security', 20, 'Introduction to cyber security principles and practices.');

INSERT INTO course_subject (course_id, subject_id) VALUES
(1, 1),
(1, 2),
(1, 3),
(1, 4),
(1, 5),
(2, 6),
(2, 7),
(2, 8),
(2, 9),
(2, 10),
(3, 1),
(3, 2),
(3, 3),
(3, 4),
(3, 5),
(4, 6),
(4, 7),
(4, 8),
(4, 9),
(4, 10);

INSERT INTO branch (branch_head, country_code, branch_name, branch_expansion) VALUES
(9, 'USA', 'New York Branch', 'Planned'),
(10, 'UK', 'Portsmouth Branch', 'Exists');

INSERT INTO building (add_id, branch_id, building_name) VALUES
(1, 1, 'Main Building'),
(2, 2, 'Science Building'),
(3, 2, 'Arts Building');

INSERT INTO room (building_id, room_capacity, room_type) VALUES
(1, 100, 'Lecture Hall'),
(1, 50, 'Computer Lab'),
(1, 30, 'Classroom'),
(1, 40, 'Seminar Hall'),
(1, 20, 'Science Lab'),
(2, 100, 'Lecture Hall'),
(2, 50, 'Computer Lab'),
(2, 30, 'Classroom'),
(2, 40, 'Seminar Hall'),
(2, 20, 'Science Lab'),
(3, 100, 'Lecture Hall'),
(3, 50, 'Computer Lab'),
(3, 30, 'Classroom'),
(3, 40, 'Seminar Hall'),
(3, 20, 'Science Lab');

INSERT INTO session (subject_id, room_id, session_type, session_date, session_start_time, session_end_time, session_feedback) VALUES
(1, 1, 'Lecture', '2023-01-01', '09:00:00', '10:00:00', 'Introduction to the course'),
(2, 2, 'Seminar', '2023-01-02', '10:00:00', '11:00:00', 'Discussion on data structures'),
(3, 3, 'Computer Aided Teaching', '2023-01-03', '11:00:00', '12:00:00', 'Hands-on SQL practice'),
(4, 4, 'Tutorial', '2023-01-04', '12:00:00', '13:00:00', 'Operating systems concepts'),
(5, 5, 'Self Directive Studies', '2023-01-05', '13:00:00', '14:00:00', 'Networking principles'),
(6, 6, 'Personal Tutorial', '2023-01-06', '14:00:00', '15:00:00', 'Software engineering methodologies'),
(7, 7, 'Assessment', '2023-01-07', '15:00:00', '16:00:00', 'Web development project'),
(8, 8, 'Workshop', '2023-01-08', '16:00:00', '17:00:00', 'AI and machine learning'),
(9, 9, 'Lecture', '2023-01-09', '09:00:00', '10:00:00', 'Computer graphics basics'),
(10, 10, 'Seminar', '2023-01-10', '10:00:00', '11:00:00', 'Cyber security fundamentals'),
(1, 11, 'Computer Aided Teaching', '2023-01-11', '11:00:00', '12:00:00', 'Advanced Python programming'),
(2, 12, 'Tutorial', '2023-01-12', '12:00:00', '13:00:00', 'Algorithm analysis'),
(3, 13, 'Self Directive Studies', '2023-01-13', '13:00:00', '14:00:00', 'Database optimization'),
(4, 14, 'Personal Tutorial', '2023-01-14', '14:00:00', '15:00:00', 'Kernel development'),
(5, 15, 'Assessment', '2023-01-15', '15:00:00', '16:00:00', 'Network security assessment'),
(6, 1, 'Workshop', '2023-01-16', '16:00:00', '17:00:00', 'Agile development workshop'),
(7, 2, 'Lecture', '2023-01-17', '09:00:00', '10:00:00', 'HTML and CSS basics'),
(8, 3, 'Seminar', '2023-01-18', '10:00:00', '11:00:00', 'Machine learning algorithms'),
(9, 4, 'Computer Aided Teaching', '2023-01-19', '11:00:00', '12:00:00', '3D rendering techniques'),
(10, 5, 'Tutorial', '2023-01-20', '12:00:00', '13:00:00', 'Ethical hacking'),
(1, 6, 'Self Directive Studies', '2023-01-21', '13:00:00', '14:00:00', 'Advanced programming concepts'),
(2, 7, 'Personal Tutorial', '2023-01-22', '14:00:00', '15:00:00', 'Data structure implementation'),
(3, 8, 'Assessment', '2023-01-23', '15:00:00', '16:00:00', 'SQL database project'),
(4, 9, 'Workshop', '2023-01-24', '16:00:00', '17:00:00', 'Operating system installation'),
(5, 10, 'Lecture', '2023-01-25', '09:00:00', '10:00:00', 'Network protocols'),
(6, 11, 'Seminar', '2023-01-26', '10:00:00', '11:00:00', 'Software development lifecycle'),
(7, 12, 'Computer Aided Teaching', '2023-01-27', '11:00:00', '12:00:00', 'JavaScript programming'),
(8, 13, 'Tutorial', '2023-01-28', '12:00:00', '13:00:00', 'AI project discussion'),
(9, 14, 'Self Directive Studies', '2023-01-29', '13:00:00', '14:00:00', 'Graphics programming'),
(10, 15, 'Personal Tutorial', '2023-01-30', '14:00:00', '15:00:00', 'Cyber security practices'),
(1, 1, 'Assessment', '2023-01-31', '15:00:00', '16:00:00', 'Python final project'),
(2, 2, 'Workshop', '2023-02-01', '16:00:00', '17:00:00', 'Algorithm workshop'),
(3, 3, 'Lecture', '2023-02-02', '09:00:00', '10:00:00', 'Database management'),
(4, 4, 'Seminar', '2023-02-03', '10:00:00', '11:00:00', 'Operating system security'),
(5, 5, 'Computer Aided Teaching', '2023-02-04', '11:00:00', '12:00:00', 'Network configuration'),
(6, 6, 'Tutorial', '2023-02-05', '12:00:00', '13:00:00', 'Software testing'),
(7, 7, 'Self Directive Studies', '2023-02-06', '13:00:00', '14:00:00', 'Web development project'),
(8, 8, 'Personal Tutorial', '2023-02-07', '14:00:00', '15:00:00', 'AI research paper'),
(9, 9, 'Assessment', '2023-02-08', '15:00:00', '16:00:00', 'Graphics project'),
(10, 10, 'Workshop', '2023-02-09', '16:00:00', '17:00:00', 'Cyber security workshop'),
(1, 11, 'Lecture', '2023-02-10', '09:00:00', '10:00:00', 'Advanced Python techniques'),
(2, 12, 'Seminar', '2023-02-11', '10:00:00', '11:00:00', 'Algorithm optimization'),
(3, 13, 'Computer Aided Teaching', '2023-02-12', '11:00:00', '12:00:00', 'SQL advanced queries'),
(4, 14, 'Tutorial', '2023-02-13', '12:00:00', '13:00:00', 'Operating system development'),
(5, 15, 'Self Directive Studies', '2023-02-14', '13:00:00', '14:00:00', 'Network security practices'),
(6, 1, 'Personal Tutorial', '2023-02-15', '14:00:00', '15:00:00', 'Agile development techniques'),
(7, 2, 'Assessment', '2023-02-16', '15:00:00', '16:00:00', 'Web development final project'),
(8, 3, 'Workshop', '2023-02-17', '16:00:00', '17:00:00', 'Machine learning workshop'),
(9, 4, 'Lecture', '2023-02-18', '09:00:00', '10:00:00', 'Graphics rendering techniques'),
(10, 5, 'Seminar', '2023-02-19', '10:00:00', '11:00:00', 'Cyber security strategies'),
(1, 6, 'Computer Aided Teaching', '2023-02-20', '11:00:00', '12:00:00', 'Python data analysis'),
(2, 7, 'Tutorial', '2023-02-21', '12:00:00', '13:00:00', 'Algorithm design'),
(3, 8, 'Self Directive Studies', '2023-02-22', '13:00:00', '14:00:00', 'Database security'),
(4, 9, 'Personal Tutorial', '2023-02-23', '14:00:00', '15:00:00', 'Operating system architecture'),
(5, 10, 'Assessment', '2023-02-24', '15:00:00', '16:00:00', 'Network project'),
(6, 11, 'Workshop', '2023-02-25', '16:00:00', '17:00:00', 'Software engineering workshop'),
(7, 12, 'Lecture', '2023-02-26', '09:00:00', '10:00:00', 'HTML and CSS advanced techniques'),
(8, 13, 'Seminar', '2023-02-27', '10:00:00', '11:00:00', 'AI algorithms'),
(9, 14, 'Computer Aided Teaching', '2023-02-28', '11:00:00', '12:00:00', 'Graphics programming advanced'),
(10, 15, 'Tutorial', '2023-03-01', '12:00:00', '13:00:00', 'Cyber security advanced practices'),
(1, 1, 'Self Directive Studies', '2023-03-02', '13:00:00', '14:00:00', 'Advanced programming techniques'),
(2, 2, 'Personal Tutorial', '2023-03-03', '14:00:00', '15:00:00', 'Data structure optimization'),
(3, 3, 'Assessment', '2023-03-04', '15:00:00', '16:00:00', 'SQL final project'),
(4, 4, 'Workshop', '2023-03-05', '16:00:00', '17:00:00', 'Operating system workshop'),
(5, 5, 'Lecture', '2023-03-06', '09:00:00', '10:00:00', 'Network protocols advanced'),
(6, 6, 'Seminar', '2023-03-07', '10:00:00', '11:00:00', 'Software development advanced'),
(7, 7, 'Computer Aided Teaching', '2023-03-08', '11:00:00', '12:00:00', 'JavaScript advanced programming'),
(8, 8, 'Tutorial', '2023-03-09', '12:00:00', '13:00:00', 'AI project advanced'),
(9, 9, 'Self Directive Studies', '2023-03-10', '13:00:00', '14:00:00', 'Graphics programming advanced'),
(10, 10, 'Personal Tutorial', '2023-03-11', '14:00:00', '15:00:00', 'Cyber security advanced practices'),
(1, 11, 'Assessment', '2023-03-12', '15:00:00', '16:00:00', 'Python final project advanced'),
(2, 12, 'Workshop', '2023-03-13', '16:00:00', '17:00:00', 'Algorithm workshop advanced'),
(3, 13, 'Lecture', '2023-03-14', '09:00:00', '10:00:00', 'Database management advanced'),
(4, 14, 'Seminar', '2023-03-15', '10:00:00', '11:00:00', 'Operating system security advanced'),
(5, 15, 'Computer Aided Teaching', '2023-03-16', '11:00:00', '12:00:00', 'Network configuration advanced'),
(6, 1, 'Tutorial', '2023-03-17', '12:00:00', '13:00:00', 'Software testing advanced'),
(7, 2, 'Self Directive Studies', '2023-03-18', '13:00:00', '14:00:00', 'Web development project advanced'),
(8, 3, 'Personal Tutorial', '2023-03-19', '14:00:00', '15:00:00', 'AI research paper advanced'),
(9, 4, 'Assessment', '2023-03-20', '15:00:00', '16:00:00', 'Graphics project advanced'),
(10, 5, 'Workshop', '2023-03-21', '16:00:00', '17:00:00', 'Cyber security workshop advanced'),
(1, 1, 'Lecture', '2023-03-22', '09:00:00', '10:00:00', 'Advanced course introduction'),
(2, 2, 'Seminar', '2023-03-23', '10:00:00', '11:00:00', 'Advanced data structures discussion'),
(3, 3, 'Computer Aided Teaching', '2023-03-24', '11:00:00', '12:00:00', 'Advanced SQL practice'),
(4, 4, 'Tutorial', '2023-03-25', '12:00:00', '13:00:00', 'Advanced OS concepts'),
(5, 5, 'Self Directive Studies', '2023-03-26', '13:00:00', '14:00:00', 'Advanced networking principles'),
(6, 6, 'Personal Tutorial', '2023-03-27', '14:00:00', '15:00:00', 'Advanced software engineering methodologies'),
(7, 7, 'Assessment', '2023-03-28', '15:00:00', '16:00:00', 'Advanced web development project'),
(8, 8, 'Workshop', '2023-03-29', '16:00:00', '17:00:00', 'Advanced AI and machine learning'),
(9, 9, 'Lecture', '2023-03-30', '09:00:00', '10:00:00', 'Advanced computer graphics basics'),
(10, 10, 'Seminar', '2023-03-31', '10:00:00', '11:00:00', 'Advanced cyber security fundamentals'),
(1, 11, 'Computer Aided Teaching', '2023-04-01', '11:00:00', '12:00:00', 'Advanced Python programming'),
(2, 12, 'Tutorial', '2023-04-02', '12:00:00', '13:00:00', 'Advanced algorithm analysis'),
(3, 13, 'Self Directive Studies', '2023-04-03', '13:00:00', '14:00:00', 'Advanced database optimization'),
(4, 14, 'Personal Tutorial', '2023-04-04', '14:00:00', '15:00:00', 'Advanced kernel development'),
(5, 15, 'Assessment', '2023-04-05', '15:00:00', '16:00:00', 'Advanced network security assessment'),
(6, 1, 'Workshop', '2023-04-06', '16:00:00', '17:00:00', 'Advanced agile development workshop'),
(7, 2, 'Lecture', '2023-04-07', '09:00:00', '10:00:00', 'Advanced HTML and CSS basics'),
(8, 3, 'Seminar', '2023-04-08', '10:00:00', '11:00:00', 'Advanced machine learning algorithms'),
(9, 4, 'Computer Aided Teaching', '2023-04-09', '11:00:00', '12:00:00', 'Advanced 3D rendering techniques'),
(10, 5, 'Tutorial', '2023-04-10', '12:00:00', '13:00:00', 'Advanced ethical hacking'),
(1, 6, 'Self Directive Studies', '2023-04-11', '13:00:00', '14:00:00', 'Advanced programming concepts'),
(2, 7, 'Personal Tutorial', '2023-04-12', '14:00:00', '15:00:00', 'Advanced data structure implementation'),
(3, 8, 'Assessment', '2023-04-13', '15:00:00', '16:00:00', 'Advanced SQL database project'),
(4, 9, 'Workshop', '2023-04-14', '16:00:00', '17:00:00', 'Advanced OS installation'),
(5, 10, 'Lecture', '2023-04-15', '09:00:00', '10:00:00', 'Advanced network protocols'),
(6, 11, 'Seminar', '2023-04-16', '10:00:00', '11:00:00', 'Advanced software development lifecycle'),
(7, 12, 'Computer Aided Teaching', '2023-04-17', '11:00:00', '12:00:00', 'Advanced JavaScript programming'),
(8, 13, 'Tutorial', '2023-04-18', '12:00:00', '13:00:00', 'Advanced AI project discussion'),
(9, 14, 'Self Directive Studies', '2023-04-19', '13:00:00', '14:00:00', 'Advanced graphics programming'),
(10, 15, 'Personal Tutorial', '2023-04-20', '14:00:00', '15:00:00', 'Advanced cyber security practices'),
(1, 1, 'Assessment', '2023-04-21', '15:00:00', '16:00:00', 'Advanced Python final project'),
(2, 2, 'Workshop', '2023-04-22', '16:00:00', '17:00:00', 'Advanced algorithm workshop'),
(3, 3, 'Lecture', '2023-04-23', '09:00:00', '10:00:00', 'Advanced database management'),
(4, 4, 'Seminar', '2023-04-24', '10:00:00', '11:00:00', 'Advanced OS security'),
(5, 5, 'Computer Aided Teaching', '2023-04-25', '11:00:00', '12:00:00', 'Advanced network configuration'),
(6, 6, 'Tutorial', '2023-04-26', '12:00:00', '13:00:00', 'Advanced software testing'),
(7, 7, 'Self Directive Studies', '2023-04-27', '13:00:00', '14:00:00', 'Advanced web development project'),
(8, 8, 'Personal Tutorial', '2023-04-28', '14:00:00', '15:00:00', 'Advanced AI research paper'),
(9, 9, 'Assessment', '2023-04-29', '15:00:00', '16:00:00', 'Advanced graphics project'),
(10, 10, 'Workshop', '2023-04-30', '16:00:00', '17:00:00', 'Advanced cyber security workshop'),
(1, 11, 'Lecture', '2023-05-01', '09:00:00', '10:00:00', 'Advanced Python techniques'),
(2, 12, 'Seminar', '2023-05-02', '10:00:00', '11:00:00', 'Advanced algorithm optimization'),
(3, 13, 'Computer Aided Teaching', '2023-05-03', '11:00:00', '12:00:00', 'Advanced SQL queries'),
(4, 14, 'Tutorial', '2023-05-04', '12:00:00', '13:00:00', 'Advanced OS development'),
(5, 15, 'Self Directive Studies', '2023-05-05', '13:00:00', '14:00:00', 'Advanced network security practices'),
(6, 1, 'Personal Tutorial', '2023-05-06', '14:00:00', '15:00:00', 'Advanced agile development techniques'),
(7, 2, 'Assessment', '2023-05-07', '15:00:00', '16:00:00', 'Advanced web development final project'),
(8, 3, 'Workshop', '2023-05-08', '16:00:00', '17:00:00', 'Advanced machine learning workshop'),
(9, 4, 'Lecture', '2023-05-09', '09:00:00', '10:00:00', 'Advanced graphics rendering techniques'),
(10, 5, 'Seminar', '2023-05-10', '10:00:00', '11:00:00', 'Advanced cyber security strategies'),
(1, 6, 'Computer Aided Teaching', '2023-05-11', '11:00:00', '12:00:00', 'Advanced Python data analysis'),
(2, 7, 'Tutorial', '2023-05-12', '12:00:00', '13:00:00', 'Advanced algorithm design'),
(3, 8, 'Self Directive Studies', '2023-05-13', '13:00:00', '14:00:00', 'Advanced database security'),
(4, 9, 'Personal Tutorial', '2023-05-14', '14:00:00', '15:00:00', 'Advanced OS architecture'),
(5, 10, 'Assessment', '2023-05-15', '15:00:00', '16:00:00', 'Advanced network project'),
(6, 11, 'Workshop', '2023-05-16', '16:00:00', '17:00:00', 'Advanced software engineering workshop'),
(7, 12, 'Lecture', '2023-05-17', '09:00:00', '10:00:00', 'Advanced HTML and CSS techniques'),
(8, 13, 'Seminar', '2023-05-18', '10:00:00', '11:00:00', 'Advanced AI algorithms'),
(9, 14, 'Computer Aided Teaching', '2023-05-19', '11:00:00', '12:00:00', 'Advanced graphics programming'),
(10, 15, 'Tutorial', '2023-05-20', '12:00:00', '13:00:00', 'Advanced cyber security practices'),
(1, 1, 'Self Directive Studies', '2023-05-21', '13:00:00', '14:00:00', 'Advanced programming techniques'),
(2, 2, 'Personal Tutorial', '2023-05-22', '14:00:00', '15:00:00', 'Advanced data structure optimization'),
(3, 3, 'Assessment', '2023-05-23', '15:00:00', '16:00:00', 'Advanced SQL final project'),
(4, 4, 'Workshop', '2023-05-24', '16:00:00', '17:00:00', 'Advanced OS workshop'),
(5, 5, 'Lecture', '2023-05-25', '09:00:00', '10:00:00', 'Advanced network protocols'),
(6, 6, 'Seminar', '2023-05-26', '10:00:00', '11:00:00', 'Advanced software development'),
(7, 7, 'Computer Aided Teaching', '2023-05-27', '11:00:00', '12:00:00', 'Advanced JavaScript programming'),
(8, 8, 'Tutorial', '2023-05-28', '12:00:00', '13:00:00', 'Advanced AI project'),
(9, 9, 'Self Directive Studies', '2023-05-29', '13:00:00', '14:00:00', 'Advanced graphics programming'),
(10, 10, 'Personal Tutorial', '2023-05-30', '14:00:00', '15:00:00', 'Advanced cyber security practices'),
(1, 11, 'Assessment', '2023-05-31', '15:00:00', '16:00:00', 'Advanced Python final project'),
(2, 12, 'Workshop', '2023-06-01', '16:00:00', '17:00:00', 'Advanced algorithm workshop'),
(3, 13, 'Lecture', '2023-06-02', '09:00:00', '10:00:00', 'Advanced database management'),
(4, 14, 'Seminar', '2023-06-03', '10:00:00', '11:00:00', 'Advanced OS security'),
(5, 15, 'Computer Aided Teaching', '2023-06-04', '11:00:00', '12:00:00', 'Advanced network configuration'),
(6, 1, 'Tutorial', '2023-06-05', '12:00:00', '13:00:00', 'Advanced software testing'),
(7, 2, 'Self Directive Studies', '2023-06-06', '13:00:00', '14:00:00', 'Advanced web development project'),
(8, 3, 'Personal Tutorial', '2023-06-07', '14:00:00', '15:00:00', 'Advanced AI research paper'),
(9, 4, 'Assessment', '2023-06-08', '15:00:00', '16:00:00', 'Advanced graphics project'),
(10, 5, 'Workshop', '2023-06-09', '16:00:00', '17:00:00', 'Advanced cyber security workshop'),
(1, 6, 'Lecture', '2023-06-10', '09:00:00', '10:00:00', 'Advanced Python techniques'),
(2, 7, 'Seminar', '2023-06-11', '10:00:00', '11:00:00', 'Advanced algorithm optimization'),
(3, 8, 'Computer Aided Teaching', '2023-06-12', '11:00:00', '12:00:00', 'Advanced SQL queries'),
(4, 9, 'Tutorial', '2023-06-13', '12:00:00', '13:00:00', 'Advanced OS development'),
(5, 10, 'Self Directive Studies', '2023-06-14', '13:00:00', '14:00:00', 'Advanced network security practices'),
(6, 11, 'Personal Tutorial', '2023-06-15', '14:00:00', '15:00:00', 'Advanced agile development techniques'),
(7, 12, 'Assessment', '2023-06-16', '15:00:00', '16:00:00', 'Advanced web development final project'),
(8, 13, 'Workshop', '2023-06-17', '16:00:00', '17:00:00', 'Advanced machine learning workshop'),
(9, 14, 'Lecture', '2023-06-18', '09:00:00', '10:00:00', 'Advanced graphics rendering techniques'),
(10, 15, 'Seminar', '2023-06-19', '10:00:00', '11:00:00', 'Advanced cyber security strategies'),
(1, 1, 'Computer Aided Teaching', '2023-06-20', '11:00:00', '12:00:00', 'Advanced Python data analysis'),
(2, 2, 'Tutorial', '2023-06-21', '12:00:00', '13:00:00', 'Advanced algorithm design'),
(3, 3, 'Self Directive Studies', '2023-06-22', '13:00:00', '14:00:00', 'Advanced database security'),
(4, 4, 'Personal Tutorial', '2023-06-23', '14:00:00', '15:00:00', 'Advanced OS architecture'),
(5, 5, 'Assessment', '2023-06-24', '15:00:00', '16:00:00', 'Advanced network project'),
(6, 6, 'Workshop', '2023-06-25', '16:00:00', '17:00:00', 'Advanced software engineering workshop'),
(7, 7, 'Lecture', '2023-06-26', '09:00:00', '10:00:00', 'Advanced HTML and CSS techniques'),
(8, 8, 'Seminar', '2023-06-27', '10:00:00', '11:00:00', 'Advanced AI algorithms'),
(9, 9, 'Computer Aided Teaching', '2023-06-28', '11:00:00', '12:00:00', 'Advanced graphics programming'),
(10, 10, 'Tutorial', '2023-06-29', '12:00:00', '13:00:00', 'Advanced cyber security practices'),
(1, 11, 'Self Directive Studies', '2023-06-30', '13:00:00', '14:00:00', 'Advanced programming techniques');

INSERT INTO student (tutor_id, course_id, emer_id, add_id, timetable_id, stu_first_name, stu_mid_name, stu_last_name, stu_personal_email, stu_phone_number, stu_date_of_birth, stu_enrollment_date, stu_academic_level, stu_international) VALUES 
(1, 2, 6, 15, 12, 'John', NULL, 'Doe', 'johndoe@example.com', '1234567890', '2000-05-15', '2018-05-15', 'L4', FALSE),
(1, 3, 9, 22, 10, 'Jane', 'Ann', 'Smith', 'janesmith@example.com', '2345678901', '1998-09-25', '2016-09-25', 'L5', TRUE),
(1, 5, NULL, 18, 8, 'Michael', 'Joseph', 'Brown', 'michaelbrown@example.com', '3456789012', '1999-12-12', '2017-12-12', 'L6', FALSE),
(1, 1, 14, 5, 4, 'Emily', NULL, 'Davis', 'emilydavis@example.com', '4567890123', '2001-03-08', '2019-03-08', 'L4', TRUE),
(1, 4, 8, 30, 14, 'Chris', NULL, 'Wilson', 'chriswilson@example.com', '5678901234', '1997-07-20', '2015-07-20', 'L4', FALSE),
(1, 5, 12, 25, 11, 'Laura', 'Marie', 'Garcia', 'lauragarcia@example.com', '6789012345', '2000-01-15', '2018-01-15', 'L5', FALSE),
(1, 5, NULL, 10, 3, 'Peter', 'Edward', 'Martinez', 'petermartinez@example.com', '7890123456', '1996-11-02', '2014-11-02', 'L6', TRUE),
(1, 3, 5, 7, 7, 'Sarah', 'Elizabeth', 'Taylor', 'sarahtaylor@example.com', '8901234567', '1998-02-18', '2016-02-18', 'L7', FALSE),
(1, 4, 2, 17, 5, 'Andrew', NULL, 'Harris', 'andrewharris@example.com', '9012345678', '2001-06-25', '2019-06-25', 'L4', FALSE),
(1, 3, 7, 21, 6, 'Anna', 'Christine', 'Clark', 'annaclark@example.com', '0123456789', '1997-05-05', '2015-05-05', 'L5', TRUE),
(1, 2, 11, 19, 9, 'Daniel', 'William', 'Lewis', 'danielllewis@example.com', '1123456789', '2000-08-08', '2018-08-08', 'L6', FALSE),
(1, 4, NULL, 12, 1, 'Sophia', 'Rose', 'Walker', 'sophiawalker@example.com', '2234567890', '1999-03-13', '2017-03-13', 'L7', FALSE),
(1, 4, 4, 13, 8, 'David', NULL, 'Hall', 'davidhall@example.com', '3345678901', '1998-12-03', '2016-12-03', 'L4', TRUE),
(2, 1, 15, 14, 10, 'Isabella', 'Grace', 'Allen', 'isabellaallen@example.com', '4456789012', '1997-10-30', '2015-10-30', 'L5', TRUE),
(2, 5, 10, 26, 13, 'James', 'Anthony', 'Young', 'jamesyoung@example.com', '5567890123', '1996-08-21', '2014-08-21', 'L6', FALSE),
(2, 5, NULL, 9, 2, 'Olivia', 'May', 'King', 'oliviaking@example.com', '6678901234', '2001-04-16', '2019-04-16', 'L7', FALSE),
(2, 5, 3, 11, 15, 'Alexander', 'Lee', 'Scott', 'alexanderscott@example.com', '7789012345', '2000-02-25', '2018-02-25', 'L4', TRUE),
(2, 4, 13, 23, 7, 'Charlotte', 'Ivy', 'Green', 'charlottegreen@example.com', '8890123456', '1997-09-12', '2015-09-12', 'L5', TRUE),
(2, 3, NULL, 27, 11, 'Benjamin', NULL, 'Adams', 'benjaminadams@example.com', '9901234567', '1998-01-19', '2016-01-19', 'L6', FALSE),
(2, 2, 18, 14, 3, 'Liam', NULL, 'Baker', 'liambaker@example.com', '1230987654', '1999-06-20', '2017-06-20', 'L7', TRUE),
(2, 3, 3, 19, 9, 'Brianna', 'Jennifer', 'Duran', 'gmoore@yahoo.com', '476-764-1423x99', '1997-09-06', '2017-09-01', 'L7', False),
(2, 2, 13, 30, 8, 'Willie', 'Marc', 'Fox', 'kristinesolis@hotmail.com', '620-890-6154x55', '1997-03-21', '2017-03-16', 'L4', True),
(2, 1, 4, 49, 14, 'Mark', NULL, 'Kirby', 'samantha09@gmail.com', '2265591423', '2004-06-30', '2023-06-26', 'L6', False),
(2, 1, 18, 14, 12, 'Katherine', 'Michael', 'Bush', 'jillzimmerman@hotmail.com', '(577)732-9266', '1999-11-07', '2019-11-02', 'L7', True),
(2, 1, 19, 5, 6, 'Christian', NULL, 'Hahn', 'vhall@shelton.biz', '(692)582-2574x1', '1999-04-19', '2021-04-13', 'L4', False),
(2, 5, 14, 39, 3, 'Diamond', 'Donna', 'Jones', 'tiffany87@gmail.com', '001-393-477-061', '1999-03-30', '2021-03-24', 'L5', True),
(2, 3, 9, 28, 5, 'Brittany', NULL, 'Davis', 'ralph00@hotmail.com', '001-255-537-562', '1999-08-02', '2019-07-28', 'L7', False),
(3, 2, 10, 42, 1, 'Kristen', 'Christopher', 'Dominguez', 'trodriguez@anderson.biz', '547.138.9530x68', '2002-09-26', '2022-09-21', 'L6', True),
(3, 2, 8, 10, 7, 'Tyler', NULL, 'Bryant', 'edwinhudson@hotmail.com', '940-028-0337', '2006-09-08', '2027-09-03', 'L7', False),
(3, 5, 9, 6, 13, 'Derrick', 'Marcia', 'Brown', 'michael98@hotmail.com', '194-943-2808x65', '1999-01-30', '2020-01-25', 'L6', False),
(3, 5, 16, 14, 11, 'Eric', 'Patricia', 'Cruz', 'dianehaney@gmail.com', '(865)936-1196', '2006-01-16', '2024-01-12', 'L7', False),
(3, 4, 9, 1, 7, 'Brittany', 'Brittney', 'Johnson', 'brownbeverly@sharp.com', '001-374-912-431', '2001-04-10', '2020-04-05', 'L7', False),
(3, 5, 19, 42, 8, 'Christina', NULL, 'Ingram', 'traceythomas@hotmail.com', '0044972218', '1994-11-27', '2016-11-21', 'L6', True),
(3, 1, 20, 48, 13, 'Jacob', 'Thomas', 'Anderson', 'xgardner@chang.net', '001-180-432-651', '2002-10-23', '2021-10-18', 'L7', False),
(3, 5, 8, 48, 2, 'Jessica', NULL, 'Long', 'jeromeprice@lewis-ramos.org', '842-966-6334x58', '1996-08-12', '2018-08-07', 'L5', False),
(3, 2, 6, 26, 6, 'Ashley', NULL, 'King', 'jamie94@black.com', '203-211-7132x08', '2003-11-02', '2021-10-28', 'L6', True),
(3, 3, 14, 41, 13, 'Melissa', NULL, 'Perez', 'jason13@hotmail.com', '546-398-1780', '1994-01-02', '2011-12-29', 'L5', False),
(3, 5, 4, 4, 10, 'Eric', 'Tammy', 'Lowe', 'savannah55@warner-cox.biz', '(565)625-1936', '2005-10-23', '2025-10-18', 'L4', True),
(3, 1, 3, 35, 4, 'Samantha', NULL, 'Warren', 'fthompson@webster.com', '001-526-341-669', '1994-11-16', '2014-11-11', 'L4', False),
(3, 5, 19, 43, 12, 'James', NULL, 'Lucero', 'cathy81@brown-rodriguez.com', '0858661340', '2002-09-04', '2023-08-30', 'L7', True),
(3, 2, 14, 43, 1, 'Grace', 'Brianna', 'Galvan', 'riverabrandi@yahoo.com', '679.120.1039x68', '1995-07-16', '2016-07-10', 'L4', False),
(3, 2, 5, 8, 10, 'Barbara', 'Tammy', 'Cruz', 'blackwellmary@gmail.com', '(811)960-6151', '2004-12-21', '2024-12-16', 'L7', False),
(3, 2, 19, 25, 2, 'Heather', NULL, 'Gonzales', 'katherine33@hotmail.com', '(441)763-7844x6', '2003-09-16', '2022-09-11', 'L4', True),
(3, 1, 18, 50, 11, 'Brian', 'Natalie', 'Cooper', 'rflores@gmail.com', '+1-347-816-4530', '1996-04-25', '2014-04-21', 'L6', False),
(3, 4, 6, 24, 1, 'Kenneth', NULL, 'Day', 'prattsandra@gmail.com', '(644)003-7411x4', '2005-09-21', '2027-09-16', 'L5', True),
(3, 1, 1, 8, 6, 'Sara', 'Greg', 'Anderson', 'emily80@allen.com', '001-441-020-799', '1997-02-08', '2015-02-04', 'L6', True),
(3, 2, 12, 11, 3, 'Mark', NULL, 'Palmer', 'timothy36@yahoo.com', '088.961.7223', '2001-12-01', '2020-11-26', 'L7', True),
(3, 1, 1, 33, 8, 'Shannon', NULL, 'Reynolds', 'gonzalezheather@day.com', '+1-529-838-5604', '2002-06-14', '2022-06-09', 'L6', True),
(3, 1, 8, 22, 13, 'Tina', 'Stephanie', 'Taylor', 'hutchinsonkelly@weiss.com', '851.409.5435x73', '1994-03-02', '2015-02-25', 'L5', False),
(3, 1, 7, 29, 1, 'Deborah', NULL, 'Garcia', 'danielortiz@rodriguez-reed.biz', '(843)017-2457', '1996-11-29', '2016-11-24', 'L6', False),
(4, 3, 16, 45, 7, 'Thomas', NULL, 'Carlson', 'grodriguez@yahoo.com', '+1-321-217-8003', '1999-03-17', '2017-03-12', 'L7', False),
(4, 5, 3, 20, 10, 'Steven', NULL, 'Jimenez', 'whitetrevor@gmail.com', '127-228-5424x28', '1994-12-20', '2016-12-14', 'L6', False),
(4, 5, 11, 2, 7, 'Tanya', 'John', 'Figueroa', 'pchen@valentine.info', '001-917-901-302', '2000-07-30', '2021-07-25', 'L7', False),
(4, 5, 9, 28, 5, 'Christopher', NULL, 'Elliott', 'mmartin@gonzalez-robinson.info', '550.470.1797x28', '1998-10-29', '2020-10-23', 'L7', False),
(4, 5, 2, 10, 14, 'Kayla', NULL, 'Chang', 'olivia17@hotmail.com', '0989356812', '1995-09-27', '2013-09-22', 'L6', True),
(4, 5, 19, 43, 5, 'Anna', 'Martin', 'Bauer', 'scottpotts@gmail.com', '394-765-5861x69', '1999-02-27', '2020-02-22', 'L6', False),
(4, 5, 8, 30, 7, 'Lisa', NULL, 'Foley', 'wsoto@morse.com', '(946)677-6312', '1996-05-16', '2015-05-12', 'L4', True),
(4, 5, 2, 5, 7, 'Steven', 'Karen', 'Green', 'grodriguez@hotmail.com', '(966)742-3650', '1995-11-22', '2013-11-17', 'L5', False),
(4, 5, 8, 33, 9, 'Tonya', NULL, 'Clark', 'tonya46@greene-rowe.com', '722.764.3504x04', '2001-08-07', '2019-08-03', 'L6', True),
(4, 5, 2, 17, 1, 'Kyle', NULL, 'Miller', 'lorirobinson@hotmail.com', '1703899709', '1998-12-30', '2020-12-24', 'L5', True),
(4, 3, 10, 42, 7, 'Keith', NULL, 'Martin', 'michelle46@copeland-williams.biz', '(204)215-2621x3', '2003-04-04', '2021-03-30', 'L4', False),
(4, 5, 7, 18, 5, 'Jeanne', 'Sheri', 'Pratt', 'jason72@mcguire.com', '001-620-322-454', '1997-04-01', '2019-03-27', 'L4', False),
(4, 1, 4, 23, 11, 'Sylvia', NULL, 'Jones', 'sarah60@hotmail.com', '(673)930-4393x3', '2003-12-17', '2022-12-12', 'L7', True),
(4, 5, 17, 32, 10, 'Eric', NULL, 'Pearson', 'thomasbrianna@english.com', '+1-309-089-6245', '1999-07-25', '2017-07-20', 'L7', False),
(4, 2, 18, 18, 4, 'Jamie', 'Chase', 'Harrison', 'lrichards@gmail.com', '+1-191-915-1111', '1996-05-19', '2015-05-15', 'L7', False),
(4, 5, 1, 15, 11, 'Julie', NULL, 'Robbins', 'courtney80@gmail.com', '+1-425-336-4679', '2005-12-13', '2027-12-08', 'L4', False),
(4, 1, 6, 45, 8, 'Katherine', 'Bill', 'Long', 'bharris@hotmail.com', '(556)403-9424x9', '2002-03-12', '2020-03-07', 'L7', False),
(4, 5, 11, 1, 11, 'Carolyn', NULL, 'Cole', 'alvarezmaxwell@walker.com', '+1-097-892-2891', '2004-09-24', '2024-09-19', 'L4', False),
(4, 2, 18, 14, 5, 'Eric', NULL, 'Sweeney', 'randy38@garrett.com', '001-416-129-240', '1999-08-27', '2021-08-21', 'L6', False),
(4, 2, 10, 6, 9, 'Edwin', NULL, 'Alvarado', 'crystalramirez@chapman.org', '050-719-0357x76', '2005-09-10', '2026-09-05', 'L6', True),
(4, 2, 17, 9, 8, 'Stephen', NULL, 'Owens', 'johnfernandez@hotmail.com', '001-974-099-221', '2000-10-25', '2019-10-21', 'L4', False),
(4, 1, 2, 33, 14, 'David', 'Kimberly', 'Brown', 'mcneiljoseph@martinez-king.com', '001-196-774-719', '2001-10-31', '2019-10-27', 'L7', True),
(5, 4, 4, 33, 5, 'Alan', NULL, 'Bennett', 'ujohnson@keller-gonzalez.info', '134.523.1606', '2003-07-11', '2023-07-06', 'L7', False),
(5, 5, 11, 20, 7, 'Colin', NULL, 'Jacobson', 'tamarahowell@gardner.info', '(268)703-2684x0', '2006-11-13', '2028-11-07', 'L5', True),
(5, 4, 7, 20, 13, 'William', NULL, 'Wallace', 'mark02@chan-lopez.info', '803.621.1620x44', '1997-04-11', '2018-04-06', 'L5', True),
(5, 5, 17, 28, 11, 'Kyle', 'Kimberly', 'Chavez', 'brittanymatthews@hotmail.com', '667-662-1245x66', '2001-01-06', '2023-01-01', 'L4', False),
(5, 4, 13, 7, 9, 'Jonathan', 'Danielle', 'Murillo', 'larry59@gmail.com', '644.841.8736', '1996-07-29', '2015-07-25', 'L4', False),
(5, 1, 19, 24, 4, 'William', 'Lisa', 'Horn', 'jennifer99@gmail.com', '654-185-4652', '2000-09-15', '2020-09-10', 'L4', True),
(5, 1, 10, 31, 12, 'Anthony', NULL, 'Harper', 'martinmatthew@ferguson.biz', '001-997-632-790', '1999-01-18', '2017-01-13', 'L7', False),
(5, 5, 4, 7, 1, 'Robert', 'Joshua', 'Alvarado', 'larsonashley@yahoo.com', '(033)114-5124x5', '1998-09-03', '2017-08-29', 'L6', False),
(5, 3, 11, 50, 6, 'Jessica', 'Debbie', 'Navarro', 'jenniferwallace@crawford.com', '452.394.8096x89', '2001-06-18', '2019-06-14', 'L7', True),
(5, 3, 3, 46, 8, 'Kimberly', NULL, 'Christensen', 'tonymacias@chan-mcdowell.com', '6698375301', '1996-07-25', '2017-07-20', 'L5', False),
(5, 2, 19, 16, 9, 'Allison', 'Micheal', 'Nunez', 'maryfoster@gmail.com', '001-228-094-256', '1997-02-04', '2018-01-30', 'L6', False),
(5, 5, 5, 7, 6, 'Katherine', 'Heather', 'Douglas', 'adriana44@yahoo.com', '194-190-2900x11', '1995-11-16', '2014-11-11', 'L7', False),
(5, 2, 2, 15, 8, 'Julie', 'Kathleen', 'Ashley', 'meghan64@hotmail.com', '+1-697-347-8925', '1994-03-05', '2015-02-28', 'L4', True),
(5, 4, 19, 43, 7, 'Gabrielle', NULL, 'Lewis', 'castanedageorge@lewis.com', '577.256.0976x44', '1994-02-17', '2016-02-12', 'L7', True),
(5, 1, 6, 42, 7, 'Laura', 'Kimberly', 'Raymond', 'kimberlysimmons@yahoo.com', '528-981-0019x45', '2006-11-18', '2028-11-12', 'L6', True),
(5, 1, 15, 18, 3, 'Scott', NULL, 'Dunn', 'sbush@yahoo.com', '+1-296-796-4419', '2003-03-04', '2022-02-27', 'L7', True),
(5, 5, 17, 34, 13, 'Jason', NULL, 'Davis', 'michaelwhite@hotmail.com', '9386059581', '1999-02-13', '2019-02-08', 'L7', False),
(6, 1, 6, 42, 2, 'Tyler', 'William', 'Kemp', 'jonathon29@butler.com', '+1-839-330-7047', '1998-11-10', '2019-11-05', 'L5', False),
(6, 5, 14, 7, 9, 'Crystal', NULL, 'Kennedy', 'kaiserjeremy@franklin.org', '257-215-3463x39', '2004-08-23', '2022-08-19', 'L6', False),
(6, 5, 2, 1, 2, 'Timothy', NULL, 'Donaldson', 'lwang@tran-gray.com', '(851)627-7997x5', '2000-01-19', '2019-01-14', 'L6', True),
(6, 1, 19, 39, 13, 'John', 'Christopher', 'Rowland', 'marcushuang@yahoo.com', '001-427-422-886', '1994-04-12', '2015-04-07', 'L5', False),
(6, 4, 2, 42, 1, 'Keith', NULL, 'Nguyen', 'philipcrawford@osborn.com', '+1-289-227-0604', '2004-06-30', '2022-06-26', 'L6', True),
(6, 5, 18, 23, 4, 'Thomas', 'Michaela', 'Hill', 'andrew52@miller.net', '001-322-793-976', '1996-06-22', '2014-06-18', 'L4', True),
(6, 5, 12, 10, 9, 'Caleb', NULL, 'Williams', 'mcclainmary@hotmail.com', '316.328.7508x13', '1994-08-28', '2013-08-23', 'L6', False),
(6, 5, 17, 9, 11, 'James', NULL, 'Odom', 'westbrian@yahoo.com', '051.919.7188', '2006-09-17', '2026-09-12', 'L6', True),
(6, 1, 20, 36, 13, 'Joshua', NULL, 'Leonard', 'nicholaswerner@dixon.com', '001-479-449-648', '2003-12-30', '2024-12-24', 'L6', True),
(7, 1, 11, 14, 11, 'Joseph', NULL, 'Howard', 'alicia73@scott.com', '(320)269-6440', '2000-07-30', '2019-07-26', 'L5', False),
(8, 4, 20, 33, 12, 'Christopher', NULL, 'Ramirez', 'mariohiggins@mejia-black.com', '(177)556-7703x2', '1998-02-11', '2020-02-06', 'L6', True),
(9, 1, 14, 33, 11, 'Kathleen', 'Gary', 'Hopkins', 'amandalewis@gmail.com', '001-350-933-646', '1998-10-31', '2018-10-26', 'L6', True),
(10, 3, 9, 13, 6, 'Bonnie', 'Brittney', 'Chen', 'troyhammond@odom.net', '492.260.9734', '2006-11-09', '2026-11-04', 'L6', True);

INSERT INTO timetable_session (timetable_id, session_id) VALUES (6, 58),
(9, 45),
(10, 31),
(12, 79),
(2, 85),
(16, 14),
(19, 66),
(11, 22),
(8, 61),
(14, 48),
(15, 9),
(7, 76),
(4, 52),
(17, 89),
(13, 30),
(6, 43),
(18, 12),
(20, 56),
(3, 98),
(5, 77),
(10, 11),
(14, 41),
(9, 63),
(8, 5),
(15, 34),
(19, 90),
(11, 26),
(7, 72),
(17, 18),
(3, 53),
(5, 67),
(12, 8),
(16, 84),
(4, 37),
(2, 44),
(20, 94),
(13, 15),
(18, 69),
(6, 88),
(19, 27),
(11, 42),
(7, 19),
(9, 96),
(14, 3),
(5, 29),
(12, 40),
(8, 50),
(16, 82),
(10, 91),
(3, 33),
(15, 20),
(4, 74),
(13, 49),
(18, 57),
(2, 39),
(20, 13),
(9, 28),
(6, 92),
(8, 64),
(5, 70),
(19, 47),
(11, 87),
(15, 2),
(14, 99),
(7, 62),
(12, 10),
(4, 78),
(16, 32),
(10, 24),
(3, 7),
(13, 36),
(17, 46),
(2, 21),
(20, 6),
(18, 93),
(6, 55),
(5, 86),
(11, 75),
(19, 1),
(8, 68),
(9, 4),
(14, 65),
(7, 35),
(15, 54),
(12, 25),
(13, 100),
(4, 83),
(16, 73),
(10, 60),
(3, 23),
(18, 38),
(2, 80),
(20, 17),
(9, 59),
(6, 16),
(11, 97),
(5, 95),
(7, 81),
(19, 71),
(15, 51),
(8, 9);

INSERT INTO department_branch (dept_id, branch_id) VALUES
(1, 1),
(2, 2),
(3, 2),
(4, 2),
(5, 2);

INSERT INTO assessment (assessment_type, assessment_set_date, assessment_due_date, assessment_set_time, assessment_due_time) VALUES
('In-class-test', '2023-01-01', '2023-01-15', '09:00:00', '10:00:00'),
('Examination', '2023-01-02', '2023-01-16', '10:00:00', '11:00:00'),
('Coursework', '2023-01-03', '2023-01-17', '11:00:00', '12:00:00'),
('Presentation', '2023-01-04', '2023-01-18', '12:00:00', '13:00:00'),
('In-class-test', '2023-01-05', '2023-01-19', '13:00:00', '14:00:00'),
('Examination', '2023-01-06', '2023-01-20', '14:00:00', '15:00:00'),
('Coursework', '2023-01-07', '2023-01-21', '15:00:00', '16:00:00'),
('Presentation', '2023-01-08', '2023-01-22', '16:00:00', '17:00:00'),
('In-class-test', '2023-01-09', '2023-01-23', '09:00:00', '10:00:00'),
( 'Examination', '2023-01-10', '2023-01-24', '10:00:00', '11:00:00'),
('Coursework', '2023-01-11', '2023-01-25', '11:00:00', '12:00:00'),
('Presentation', '2023-01-12', '2023-01-26', '12:00:00', '13:00:00'),
('In-class-test', '2023-01-13', '2023-01-27', '13:00:00', '14:00:00'),
('Examination', '2023-01-14', '2023-01-28', '14:00:00', '15:00:00'),
('Coursework', '2023-01-15', '2023-01-29', '15:00:00', '16:00:00'),
('Presentation', '2023-01-16', '2023-01-30', '16:00:00', '17:00:00'),
('In-class-test', '2023-01-17', '2023-01-31', '09:00:00', '10:00:00'),
('Examination', '2023-01-18', '2023-02-01', '10:00:00', '11:00:00'),
('Coursework', '2023-01-19', '2023-02-02', '11:00:00', '12:00:00'),
( 'Presentation', '2023-01-20', '2023-02-03', '12:00:00', '13:00:00'),
('In-class-test', '2023-01-21', '2023-02-04', '13:00:00', '14:00:00'),
('Examination', '2023-01-22', '2023-02-05', '14:00:00', '15:00:00'),
('Coursework', '2023-01-23', '2023-02-06', '15:00:00', '16:00:00'),
('Presentation', '2023-01-24', '2023-02-07', '16:00:00', '17:00:00'),
('In-class-test', '2023-01-25', '2023-02-08', '09:00:00', '10:00:00'),
('Examination', '2023-01-26', '2023-02-09', '10:00:00', '11:00:00'),
('Coursework', '2023-01-27', '2023-02-10', '11:00:00', '12:00:00'),
('Presentation', '2023-01-28', '2023-02-11', '12:00:00', '13:00:00'),
('In-class-test', '2023-01-29', '2023-02-12', '13:00:00', '14:00:00'),
( 'Examination', '2023-01-30', '2023-02-13', '14:00:00', '15:00:00'),
('Coursework', '2023-01-31', '2023-02-14', '15:00:00', '16:00:00'),
('Presentation', '2023-02-01', '2023-02-15', '16:00:00', '17:00:00'),
('In-class-test', '2023-02-02', '2023-02-16', '09:00:00', '10:00:00'),
('Examination', '2023-02-03', '2023-02-17', '10:00:00', '11:00:00'),
('Coursework', '2023-02-04', '2023-02-18', '11:00:00', '12:00:00'),
('Presentation', '2023-02-05', '2023-02-19', '12:00:00', '13:00:00'),
('In-class-test', '2023-02-06', '2023-02-20', '13:00:00', '14:00:00'),
('Examination', '2023-02-07', '2023-02-21', '14:00:00', '15:00:00');

SELECT insert_submission();

INSERT INTO facility (facility_name, facility_type, facility_description) VALUES
('Projector', 'Equipment', 'A device for projecting images or videos onto a screen.'),
('Whiteboard', 'Equipment', 'A smooth, white surface for writing or drawing on with markers.'),
('Computer', 'Equipment', 'A personal computer for use by students or staff.'),
('Printer', 'Equipment', 'A device for printing documents.'),
('Scanner', 'Equipment', 'A device for scanning documents or images.'),
('Microscope', 'Equipment', 'An optical instrument used for viewing very small objects.'),
('3D Printer', 'Equipment', 'A machine for creating three-dimensional objects from digital models.'),
('Lab Bench', 'Furniture', 'A workbench for conducting experiments in a laboratory.'),
('Bookshelf', 'Furniture', 'A piece of furniture with shelves for storing books.'),
('Air Conditioner', 'Appliance', 'A device for controlling the temperature and humidity of a room.');

INSERT INTO room_facility (room_id, facility_id, facility_quantity) VALUES
(1, 1, 1),
(1, 2, 1),
(1, 3, 10),
(1, 4, 1),
(1, 5, 1),
(2, 1, 1),
(2, 2, 1),
(2, 3, 20),
(2, 4, 1),
(2, 5, 1),
(3, 1, 1),
(3, 2, 1),
(3, 3, 15),
(3, 4, 1),
(3, 5, 1),
(4, 1, 1),
(4, 2, 1),
(4, 3, 10),
(4, 4, 1),
(4, 5, 1),
(5, 1, 1),
(5, 2, 1),
(5, 3, 5),
(5, 4, 1),
(5, 5, 1),
(6, 1, 1),
(6, 2, 1),
(6, 3, 10),
(6, 4, 1),
(6, 5, 1),
(7, 1, 1),
(7, 2, 1),
(7, 3, 20),
(7, 4, 1),
(7, 5, 1),
(8, 1, 1),
(8, 2, 1),
(8, 3, 15),
(8, 4, 1),
(8, 5, 1),
(9, 1, 1),
(9, 2, 1),
(9, 3, 10),
(9, 4, 1),
(9, 5, 1),
(10, 1, 1),
(10, 2, 1),
(10, 3, 5),
(10, 4, 1),
(10, 5, 1);

INSERT INTO student_session (stu_id, session_id, attendance) VALUES
(1, 1, 'Attended'),
(2, 2, 'Absent'),
(3, 3, 'Scheduled'),
(4, 4, 'Attended'),
(5, 5, 'Absent'),
(6, 6, 'Scheduled'),
(7, 7, 'Attended'),
(8, 8, 'Absent'),
(9, 9, 'Scheduled'),
(10, 10, 'Attended'),
(11, 11, 'Absent'),
(12, 12, 'Scheduled'),
(13, 13, 'Attended'),
(14, 14, 'Absent'),
(15, 15, 'Scheduled'),
(16, 16, 'Attended'),
(17, 17, 'Absent'),
(18, 18, 'Scheduled'),
(19, 19, 'Attended'),
(20, 20, 'Absent'),
(21, 21, 'Scheduled'),
(22, 22, 'Attended'),
(23, 23, 'Absent'),
(24, 24, 'Scheduled'),
(25, 25, 'Attended'),
(26, 26, 'Absent'),
(27, 27, 'Scheduled'),
(28, 28, 'Attended'),
(29, 29, 'Absent'),
(30, 30, 'Scheduled'),
(31, 31, 'Attended'),
(32, 32, 'Absent'),
(33, 33, 'Scheduled'),
(34, 34, 'Attended'),
(35, 35, 'Absent'),
(36, 36, 'Scheduled'),
(37, 37, 'Attended'),
(38, 38, 'Absent'),
(39, 39, 'Scheduled'),
(40, 40, 'Attended'),
(41, 41, 'Absent'),
(42, 42, 'Scheduled'),
(43, 43, 'Attended'),
(44, 44, 'Absent'),
(45, 45, 'Scheduled'),
(46, 46, 'Attended'),
(47, 47, 'Absent'),
(48, 48, 'Scheduled'),
(49, 49, 'Attended'),
(50, 50, 'Absent'),
(51, 51, 'Scheduled'),
(52, 52, 'Attended'),
(53, 53, 'Absent'),
(54, 54, 'Scheduled'),
(55, 55, 'Attended'),
(56, 56, 'Absent'),
(57, 57, 'Scheduled'),
(58, 58, 'Attended'),
(59, 59, 'Absent'),
(60, 60, 'Scheduled'),
(61, 61, 'Attended'),
(62, 62, 'Absent'),
(63, 63, 'Scheduled'),
(64, 64, 'Attended'),
(65, 65, 'Absent'),
(66, 66, 'Scheduled'),
(67, 67, 'Attended'),
(68, 68, 'Absent'),
(69, 69, 'Scheduled'),
(70, 70, 'Attended'),
(71, 71, 'Absent'),
(72, 72, 'Scheduled'),
(73, 73, 'Attended'),
(74, 74, 'Absent'),
(75, 75, 'Scheduled'),
(76, 76, 'Attended'),
(77, 77, 'Absent'),
(78, 78, 'Scheduled'),
(79, 79, 'Attended'),
(80, 80, 'Absent'),
(81, 81, 'Scheduled'),
(82, 82, 'Attended'),
(83, 83, 'Absent'),
(84, 84, 'Scheduled'),
(85, 85, 'Attended'),
(86, 86, 'Absent'),
(87, 87, 'Scheduled'),
(88, 88, 'Attended'),
(89, 89, 'Absent'),
(90, 90, 'Scheduled'),
(91, 91, 'Attended'),
(92, 92, 'Absent'),
(93, 93, 'Scheduled'),
(94, 94, 'Attended'),
(95, 95, 'Absent'),
(96, 96, 'Scheduled'),
(97, 97, 'Attended'),
(98, 98, 'Absent'),
(99, 99, 'Scheduled'),
(100, 100, 'Attended'),
(1, 101, 'Absent'),
(2, 102, 'Scheduled'),
(3, 103, 'Attended'),
(4, 104, 'Absent'),
(5, 105, 'Scheduled'),
(6, 106, 'Attended'),
(7, 107, 'Absent'),
(8, 108, 'Scheduled'),
(9, 109, 'Attended'),
(10, 110, 'Absent'),
(11, 111, 'Scheduled'),
(12, 112, 'Attended'),
(13, 113, 'Absent'),
(14, 114, 'Scheduled'),
(15, 115, 'Attended'),
(16, 116, 'Absent'),
(17, 117, 'Scheduled'),
(18, 118, 'Attended'),
(19, 119, 'Absent'),
(20, 120, 'Scheduled'),
(21, 121, 'Attended'),
(22, 122, 'Absent'),
(23, 123, 'Scheduled'),
(24, 124, 'Attended'),
(25, 125, 'Absent'),
(26, 126, 'Scheduled'),
(27, 127, 'Attended'),
(28, 128, 'Absent'),
(29, 129, 'Scheduled'),
(30, 130, 'Attended'),
(31, 131, 'Absent'),
(32, 132, 'Scheduled'),
(33, 133, 'Attended'),
(34, 134, 'Absent'),
(35, 135, 'Scheduled'),
(36, 136, 'Attended'),
(37, 137, 'Absent'),
(38, 138, 'Scheduled'),
(39, 139, 'Attended'),
(40, 140, 'Absent'),
(41, 141, 'Scheduled'),
(42, 142, 'Attended'),
(43, 143, 'Absent'),
(44, 144, 'Scheduled'),
(45, 145, 'Attended'),
(46, 146, 'Absent'),
(47, 147, 'Scheduled'),
(48, 148, 'Attended'),
(49, 149, 'Absent'),
(50, 150, 'Scheduled'),
(51, 151, 'Attended'),
(52, 152, 'Absent'),
(53, 153, 'Scheduled'),
(54, 154, 'Attended'),
(55, 155, 'Absent'),
(56, 156, 'Scheduled'),
(57, 157, 'Attended'),
(58, 158, 'Absent'),
(59, 159, 'Scheduled'),
(60, 160, 'Attended'),
(61, 161, 'Absent'),
(62, 162, 'Scheduled'),
(63, 163, 'Attended'),
(64, 164, 'Absent'),
(65, 165, 'Scheduled'),
(66, 166, 'Attended'),
(67, 167, 'Absent'),
(68, 168, 'Scheduled'),
(69, 169, 'Attended'),
(70, 170, 'Absent'),
(71, 171, 'Scheduled'),
(72, 172, 'Attended'),
(73, 173, 'Absent'),
(74, 174, 'Scheduled'),
(75, 175, 'Attended'),
(76, 176, 'Absent'),
(77, 177, 'Scheduled'),
(78, 178, 'Attended'),
(79, 179, 'Absent'),
(80, 180, 'Scheduled'),
(81, 181, 'Attended');

UPDATE department SET dept_head = ARRAY[1] WHERE dept_id = 1;
UPDATE department SET dept_head = ARRAY[2, 6] WHERE dept_id = 2;
UPDATE department SET dept_head = ARRAY[3] WHERE dept_id = 3;
UPDATE department SET dept_head = ARRAY[4, 7] WHERE dept_id = 4;
UPDATE department SET dept_head = ARRAY[5] WHERE dept_id = 5;

-- Indexing foreign keys for better JOIN performance

-- Staff
CREATE INDEX idx_staff_timetable_id ON staff(timetable_id);

-- Course_Subject
CREATE INDEX idx_course_subject_course_id ON course_subject(course_id);
CREATE INDEX idx_course_subject_subject_id ON course_subject(subject_id);

-- Building
CREATE INDEX idx_building_add_id ON building(add_id);

-- Session
CREATE INDEX idx_session_subject_id ON session(subject_id);
CREATE INDEX idx_session_room_id ON session(room_id);

-- Timetable_Session
CREATE INDEX idx_timetable_session_timetable_id ON timetable_session(timetable_id);
CREATE INDEX idx_timetable_session_session_id ON timetable_session(session_id);

-- Student
CREATE INDEX idx_student_tutor_id ON student(tutor_id);
CREATE INDEX idx_student_course_id ON student(course_id);
CREATE INDEX idx_student_timetable_id ON student(timetable_id);

-- Submission
CREATE INDEX idx_submission_student_id ON submission(stu_id);
CREATE INDEX idx_submission_subject_id ON submission(subject_id);

-- Student_Session
CREATE INDEX idx_student_session_student_id ON student_session(stu_id);
CREATE INDEX idx_student_session_session_id ON student_session(session_id);

-- View to see staff details
CREATE VIEW staff_details AS
SELECT
    s.staff_title AS "Title",
    CONCAT(s.staff_first_name, ' ', s.staff_mid_name, ' ', s.staff_last_name) AS "Staff Name",
    s.staff_academic_email AS "Email",
    s.staff_phone_number AS "Phone",
    s.staff_date_of_birth AS "DOB",
    (
        SELECT
            CONCAT(a.add_line_1, ' ', a.add_line_2, ' ', a.add_city, ' ', a.add_postcode, ' ', c.country_name) AS "Address"
        FROM address a
        JOIN country c ON c.country_code = a.country_code
        WHERE s.add_id = a.add_id
    ) AS "Address",
    STRING_AGG(r.role_name, ', ') AS "Role",
    d.dept_name AS "Department"
FROM 
    staff s
    JOIN role r ON r.role_id = ANY(s.role_id)
    JOIN department d ON d.dept_id = s.dept_id
GROUP BY 
    "Title", 
    "Staff Name", 
    "Email", 
    "Phone", 
    "DOB", 
    "Address", 
    "Department";

-- View to see student details
CREATE VIEW student_details AS
SELECT
    CONCAT(s.stu_first_name, ' ', s.stu_mid_name, ' ', s.stu_last_name) AS "Student Name",
    CONCAT(a.add_line_1, ' ', a.add_line_2, ' ', a.add_city, ' ', a.add_postcode, ' ', c.country_name)  AS "Address",
    s.stu_academic_email AS "Email",
    s.stu_phone_number AS "Phone Number",
    s.stu_date_of_birth AS "DOB",
    s.stu_academic_level AS "Academic Level",
    s.stu_international AS "International",
    co.course_name AS "Course",
    CONCAT(sta.staff_title, ' ', sta.staff_first_name, ' ', sta.staff_mid_name, ' ', sta.staff_last_name) AS "Personal Tutor"
FROM
    student s
    JOIN address a ON s.add_id = a.add_id
    JOIN country c ON a.country_code = c.country_code
    JOIN course co ON s.course_id = co.course_id
    JOIN staff sta ON s.tutor_id = sta.staff_id;

-- View to see course details
CREATE VIEW course_details AS
SELECT
    c.course_name AS "Course Name",
    CONCAT(sta.staff_title, ' ', sta.staff_first_name, ' ', sta.staff_mid_name, ' ', sta.staff_last_name) AS "Coordinator",
    c.course_description AS "Description",
    d.dept_name AS "Department",
    STRING_AGG(s.subject_name, ', ') AS "Subjects",
    COUNT(st.stu_id) AS "Total Students"
FROM 
    course c
    JOIN department d ON c.dept_id = d.dept_id
    JOIN course_subject cs ON c.course_id = cs.course_id
    JOIN subject s ON cs.subject_id = s.subject_id
    LEFT JOIN student st ON st.course_id = c.course_id
    LEFT JOIN staff sta ON sta.staff_id = ANY(c.course_head)
GROUP BY 
    "Course Name", 
    "Description", 
    "Department", 
    "Coordinator";

-- View to see subject details
CREATE VIEW subject_details AS
SELECT
    s.subject_name AS "Subject Name",
    STRING_AGG(CONCAT(st.staff_first_name, ' ', st.staff_mid_name, ' ', st.staff_last_name), ', ') AS "Coordinator",
    s.subject_credits AS "Credits",
    s.subject_description AS "Description",
    c.course_name AS "Course Name"
FROM
    subject s
    JOIN course_subject cs ON cs.subject_id = s.subject_id
    JOIN staff st ON st.staff_id = ANY(s.subject_coordinator)
    JOIN course c ON c.course_id = cs.course_id
GROUP BY 
    "Subject Name", 
    "Credits", 
    "Description", 
    "Course Name";

-- View to see session details
CREATE VIEW session_details AS
SELECT 
    s.session_id AS "Session ID",
    s.session_date AS "Session Date",
    s.session_start_time AS "Session Start Time",
    s.session_end_time AS "Session End Time",
    s.session_type AS "Session Type"
FROM 
    session s
ORDER BY 
    s.session_date, 
    s.session_start_time, 
    s.session_id;

-- View to see building details
CREATE VIEW building_details AS
SELECT
    b.building_name AS "Building Name",
    CONCAT (a.add_line_1, ' ', a.add_line_2, ' ', a.add_city, ' ', a.add_postcode, ' ', c.country_name) AS "Address",
    COUNT(r.room_id) AS "Total Rooms"
FROM
    building b
    LEFT JOIN room r ON r.building_id = b.building_id
    JOIN address a ON b.add_id = a.add_id
    JOIN country c ON a.country_code = c.country_code
GROUP BY 
    "Building Name", 
    "Address";

-- View for the head of a branch to see all details of the branch
CREATE VIEW branch_head AS
SELECT  
    d.dept_name AS "Department Name",
    CONCAT(s.staff_title, ' ', s.staff_first_name, ' ', s.staff_mid_name, ' ', s.staff_last_name) AS "Department Head",
    s.staff_academic_email AS "Email",
    s.staff_phone_number AS "Phone Number"
FROM 
    department d
    JOIN staff s ON s.staff_id = ANY(d.dept_head);

-- View for the head of a department to see all details of the departent
CREATE VIEW dept_head AS
SELECT
    c.course_name AS "Course Name",
    CONCAT(s.staff_title, ' ', s.staff_first_name, ' ', s.staff_mid_name, ' ', s.staff_last_name) AS "Course Head",
    s.staff_academic_email AS "Email",
    s.staff_phone_number AS "Phone Number"
FROM 
    course c
    JOIN staff s ON s.staff_id = ANY(c.course_head);


--Query 1:
-- This query finds every student with equal to or less than 50% attendance. This helps identify students who aren't presently engaged in their studies, showing which ones require further investigation from 
-- the school to properly check if they are doing everything that's required for their course.
WITH student_attendance AS (
SELECT
    s.stu_number AS "Student Number",
    CONCAT(s.stu_first_name, ' ', s.stu_mid_name, ' ', s.stu_last_name) AS "Student Name",
    CONCAT(s.stu_academic_email, ' | ', s.stu_phone_number) AS "Student Contact Details",
    CASE
        WHEN
            (
                SELECT
                    COUNT(ss.attendance)
                FROM student_session ss
                WHERE ss.attendance IN ('Absent', 'Attended') AND s.stu_id = ss.stu_id
            ) = 0
        THEN 0
        ELSE
            (((
                SELECT
                    COUNT(ss.attendance)
                FROM student_session ss
                WHERE ss.attendance = 'Attended' AND s.stu_id = ss.stu_id)
                *100
            )
                /    
            ((
                SELECT
                    COUNT(ss.attendance)
                FROM student_session ss
                WHERE ss.attendance IN ('Absent', 'Attended') AND s.stu_id = ss.stu_id
            ))
    ) END AS "Attendance %"
FROM student s)
SELECT
    "Student Number",
    "Student Name",
    "Student Contact Details",
    "Attendance %"
FROM student_attendance
WHERE "Attendance %" <= 50;

--Query 2:
-- This query calculate the grade for all students and ouputs everyone with less than 40% total. This helps identify students that aren't presently engaged in their studies and may require more direct support.
WITH subject_grades AS (
    SELECT 
        st.stu_id AS "Student ID",
        s.subject_id AS "Subject ID",
        ROUND(SUM(s.submission_grade * (s.submission_weight / 100)), 2) AS "Subject Grade"
    FROM submission s
    JOIN student st USING (stu_id)
    GROUP BY "Student ID", "Subject ID"
    ORDER BY "Student ID"
), subject_sum AS (
    SELECT
        sg."Student ID" AS "Student ID",
        SUM("Subject Grade" * (su.subject_credits)) AS "Towards Course Grade",
        sg."Subject Grade" AS "Test"
    FROM subject_grades sg
    JOIN subject su ON sg."Subject ID" = su.subject_id
    GROUP BY sg."Student ID", "Test"
), sum_again AS (
    SELECT
        "Student ID",
        ROUND(SUM("Towards Course Grade")/100, 2) AS "Grade"
    FROM subject_sum
    GROUP BY "Student ID"
)
SELECT
    CONCAT(s.stu_first_name, ' ', s.stu_mid_name, ' ', s.stu_last_name) AS "Student Name",
    CONCAT(s.stu_academic_email, ' | ', s.stu_phone_number) AS "Student Contact Details",
    c.course_name AS "Course Name",
    sa."Grade" AS "Course Grade %"
FROM sum_again sa
JOIN student s ON sa."Student ID" = s.stu_id
JOIN course c ON s.course_id = c.course_id
WHERE "Grade" < 40
ORDER BY "Student ID";

--Query 3:
--This query searches for a selected student's grades for all their subjects combined. This could show a student who may require more support.
SELECT 
    -- CONCAT(s.stu_first_name, ' ', s.stu_mid_name, ' ', s.stu_last_name) AS "Student Name",
    CONCAT(s.stu_academic_email, ' | ', s.stu_phone_number) AS "Student Contact Details",
    sub.subject_name AS "Subject Name",
    ROUND(SUM(su.submission_grade * (su.submission_weight / 100)), 2) AS "Subject Grade"
FROM submission su
JOIN student s USING (stu_id)
JOIN subject sub USING (subject_id)
WHERE CONCAT(s.stu_first_name, ' ', s.stu_last_name) ILIKE 'JoHn doe'
GROUP BY "Student Contact Details", "Subject Name";

-- Query 4:
-- This query calcluates the averages grades for all subjects combines. This could help show whether a subject itself requires a fundamental restructure, or potentially more training for the staff involved.
WITH SubjectAverages AS (
    SELECT
        s.subject_id AS "Subject ID",
        AVG(s.submission_grade) AS "Average Grade"
    FROM
        submission s
    GROUP BY
        s.subject_id
)
SELECT
    s.subject_name AS "Subject Name",
    STRING_AGG(CONCAT(st.staff_first_name, ' ', st.staff_mid_name, ' ', st.staff_last_name), ', ') AS "Coordinator",
    ROUND(sa."Average Grade", 2) AS "Average Grade"
FROM SubjectAverages sa
JOIN subject s ON sa."Subject ID" = s.subject_id
JOIN staff st ON st.staff_id = ANY(s.subject_coordinator)
GROUP BY "Subject Name", "Average Grade"
ORDER BY "Subject Name";

-- Query 5: 
-- This query counts the amount of late submissions per subject. This could show which subjects' students require more support.
SELECT
    s.subject_name AS "Subject",
    (
        SELECT
            STRING_AGG(CONCAT(st.staff_first_name, ' ', st.staff_mid_name, ' ', st.staff_last_name), ', ') AS "Coordinator"
        FROM staff st
        WHERE st.staff_id = ANY(s.subject_coordinator)
    ) AS "Coordinator",
    COUNT(su.submission_id) AS "Number of Late Submissions"
FROM subject s
JOIN submission su USING (subject_id)
WHERE su.submission_on_time = 'f'
GROUP BY "Subject", "Coordinator";
