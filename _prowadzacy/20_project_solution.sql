-- PRBA laboratory project solution. Run once in an empty project schema.
-- Atomic initialization; never resets existing student work.
BEGIN;
CREATE SCHEMA projekt;
CREATE TABLE projekt.participants (
    participant_id text PRIMARY KEY,
    name text NOT NULL,
    email text UNIQUE
);
CREATE TABLE projekt.instructors (
    instructor_id text PRIMARY KEY,
    name text NOT NULL
);
CREATE TABLE projekt.rooms (
    room_id text PRIMARY KEY,
    name text NOT NULL,
    capacity integer NOT NULL CHECK (capacity > 0)
);
CREATE TABLE projekt.courses (
    course_id text PRIMARY KEY,
    name text NOT NULL,
    fee numeric(8,2) NOT NULL CHECK (fee >= 0),
    hours integer NOT NULL CHECK (hours > 0)
);
CREATE TABLE projekt.editions (
    edition_id text PRIMARY KEY,
    course_id text NOT NULL REFERENCES projekt.courses(course_id),
    room_id text NOT NULL REFERENCES projekt.rooms(room_id),
    instructor_id text NOT NULL REFERENCES projekt.instructors(instructor_id),
    starts_at timestamp NOT NULL,
    ends_at timestamp NOT NULL,
    seat_limit integer NOT NULL CHECK (seat_limit > 0),
    CHECK (ends_at > starts_at)
);
CREATE TABLE projekt.enrollments (
    participant_id text NOT NULL REFERENCES projekt.participants(participant_id),
    edition_id text NOT NULL REFERENCES projekt.editions(edition_id),
    status text NOT NULL CHECK (status IN ('confirmed', 'cancelled')),
    PRIMARY KEY (participant_id, edition_id)
);
INSERT INTO projekt.participants VALUES
('U1','Ada','ada@example.test'), ('U2','Bartek',NULL),
('U3','Celina','celina@example.test'), ('U4','Dawid',NULL),
('U5','Ewa','ewa@example.test'), ('U6','Filip','filip@example.test');
INSERT INTO projekt.instructors VALUES ('I1','Igor'),('I2','Hanna'),('I3','Jan');
INSERT INTO projekt.rooms VALUES ('S1','Brzoza',2),('S2','Sosna',4);
INSERT INTO projekt.courses VALUES
('K1','SQL od podstaw',300,6), ('K2','Modelowanie baz',450,8),
('K3','Pierwsza pomoc',200,4), ('K4','Cyberbezpieczeństwo',600,10);
INSERT INTO projekt.editions VALUES
('E1','K1','S1','I1','2027-02-01 08:00','2027-02-01 10:00',2),
('E2','K1','S2','I2','2027-02-01 10:00','2027-02-01 12:00',4),
('E3','K2','S2','I2','2027-02-01 12:00','2027-02-01 14:00',4),
('E4','K2','S2','I1','2027-02-02 08:00','2027-02-02 10:00',4),
('E5','K3','S1','I2','2027-02-02 10:00','2027-02-02 12:00',2),
('E6','K3','S2','I1','2027-02-02 12:00','2027-02-02 14:00',4);
INSERT INTO projekt.enrollments VALUES
('U1','E1','confirmed'),('U2','E1','confirmed'),
('U3','E2','confirmed'),('U2','E2','cancelled'),
('U4','E3','cancelled'),('U1','E4','confirmed'),
('U4','E4','confirmed'),('U5','E5','confirmed');
COMMIT;
