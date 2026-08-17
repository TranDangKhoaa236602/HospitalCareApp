CREATE DATABASE Co_so_du_lieu_yte;
use Co_so_du_lieu_yte;

-- ============================================================
-- 1. USERS
-- ============================================================
CREATE TABLE users (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,

    email NVARCHAR(100) NULL UNIQUE,
    phone NVARCHAR(20) NULL UNIQUE,
    password_hash NVARCHAR(255) NOT NULL,

    role NVARCHAR(20) NOT NULL
        CONSTRAINT df_users_role DEFAULT 'PATIENT',

    full_name NVARCHAR(100) NOT NULL,
    date_of_birth DATE NULL,
    gender NVARCHAR(10) NULL,
    address NVARCHAR(255) NULL,
    avatar_url NVARCHAR(255) NULL,

    is_active BIT NOT NULL
        CONSTRAINT df_users_is_active DEFAULT 1,

    last_login DATETIME2 NULL,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_users_created_at DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_users_updated_at DEFAULT SYSDATETIME(),

    CONSTRAINT chk_users_email_or_phone
        CHECK (email IS NOT NULL OR phone IS NOT NULL),

    CONSTRAINT chk_users_gender
        CHECK (gender IS NULL OR gender IN ('MALE', 'FEMALE', 'OTHER')),

    CONSTRAINT chk_users_role
        CHECK (role IN (
            'PATIENT',
            'FAMILY_MEMBER',
            'DOCTOR',
            'STAFF',
            'ADMIN'
        )),

    CONSTRAINT chk_users_phone
        CHECK (
            phone IS NULL
            OR phone NOT LIKE '%[^0-9+ ]%'
        ),

    CONSTRAINT chk_users_email
        CHECK (
            email IS NULL
            OR email LIKE '%_@__%.__%'
        )
);
GO


CREATE INDEX idx_users_full_name
ON users(full_name);
GO

CREATE INDEX idx_users_role
ON users(role);
GO

CREATE INDEX idx_users_is_active
ON users(is_active);
GO


CREATE TRIGGER trg_users_updated
ON users
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE u
    SET updated_at = SYSDATETIME()
    FROM users u
    INNER JOIN inserted i
        ON u.id = i.id;
END;
GO

-- ============================================================
-- 2. patients
-- ============================================================
CREATE TABLE patients (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,

    user_id INT NOT NULL UNIQUE,

    medical_record_number NVARCHAR(20) NOT NULL UNIQUE,

    emergency_contact_name NVARCHAR(100) NULL,
    emergency_contact_phone NVARCHAR(20) NULL,
    emergency_contact_relationship NVARCHAR(50) NULL,

    blood_type NVARCHAR(5) NOT NULL
        CONSTRAINT df_patients_blood_type DEFAULT 'UNKNOWN',

    allergies NVARCHAR(MAX) NULL,
    chronic_diseases NVARCHAR(MAX) NULL,
    notes NVARCHAR(MAX) NULL,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_patients_created_at DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_patients_updated_at DEFAULT SYSDATETIME(),

    CONSTRAINT fk_patients_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE NO ACTION,

    CONSTRAINT chk_patients_blood_type
        CHECK (
            blood_type IN (
                'A+', 'A-',
                'B+', 'B-',
                'AB+', 'AB-',
                'O+', 'O-',
                'UNKNOWN'
            )
        ),

    CONSTRAINT chk_patients_allergies_json
        CHECK (
            allergies IS NULL
            OR ISJSON(allergies) = 1
        ),

    CONSTRAINT chk_patients_chronic_json
        CHECK (
            chronic_diseases IS NULL
            OR ISJSON(chronic_diseases) = 1
        )
);
GO


CREATE TRIGGER trg_patients_updated
ON patients
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE p
    SET updated_at = SYSDATETIME()
    FROM patients p
    INNER JOIN inserted i
        ON p.id = i.id;
END;
GO
-- ============================================================
-- 3. hospitals
-- ============================================================
CREATE TABLE hospitals (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,

    name NVARCHAR(100) NOT NULL,
    code NVARCHAR(20) NOT NULL UNIQUE,

    address NVARCHAR(255) NOT NULL,
    phone NVARCHAR(20) NOT NULL,
    email NVARCHAR(100) NULL,
    website NVARCHAR(255) NULL,

    latitude DECIMAL(10,8) NULL,
    longitude DECIMAL(11,8) NULL,

    working_hours NVARCHAR(100) NULL,
    description NVARCHAR(MAX) NULL,
    logo_url NVARCHAR(255) NULL,

    is_active BIT NOT NULL
        CONSTRAINT df_hospitals_is_active DEFAULT 1,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_hospitals_created_at DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_hospitals_updated_at DEFAULT SYSDATETIME(),

    CONSTRAINT chk_hospitals_latitude
        CHECK (
            latitude IS NULL
            OR latitude BETWEEN -90 AND 90
        ),

    CONSTRAINT chk_hospitals_longitude
        CHECK (
            longitude IS NULL
            OR longitude BETWEEN -180 AND 180
        ),

    CONSTRAINT chk_hospitals_phone
        CHECK (
            phone NOT LIKE '%[^0-9+ ]%'
        ),

    CONSTRAINT chk_hospitals_email
        CHECK (
            email IS NULL
            OR email LIKE '%_@__%.__%'
        )
);
GO


CREATE INDEX idx_hospitals_name
ON hospitals(name);
GO

CREATE INDEX idx_hospitals_active
ON hospitals(is_active);
GO


CREATE TRIGGER trg_hospitals_updated
ON hospitals
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE h
    SET updated_at = SYSDATETIME()
    FROM hospitals h
    INNER JOIN inserted i
        ON h.id = i.id;
END;
GO
-- ============================================================
-- 4. departments
-- ============================================================
CREATE TABLE departments (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,

    hospital_id INT NOT NULL,

    name NVARCHAR(100) NOT NULL,
    code NVARCHAR(20) NOT NULL,

    description NVARCHAR(MAX) NULL,
    phone NVARCHAR(20) NULL,
    location NVARCHAR(255) NULL,

    is_active BIT NOT NULL
        CONSTRAINT df_departments_is_active DEFAULT 1,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_departments_created_at DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_departments_updated_at DEFAULT SYSDATETIME(),

    CONSTRAINT fk_departments_hospital
        FOREIGN KEY (hospital_id)
        REFERENCES hospitals(id)
        ON DELETE NO ACTION,

    CONSTRAINT uq_departments_hospital_code
        UNIQUE (hospital_id, code),

    CONSTRAINT uq_departments_hospital_name
        UNIQUE (hospital_id, name),

    CONSTRAINT chk_departments_phone
        CHECK (
            phone IS NULL
            OR phone NOT LIKE '%[^0-9+ ]%'
        )
);
GO


CREATE INDEX idx_departments_hospital
ON departments(hospital_id);
GO


CREATE TRIGGER trg_departments_updated
ON departments
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE d
    SET updated_at = SYSDATETIME()
    FROM departments d
    INNER JOIN inserted i
        ON d.id = i.id;
END;
GO 
-- ============================================================
-- 5. doctors
-- ============================================================
CREATE TABLE doctors (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,

    department_id INT NOT NULL,
    user_id INT NULL UNIQUE,

    full_name NVARCHAR(100) NOT NULL,
    specialty NVARCHAR(100) NOT NULL,
    title NVARCHAR(50) NULL,

    license_number NVARCHAR(50) NULL,

    experience_years INT NULL,

    phone NVARCHAR(20) NULL,
    email NVARCHAR(100) NULL,

    bio NVARCHAR(MAX) NULL,
    avatar_url NVARCHAR(255) NULL,

    is_active BIT NOT NULL
        CONSTRAINT df_doctors_is_active DEFAULT 1,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_doctors_created_at DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_doctors_updated_at DEFAULT SYSDATETIME(),

    CONSTRAINT fk_doctors_department
        FOREIGN KEY (department_id)
        REFERENCES departments(id)
        ON DELETE NO ACTION,

    CONSTRAINT fk_doctors_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE NO ACTION,

    CONSTRAINT uq_doctors_license
        UNIQUE (license_number),

    CONSTRAINT chk_doctors_experience
        CHECK (
            experience_years IS NULL
            OR experience_years >= 0
        ),

    CONSTRAINT chk_doctors_phone
        CHECK (
            phone IS NULL
            OR phone NOT LIKE '%[^0-9+ ]%'
        ),

    CONSTRAINT chk_doctors_email
        CHECK (
            email IS NULL
            OR email LIKE '%_@__%.__%'
        )
);
GO


CREATE INDEX idx_doctors_department
ON doctors(department_id);
GO

CREATE INDEX idx_doctors_name
ON doctors(full_name);
GO

CREATE INDEX idx_doctors_specialty
ON doctors(specialty);
GO


CREATE TRIGGER trg_doctors_updated
ON doctors
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE d
    SET updated_at = SYSDATETIME()
    FROM doctors d
    INNER JOIN inserted i
        ON d.id = i.id;
END;
GO
-- ============================================================
-- 6. doctor_schedules
-- ============================================================
CREATE TABLE doctor_schedules (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,

    doctor_id INT NOT NULL,

    day_of_week TINYINT NOT NULL,

    start_time TIME(0) NOT NULL,
    end_time TIME(0) NOT NULL,

    is_after_hours BIT NOT NULL
        CONSTRAINT df_schedule_after_hours DEFAULT 0,

    slot_duration_minutes INT NOT NULL
        CONSTRAINT df_schedule_slot_duration DEFAULT 15,

    max_patients_per_slot INT NOT NULL
        CONSTRAINT df_schedule_max_patients DEFAULT 1,

    is_active BIT NOT NULL
        CONSTRAINT df_schedule_is_active DEFAULT 1,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_schedule_created_at DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_schedule_updated_at DEFAULT SYSDATETIME(),

    CONSTRAINT fk_schedule_doctor
        FOREIGN KEY (doctor_id)
        REFERENCES doctors(id)
        ON DELETE NO ACTION,

    CONSTRAINT chk_schedule_day
        CHECK (day_of_week BETWEEN 1 AND 7),

    CONSTRAINT chk_schedule_time
        CHECK (start_time < end_time),

    CONSTRAINT chk_schedule_slot_duration
        CHECK (slot_duration_minutes BETWEEN 1 AND 1440),

    CONSTRAINT chk_schedule_max_patients
        CHECK (max_patients_per_slot >= 1)
);
GO


CREATE INDEX idx_schedule_doctor_day
ON doctor_schedules(doctor_id, day_of_week);
GO


CREATE TRIGGER trg_doctor_schedules_updated
ON doctor_schedules
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE s
    SET updated_at = SYSDATETIME()
    FROM doctor_schedules s
    INNER JOIN inserted i
        ON s.id = i.id;
END;
GO
-- ============================================================
-- 7. time_slots
-- ============================================================

CREATE TABLE time_slots (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,

    schedule_id INT NOT NULL,

    slot_time TIME(0) NOT NULL,

    booked_count INT NOT NULL
        CONSTRAINT df_timeslot_booked_count DEFAULT 0,

    is_available BIT NOT NULL
        CONSTRAINT df_timeslot_is_available DEFAULT 1,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_timeslot_created_at DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_timeslot_updated_at DEFAULT SYSDATETIME(),

    CONSTRAINT fk_timeslot_schedule
        FOREIGN KEY (schedule_id)
        REFERENCES doctor_schedules(id)
        ON DELETE NO ACTION,

    CONSTRAINT uq_timeslot_schedule_time
        UNIQUE (schedule_id, slot_time),

    CONSTRAINT chk_timeslot_booked
        CHECK (booked_count >= 0)
);
GO


CREATE TRIGGER trg_time_slots_updated
ON time_slots
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE t
    SET updated_at = SYSDATETIME()
    FROM time_slots t
    INNER JOIN inserted i
        ON t.id = i.id;
END;
GO
-- ============================================================
-- 8. appointment_services
-- ============================================================
CREATE TABLE appointment_services (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,

    name NVARCHAR(50) NOT NULL,
    description NVARCHAR(255) NULL,

    price DECIMAL(10,2) NOT NULL
        CONSTRAINT df_service_price DEFAULT 0,

    is_vip BIT NOT NULL
        CONSTRAINT df_service_vip DEFAULT 0,

    is_active BIT NOT NULL
        CONSTRAINT df_service_active DEFAULT 1,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_service_created_at DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_service_updated_at DEFAULT SYSDATETIME(),

    CONSTRAINT uq_service_name
        UNIQUE (name),

    CONSTRAINT chk_service_price
        CHECK (price >= 0)
);
GO


CREATE TRIGGER trg_appointment_services_updated
ON appointment_services
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE a
    SET updated_at = SYSDATETIME()
    FROM appointment_services a
    INNER JOIN inserted i
        ON a.id = i.id;
END;
GO
-- ============================================================
-- 9. appointments
-- ============================================================
CREATE TABLE appointments (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,

    patient_id INT NOT NULL,
    time_slot_id INT NOT NULL,
    service_id INT NOT NULL,

    appointment_date DATE NOT NULL,

    status NVARCHAR(20) NOT NULL
        CONSTRAINT df_appointments_status DEFAULT 'PENDING',

    notes NVARCHAR(MAX) NULL,

    canceled_at DATETIME2 NULL,
    cancel_reason NVARCHAR(255) NULL,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_appointments_created_at DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_appointments_updated_at DEFAULT SYSDATETIME(),

    CONSTRAINT fk_appointment_patient
        FOREIGN KEY (patient_id)
        REFERENCES patients(id)
        ON DELETE NO ACTION,

    CONSTRAINT fk_appointment_timeslot
        FOREIGN KEY (time_slot_id)
        REFERENCES time_slots(id)
        ON DELETE NO ACTION,

    CONSTRAINT fk_appointment_service
        FOREIGN KEY (service_id)
        REFERENCES appointment_services(id)
        ON DELETE NO ACTION,

    CONSTRAINT chk_appointment_status
        CHECK (
            status IN (
                'PENDING',
                'CONFIRMED',
                'CANCELLED',
                'COMPLETED'
            )
        )
);
GO

CREATE INDEX idx_appointments_patient_date
ON appointments(patient_id, appointment_date);
GO

CREATE INDEX idx_appointments_slot_status
ON appointments(time_slot_id, status);
GO

CREATE INDEX idx_appointments_date_status
ON appointments(appointment_date, status);
GO

CREATE TRIGGER trg_appointments_updated
ON appointments
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE a
    SET updated_at = SYSDATETIME()
    FROM appointments a
    INNER JOIN inserted i
        ON a.id = i.id;
END;
GO
-- ============================================================
-- 10. room_types
-- ============================================================
CREATE TABLE room_types (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,

    name NVARCHAR(50) NOT NULL,

    description NVARCHAR(255) NULL,

    is_vip BIT NOT NULL
        CONSTRAINT df_room_type_vip DEFAULT 0,

    is_icu BIT NOT NULL
        CONSTRAINT df_room_type_icu DEFAULT 0,

    requires_approval BIT NOT NULL
        CONSTRAINT df_room_type_requires_approval DEFAULT 0,

    base_price DECIMAL(10,2) NOT NULL
        CONSTRAINT df_room_type_base_price DEFAULT 0,

    amenities NVARCHAR(MAX) NULL,

    is_active BIT NOT NULL
        CONSTRAINT df_room_type_active DEFAULT 1,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_room_type_created_at DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_room_type_updated_at DEFAULT SYSDATETIME(),

    CONSTRAINT uq_room_type_name
        UNIQUE (name),

    CONSTRAINT chk_room_type_price
        CHECK (base_price >= 0),

    CONSTRAINT chk_room_type_amenities_json
        CHECK (
            amenities IS NULL
            OR ISJSON(amenities) = 1
        )
);
GO


CREATE TRIGGER trg_room_types_updated
ON room_types
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE r
    SET updated_at = SYSDATETIME()
    FROM room_types r
    INNER JOIN inserted i
        ON r.id = i.id;
END;
GO

-- ============================================================
-- 11. rooms
-- ============================================================
CREATE TABLE rooms (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,

    hospital_id INT NOT NULL,
    room_type_id INT NOT NULL,

    room_number NVARCHAR(20) NOT NULL,
    floor INT NOT NULL,

    capacity INT NOT NULL
        CONSTRAINT df_room_capacity DEFAULT 1,

    current_occupancy INT NOT NULL
        CONSTRAINT df_room_current_occupancy DEFAULT 0,

    status NVARCHAR(20) NOT NULL
        CONSTRAINT df_room_status DEFAULT 'AVAILABLE',

    description NVARCHAR(255) NULL,

    is_active BIT NOT NULL
        CONSTRAINT df_room_active DEFAULT 1,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_room_created_at DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_room_updated_at DEFAULT SYSDATETIME(),

    CONSTRAINT fk_room_hospital
        FOREIGN KEY (hospital_id)
        REFERENCES hospitals(id)
        ON DELETE NO ACTION,

    CONSTRAINT fk_room_type
        FOREIGN KEY (room_type_id)
        REFERENCES room_types(id)
        ON DELETE NO ACTION,

    CONSTRAINT chk_room_capacity
        CHECK (capacity >= 1),

    CONSTRAINT chk_room_occupancy
        CHECK (
            current_occupancy >= 0
            AND current_occupancy <= capacity
        ),

    CONSTRAINT chk_room_status
        CHECK (
            status IN (
                'AVAILABLE',
                'RESERVED',
                'OCCUPIED',
                'MAINTENANCE',
                'UNAVAILABLE'
            )
        ),

    CONSTRAINT uq_room_hospital_number
        UNIQUE (hospital_id, room_number)
);
GO
CREATE INDEX idx_rooms_room_type
ON rooms(room_type_id);
GO

CREATE INDEX idx_rooms_status
ON rooms(status);
GO

CREATE INDEX idx_rooms_floor
ON rooms(hospital_id, floor);
GO

CREATE TRIGGER trg_rooms_updated
ON rooms
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE r
    SET updated_at = SYSDATETIME()
    FROM rooms r
    INNER JOIN inserted i
        ON r.id = i.id;
END;
GO
-- ============================================================
-- 12. room_beds
-- ============================================================
CREATE TABLE room_beds (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,

    room_id INT NOT NULL,

    bed_number NVARCHAR(10) NOT NULL,

    status NVARCHAR(20) NOT NULL
        CONSTRAINT df_room_beds_status DEFAULT 'AVAILABLE',

    is_active BIT NOT NULL
        CONSTRAINT df_room_beds_active DEFAULT 1,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_room_beds_created_at DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_room_beds_updated_at DEFAULT SYSDATETIME(),

    CONSTRAINT fk_bed_room
        FOREIGN KEY (room_id)
        REFERENCES rooms(id)
        ON DELETE NO ACTION,

    CONSTRAINT uq_bed_room_number
        UNIQUE (room_id, bed_number),

    CONSTRAINT chk_bed_status
        CHECK (
            status IN (
                'AVAILABLE',
                'OCCUPIED',
                'MAINTENANCE'
            )
        )
);
GO

CREATE INDEX idx_room_beds_status
ON room_beds(status);
GO

CREATE TRIGGER trg_room_beds_updated
ON room_beds
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE b
    SET updated_at = SYSDATETIME()
    FROM room_beds b
    INNER JOIN inserted i
        ON b.id = i.id;
END;
GO

-- ============================================================
-- 14. room_registrations
-- ============================================================
CREATE TABLE room_registrations (
    id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,

    patient_id INT NOT NULL,

    room_id INT NULL,
    bed_id INT NULL,

    registration_date DATE NOT NULL,

    expected_checkin_date DATE NULL,
    expected_checkout_date DATE NULL,

    status NVARCHAR(20) NOT NULL
        CONSTRAINT df_room_registration_status
        DEFAULT 'PENDING',

    notes NVARCHAR(MAX) NULL,

    approved_by INT NULL,
    approved_at DATETIME2 NULL,

    checked_in_at DATETIME2 NULL,
    checked_out_at DATETIME2 NULL,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_room_registration_created_at
        DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_room_registration_updated_at
        DEFAULT SYSDATETIME(),

    CONSTRAINT fk_registration_patient
        FOREIGN KEY (patient_id)
        REFERENCES patients(id)
        ON DELETE NO ACTION,

    CONSTRAINT fk_registration_room
        FOREIGN KEY (room_id)
        REFERENCES rooms(id)
        ON DELETE NO ACTION,

    CONSTRAINT fk_registration_bed
        FOREIGN KEY (bed_id)
        REFERENCES room_beds(id)
        ON DELETE NO ACTION,

    CONSTRAINT fk_registration_approved_by
        FOREIGN KEY (approved_by)
        REFERENCES users(id)
        ON DELETE NO ACTION,

    CONSTRAINT chk_registration_room_bed
        CHECK (
            bed_id IS NULL
            OR room_id IS NOT NULL
        ),

    CONSTRAINT chk_registration_dates
        CHECK (
            expected_checkout_date IS NULL
            OR expected_checkin_date IS NULL
            OR expected_checkout_date >= expected_checkin_date
        ),

    CONSTRAINT chk_registration_checkin_checkout
        CHECK (
            checked_out_at IS NULL
            OR checked_in_at IS NULL
            OR checked_out_at >= checked_in_at
        ),

    CONSTRAINT chk_registration_status
        CHECK (
            status IN (
                'PENDING',
                'APPROVED',
                'REJECTED',
                'CANCELLED',
                'CHECKED_IN',
                'CHECKED_OUT'
            )
        )
);
GO
CREATE INDEX idx_registration_patient
ON room_registrations(patient_id);
GO

CREATE INDEX idx_registration_room
ON room_registrations(room_id);
GO

CREATE INDEX idx_registration_bed
ON room_registrations(bed_id);
GO

CREATE INDEX idx_registration_status
ON room_registrations(status);
GO

CREATE INDEX idx_registration_date
ON room_registrations(registration_date);
GO
CREATE UNIQUE INDEX ux_registration_active_bed
ON room_registrations(bed_id)
WHERE bed_id IS NOT NULL
  AND status IN ('APPROVED', 'CHECKED_IN');
GO
CREATE TRIGGER trg_room_registrations_updated
ON room_registrations
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE r
    SET updated_at = SYSDATETIME()
    FROM room_registrations r
    INNER JOIN inserted i
        ON r.id = i.id;
END;
GO
-- ============================================================
-- 15. medical_tests
-- ============================================================
CREATE TABLE medical_tests (
    id INT NOT NULL IDENTITY(1,1) PRIMARY KEY,

    code NVARCHAR(20) NOT NULL,
    name NVARCHAR(100) NOT NULL,

    description NVARCHAR(255) NULL,

    price DECIMAL(10,2) NOT NULL
        CONSTRAINT df_medical_tests_price
        DEFAULT 0,

    preparation_notes NVARCHAR(MAX) NULL,

    is_active BIT NOT NULL
        CONSTRAINT df_medical_tests_active
        DEFAULT 1,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_medical_tests_created_at
        DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_medical_tests_updated_at
        DEFAULT SYSDATETIME(),

    CONSTRAINT uq_medical_tests_code
        UNIQUE (code),

    CONSTRAINT uq_medical_tests_name
        UNIQUE (name),

    CONSTRAINT chk_medical_tests_name
        CHECK (LEN(LTRIM(RTRIM(name))) > 0),

    CONSTRAINT chk_medical_tests_code
        CHECK (LEN(LTRIM(RTRIM(code))) > 0),

    CONSTRAINT chk_medical_tests_price
        CHECK (price >= 0)
);
GO
CREATE TRIGGER trg_medical_tests_updated
ON medical_tests
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(updated_at)
        RETURN;

    UPDATE m
    SET updated_at = SYSDATETIME()
    FROM medical_tests m
    INNER JOIN inserted i
        ON m.id = i.id;
END;
GO
-- ============================================================
-- 16. test_appointments
-- ============================================================
CREATE TABLE test_appointments (
    id INT NOT NULL IDENTITY(1,1) PRIMARY KEY,

    patient_id INT NOT NULL,
    doctor_id INT NULL,
    test_id INT NOT NULL,

    appointment_date DATE NOT NULL,
    appointment_time TIME(0) NOT NULL,

    price_at_booking DECIMAL(10,2) NOT NULL,

    status NVARCHAR(20) NOT NULL DEFAULT 'PENDING',

    result NVARCHAR(MAX) NULL,
    notes NVARCHAR(MAX) NULL,

    created_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),
    updated_at DATETIME2 NOT NULL DEFAULT SYSDATETIME(),

    CONSTRAINT fk_test_appointment_patient
        FOREIGN KEY (patient_id)
        REFERENCES patients(id),

    CONSTRAINT fk_test_appointment_doctor
        FOREIGN KEY (doctor_id)
        REFERENCES doctors(id),

    CONSTRAINT fk_test_appointment_test
        FOREIGN KEY (test_id)
        REFERENCES medical_tests(id),

    CONSTRAINT chk_test_appointment_price
        CHECK (price_at_booking >= 0),

    CONSTRAINT chk_test_appointment_status
        CHECK (
            status IN (
                'PENDING',
                'SAMPLED',
                'PROCESSING',
                'COMPLETED',
                'CANCELLED'
            )
        )
);
GO
--index
CREATE INDEX idx_test_appointment_patient
ON test_appointments(patient_id);
GO

CREATE INDEX idx_test_appointment_doctor
ON test_appointments(doctor_id);
GO

CREATE INDEX idx_test_appointment_test
ON test_appointments(test_id);
GO

CREATE INDEX idx_test_appointment_date
ON test_appointments(appointment_date);
GO

CREATE INDEX idx_test_appointment_status
ON test_appointments(status);
GO
-- chống trùng lịch 
CREATE UNIQUE INDEX ux_test_appointment_schedule
ON test_appointments(
    patient_id,
    test_id,
    appointment_date,
    appointment_time
)
WHERE status <> 'CANCELLED';
GO
--trigger 
CREATE TRIGGER trg_test_appointments_updated
ON test_appointments
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(updated_at)
        RETURN;

    UPDATE t
    SET updated_at = SYSDATETIME()
    FROM test_appointments t
    INNER JOIN inserted i
        ON t.id = i.id;
END;
GO
-- ============================================================
-- 17. insurance
-- ============================================================
CREATE TABLE insurance (
    id INT NOT NULL IDENTITY(1,1) PRIMARY KEY,

    patient_id INT NOT NULL,
    card_number NVARCHAR(50) NOT NULL,

    expiry_date DATE NULL,
    registered_place NVARCHAR(255) NULL,

    status NVARCHAR(20) NOT NULL
        CONSTRAINT df_insurance_status
        DEFAULT 'ACTIVE',

    notes NVARCHAR(MAX) NULL,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_insurance_created_at
        DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_insurance_updated_at
        DEFAULT SYSDATETIME(),

    CONSTRAINT fk_insurance_patient
        FOREIGN KEY (patient_id)
        REFERENCES patients(id)
        ON DELETE NO ACTION,

    CONSTRAINT uq_insurance_patient
        UNIQUE (patient_id),

    CONSTRAINT uq_insurance_card_number
        UNIQUE (card_number),

    CONSTRAINT chk_insurance_card_number
        CHECK (LEN(LTRIM(RTRIM(card_number))) > 0),

    CONSTRAINT chk_insurance_status
        CHECK (
            status IN (
                'ACTIVE',
                'EXPIRED',
                'SUSPENDED'
            )
        )
);
GO
---Trigger
CREATE TRIGGER trg_insurance_updated
ON insurance
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(updated_at)
        RETURN;

    UPDATE i
    SET updated_at = SYSDATETIME()
    FROM insurance i
    INNER JOIN inserted ins
        ON i.id = ins.id;
END;
GO
-- ============================================================
-- 18. notifications
-- ============================================================
CREATE TABLE notifications (
    id INT NOT NULL IDENTITY(1,1) PRIMARY KEY,

    user_id INT NOT NULL,

    title NVARCHAR(255) NOT NULL,
    body NVARCHAR(MAX) NOT NULL,

    data_json NVARCHAR(MAX) NULL,

    type NVARCHAR(50) NOT NULL
        CONSTRAINT df_notifications_type
        DEFAULT 'GENERAL',

    is_read BIT NOT NULL
        CONSTRAINT df_notifications_is_read
        DEFAULT 0,

    read_at DATETIME2 NULL,

    sent_at DATETIME2 NULL,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_notifications_created_at
        DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_notifications_updated_at
        DEFAULT SYSDATETIME(),

    CONSTRAINT fk_notification_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE NO ACTION,

    CONSTRAINT chk_notification_type
        CHECK (
            type IN (
                'GENERAL',
                'APPOINTMENT_REMINDER',
                'ROOM_REGISTRATION',
                'TEST_RESULT',
                'SYSTEM'
            )
        ),

    CONSTRAINT chk_notification_data_json
        CHECK (
            data_json IS NULL
            OR ISJSON(data_json) = 1
        ),

    CONSTRAINT chk_notification_read
        CHECK (
            (is_read = 0 AND read_at IS NULL)
            OR
            (is_read = 1 AND read_at IS NOT NULL)
        )
);
GO
--index
CREATE INDEX idx_notification_user
ON notifications(user_id);
GO

CREATE INDEX idx_notification_user_read
ON notifications(user_id, is_read, created_at DESC);
GO

CREATE INDEX idx_notification_type
ON notifications(type);
GO

CREATE INDEX idx_notification_sent
ON notifications(sent_at)
WHERE sent_at IS NULL;
GO
---trigger 
CREATE TRIGGER trg_notifications_updated
ON notifications
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(updated_at)
        RETURN;

    UPDATE n
    SET updated_at = SYSDATETIME()
    FROM notifications n
    INNER JOIN inserted i
        ON n.id = i.id;
END;
GO
-- ============================================================
-- 19. news
-- ============================================================
CREATE TABLE news (
    id INT NOT NULL IDENTITY(1,1) PRIMARY KEY,

    hospital_id INT NOT NULL,

    title NVARCHAR(255) NOT NULL,
    content NVARCHAR(MAX) NOT NULL,
    summary NVARCHAR(500) NULL,

    category NVARCHAR(50) NULL,
    image_url NVARCHAR(255) NULL,

    published_at DATETIME2 NULL,

    is_published BIT NOT NULL
        CONSTRAINT df_news_is_published
        DEFAULT 0,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_news_created_at
        DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_news_updated_at
        DEFAULT SYSDATETIME(),

    CONSTRAINT fk_news_hospital
        FOREIGN KEY (hospital_id)
        REFERENCES hospitals(id),

    CONSTRAINT chk_news_title
        CHECK (LEN(LTRIM(RTRIM(title))) > 0),

    CONSTRAINT chk_news_content
        CHECK (LEN(LTRIM(RTRIM(content))) > 0)
);
GO
--index
CREATE INDEX idx_news_hospital_published
ON news(hospital_id, is_published, published_at DESC);
GO
CREATE INDEX idx_news_category
ON news(category);
GO
--trigger 
CREATE TRIGGER trg_news_updated
ON news
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(updated_at)
        RETURN;

    UPDATE n
    SET updated_at = SYSDATETIME()
    FROM news n
    INNER JOIN inserted i
        ON n.id = i.id;
END;
GO
-- ============================================================
-- 20. duty_schedules
-- ============================================================
CREATE TABLE duty_schedules (
    id INT NOT NULL IDENTITY(1,1) PRIMARY KEY,

    doctor_id INT NOT NULL,

    duty_date DATE NOT NULL,

    shift NVARCHAR(10) NOT NULL,

    notes NVARCHAR(255) NULL,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_duty_created_at
        DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_duty_updated_at
        DEFAULT SYSDATETIME(),

    CONSTRAINT fk_duty_doctor
        FOREIGN KEY (doctor_id)
        REFERENCES doctors(id),

    CONSTRAINT chk_duty_shift
        CHECK (
            shift IN (
                'MORNING',
                'AFTERNOON',
                'NIGHT'
            )
        ),

    CONSTRAINT uq_duty_doctor_shift
        UNIQUE (doctor_id, duty_date, shift)
);
GO
---index
CREATE INDEX idx_duty_date
ON duty_schedules(duty_date);
GO
CREATE INDEX idx_duty_doctor_date
ON duty_schedules(doctor_id, duty_date);
GO
--trigger 
CREATE TRIGGER trg_duty_schedules_updated
ON duty_schedules
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(updated_at)
        RETURN;

    UPDATE d
    SET updated_at = SYSDATETIME()
    FROM duty_schedules d
    INNER JOIN inserted i
        ON d.id = i.id;
END;
GO
-- ============================================================
-- 21. emergency_contacts
-- ============================================================
CREATE TABLE emergency_contacts (
    id INT NOT NULL IDENTITY(1,1) PRIMARY KEY,

    hospital_id INT NOT NULL,

    name NVARCHAR(100) NOT NULL,
    phone NVARCHAR(20) NOT NULL,
    description NVARCHAR(255) NULL,

    priority TINYINT NOT NULL
        CONSTRAINT df_emergency_priority
        DEFAULT 1,

    is_active BIT NOT NULL
        CONSTRAINT df_emergency_active
        DEFAULT 1,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_emergency_created_at
        DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_emergency_updated_at
        DEFAULT SYSDATETIME(),

    CONSTRAINT fk_emergency_hospital
        FOREIGN KEY (hospital_id)
        REFERENCES hospitals(id),

    CONSTRAINT chk_emergency_name
        CHECK (LEN(LTRIM(RTRIM(name))) > 0),

    CONSTRAINT chk_emergency_phone
        CHECK (LEN(LTRIM(RTRIM(phone))) > 0),

    CONSTRAINT chk_emergency_priority
        CHECK (priority >= 1)
);
GO
--index
CREATE INDEX idx_emergency_hospital_active_priority
ON emergency_contacts(
    hospital_id,
    is_active,
    priority
);
GO
---trigger 
CREATE TRIGGER trg_emergency_contacts_updated
ON emergency_contacts
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(updated_at)
        RETURN;

    UPDATE e
    SET updated_at = SYSDATETIME()
    FROM emergency_contacts e
    INNER JOIN inserted i
        ON e.id = i.id;
END;
GO
-- ============================================================
-- 22. hospital_maps
-- ============================================================
CREATE TABLE hospital_maps (
    id INT NOT NULL IDENTITY(1,1) PRIMARY KEY,

    hospital_id INT NOT NULL,

    floor INT NOT NULL,

    map_name NVARCHAR(100) NOT NULL,

    map_image_url NVARCHAR(255) NOT NULL,

    description NVARCHAR(255) NULL,

    is_active BIT NOT NULL
        CONSTRAINT df_hospital_maps_active
        DEFAULT 1,

    created_at DATETIME2 NOT NULL
        CONSTRAINT df_hospital_maps_created_at
        DEFAULT SYSDATETIME(),

    updated_at DATETIME2 NOT NULL
        CONSTRAINT df_hospital_maps_updated_at
        DEFAULT SYSDATETIME(),

    CONSTRAINT fk_map_hospital
        FOREIGN KEY (hospital_id)
        REFERENCES hospitals(id),

    CONSTRAINT chk_map_name
        CHECK (LEN(LTRIM(RTRIM(map_name))) > 0),

    CONSTRAINT chk_map_image_url
        CHECK (LEN(LTRIM(RTRIM(map_image_url))) > 0)
);
GO
--index
CREATE INDEX idx_map_hospital_active_floor
ON hospital_maps(hospital_id, is_active, floor);
GO
--trigger 
CREATE TRIGGER trg_hospital_maps_updated
ON hospital_maps
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;

    IF UPDATE(updated_at)
        RETURN;

    UPDATE m
    SET updated_at = SYSDATETIME()
    FROM hospital_maps m
    INNER JOIN inserted i
        ON m.id = i.id;
END;
GO