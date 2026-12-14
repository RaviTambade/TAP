CREATE DATABASE IF NOT EXISTS tflmentor_attendance
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE tflmentor_attendance;

CREATE TABLE students (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    external_user_id VARCHAR(191) NULL,
    student_code VARCHAR(50) NOT NULL,
    display_name VARCHAR(200) NOT NULL,
    email VARCHAR(254) NULL,
    status ENUM('active', 'inactive', 'withdrawn') NOT NULL DEFAULT 'active',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_attendance_students_external_user (external_user_id),
    UNIQUE KEY uq_attendance_students_code (student_code),
    UNIQUE KEY uq_attendance_students_email (email)
) ENGINE = InnoDB;

CREATE TABLE mentors (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    external_user_id VARCHAR(191) NULL,
    display_name VARCHAR(200) NOT NULL,
    email VARCHAR(254) NULL,
    status ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    PRIMARY KEY (id),
    UNIQUE KEY uq_attendance_mentors_external_user (external_user_id),
    UNIQUE KEY uq_attendance_mentors_email (email)
) ENGINE = InnoDB;

CREATE TABLE batches (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    batch_code VARCHAR(50) NOT NULL,
    name VARCHAR(200) NOT NULL,
    starts_on DATE NULL,
    ends_on DATE NULL,
    status ENUM('planned', 'active', 'completed', 'cancelled')
        NOT NULL DEFAULT 'planned',
    PRIMARY KEY (id),
    UNIQUE KEY uq_attendance_batches_code (batch_code),
    CONSTRAINT chk_attendance_batch_dates
        CHECK (ends_on IS NULL OR starts_on IS NULL OR ends_on >= starts_on)
) ENGINE = InnoDB;

CREATE TABLE enrollments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NOT NULL,
    enrolled_at DATE NOT NULL,
    ended_at DATE NULL,
    status ENUM('active', 'completed', 'withdrawn', 'transferred')
        NOT NULL DEFAULT 'active',
    PRIMARY KEY (id),
    UNIQUE KEY uq_enrollments_id_batch (id, batch_id),
    KEY ix_enrollments_batch_status (batch_id, status),
    KEY ix_enrollments_student_dates (student_id, enrolled_at, ended_at),
    CONSTRAINT chk_enrollment_dates CHECK (ended_at IS NULL OR ended_at >= enrolled_at),
    CONSTRAINT fk_enrollments_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_enrollments_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE attendance_policies (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    policy_code VARCHAR(50) NOT NULL,
    version_number INT UNSIGNED NOT NULL DEFAULT 1,
    name VARCHAR(150) NOT NULL,
    reporting_time TIME NOT NULL,
    grace_period_minutes SMALLINT UNSIGNED NOT NULL DEFAULT 10,
    late_counts_as_attended BOOLEAN NOT NULL DEFAULT TRUE,
    include_excused_in_denominator BOOLEAN NOT NULL DEFAULT TRUE,
    allow_partial_session BOOLEAN NOT NULL DEFAULT FALSE,
    require_session_finalization BOOLEAN NOT NULL DEFAULT TRUE,
    status ENUM('draft', 'active', 'retired') NOT NULL DEFAULT 'draft',
    created_by_mentor_id BIGINT UNSIGNED NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_attendance_policies_code_version (policy_code, version_number),
    CONSTRAINT fk_attendance_policies_creator
        FOREIGN KEY (created_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE batch_policy_assignments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    batch_id BIGINT UNSIGNED NOT NULL,
    policy_id BIGINT UNSIGNED NOT NULL,
    effective_from DATE NOT NULL,
    effective_until DATE NULL,
    assigned_by_mentor_id BIGINT UNSIGNED NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_batch_policy_start (batch_id, effective_from),
    KEY ix_batch_policy_effective (batch_id, effective_from, effective_until),
    CONSTRAINT chk_batch_policy_dates
        CHECK (effective_until IS NULL OR effective_until >= effective_from),
    CONSTRAINT fk_batch_policy_assignments_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_batch_policy_assignments_policy
        FOREIGN KEY (policy_id) REFERENCES attendance_policies (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_batch_policy_assignments_mentor
        FOREIGN KEY (assigned_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE attendance_sessions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    batch_id BIGINT UNSIGNED NOT NULL,
    policy_id BIGINT UNSIGNED NOT NULL,
    session_date DATE NOT NULL,
    session_name VARCHAR(150) NOT NULL,
    session_type VARCHAR(100) NULL,
    starts_at DATETIME(3) NOT NULL,
    ends_at DATETIME(3) NOT NULL,
    grace_period_minutes SMALLINT UNSIGNED NOT NULL,
    time_zone VARCHAR(64) NOT NULL DEFAULT 'UTC',
    status ENUM('scheduled', 'open', 'finalized', 'cancelled')
        NOT NULL DEFAULT 'scheduled',
    created_by_mentor_id BIGINT UNSIGNED NULL,
    finalized_by_mentor_id BIGINT UNSIGNED NULL,
    finalized_at DATETIME(3) NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_attendance_sessions_id_batch (id, batch_id),
    UNIQUE KEY uq_attendance_sessions_batch_date_name (batch_id, session_date, session_name),
    KEY ix_attendance_sessions_batch_date (batch_id, session_date, status),
    CONSTRAINT chk_attendance_session_times CHECK (ends_at > starts_at),
    CONSTRAINT chk_attendance_session_date
        CHECK (DATE(starts_at) = session_date AND DATE(ends_at) = session_date),
    CONSTRAINT chk_attendance_session_finalized
        CHECK (status <> 'finalized' OR (finalized_by_mentor_id IS NOT NULL AND finalized_at IS NOT NULL)),
    CONSTRAINT fk_attendance_sessions_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_attendance_sessions_policy
        FOREIGN KEY (policy_id) REFERENCES attendance_policies (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_attendance_sessions_creator
        FOREIGN KEY (created_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_attendance_sessions_finalizer
        FOREIGN KEY (finalized_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE leave_requests (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    enrollment_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NOT NULL,
    request_code VARCHAR(50) NOT NULL,
    starts_on DATE NOT NULL,
    ends_on DATE NOT NULL,
    reason_category ENUM(
        'medical', 'family_emergency', 'college_exam',
        'personal_commitment', 'official_activity', 'other'
    ) NOT NULL,
    reason_description TEXT NOT NULL,
    supporting_reference VARCHAR(2048) NULL,
    status ENUM('pending', 'approved', 'rejected', 'withdrawn')
        NOT NULL DEFAULT 'pending',
    submitted_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_leave_requests_code (request_code),
    UNIQUE KEY uq_leave_requests_id_enrollment (id, enrollment_id),
    KEY ix_leave_requests_enrollment_dates (enrollment_id, starts_on, ends_on),
    CONSTRAINT chk_leave_request_dates CHECK (ends_on >= starts_on),
    CONSTRAINT fk_leave_requests_enrollment_batch
        FOREIGN KEY (enrollment_id, batch_id) REFERENCES enrollments (id, batch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE leave_request_decisions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    leave_request_id BIGINT UNSIGNED NOT NULL,
    decided_by_mentor_id BIGINT UNSIGNED NOT NULL,
    decision ENUM('approved', 'rejected', 'changes_requested') NOT NULL,
    decision_notes TEXT NULL,
    decided_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_leave_decisions_id_request (id, leave_request_id),
    KEY ix_leave_request_decisions_request_date (leave_request_id, decided_at),
    CONSTRAINT fk_leave_request_decisions_request
        FOREIGN KEY (leave_request_id) REFERENCES leave_requests (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_leave_request_decisions_mentor
        FOREIGN KEY (decided_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE approved_leave_sessions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    leave_request_id BIGINT UNSIGNED NOT NULL,
    leave_decision_id BIGINT UNSIGNED NOT NULL,
    enrollment_id BIGINT UNSIGNED NOT NULL,
    session_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NOT NULL,
    approved_by_mentor_id BIGINT UNSIGNED NOT NULL,
    approved_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_approved_leave_session (leave_request_id, session_id),
    UNIQUE KEY uq_approved_leave_session_id_record (id, session_id, enrollment_id),
    CONSTRAINT fk_approved_leave_sessions_request_enrollment
        FOREIGN KEY (leave_request_id, enrollment_id)
        REFERENCES leave_requests (id, enrollment_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_approved_leave_sessions_decision
        FOREIGN KEY (leave_decision_id, leave_request_id)
        REFERENCES leave_request_decisions (id, leave_request_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_approved_leave_sessions_enrollment_batch
        FOREIGN KEY (enrollment_id, batch_id) REFERENCES enrollments (id, batch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_approved_leave_sessions_session_batch
        FOREIGN KEY (session_id, batch_id) REFERENCES attendance_sessions (id, batch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_approved_leave_sessions_mentor
        FOREIGN KEY (approved_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE attendance_records (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    session_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NOT NULL,
    enrollment_id BIGINT UNSIGNED NOT NULL,
    status ENUM('pending', 'present', 'late', 'excused', 'absent')
        NOT NULL DEFAULT 'pending',
    arrival_at DATETIME(3) NULL,
    departure_at DATETIME(3) NULL,
    leave_session_id BIGINT UNSIGNED NULL,
    remarks TEXT NULL,
    recorded_by_mentor_id BIGINT UNSIGNED NULL,
    recorded_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_attendance_record_session_enrollment (session_id, enrollment_id),
    UNIQUE KEY uq_attendance_records_id_session_enrollment (id, session_id, enrollment_id),
    KEY ix_attendance_records_session_status (session_id, status),
    KEY ix_attendance_records_enrollment_status (enrollment_id, status),
    CONSTRAINT chk_attendance_record_times
        CHECK (departure_at IS NULL OR arrival_at IS NULL OR departure_at >= arrival_at),
    CONSTRAINT chk_attendance_record_excuse
        CHECK (
            (status = 'excused' AND leave_session_id IS NOT NULL)
            OR (status <> 'excused' AND leave_session_id IS NULL)
        ),
    CONSTRAINT fk_attendance_records_session_batch
        FOREIGN KEY (session_id, batch_id) REFERENCES attendance_sessions (id, batch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_attendance_records_enrollment_batch
        FOREIGN KEY (enrollment_id, batch_id) REFERENCES enrollments (id, batch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_attendance_records_approved_leave
        FOREIGN KEY (leave_session_id, session_id, enrollment_id)
        REFERENCES approved_leave_sessions (id, session_id, enrollment_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_attendance_records_mentor
        FOREIGN KEY (recorded_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE attendance_corrections (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    attendance_record_id BIGINT UNSIGNED NOT NULL,
    corrected_by_mentor_id BIGINT UNSIGNED NOT NULL,
    previous_status ENUM('pending', 'present', 'late', 'excused', 'absent') NOT NULL,
    new_status ENUM('pending', 'present', 'late', 'excused', 'absent') NOT NULL,
    previous_arrival_at DATETIME(3) NULL,
    new_arrival_at DATETIME(3) NULL,
    previous_departure_at DATETIME(3) NULL,
    new_departure_at DATETIME(3) NULL,
    correction_reason TEXT NOT NULL,
    corrected_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_attendance_corrections_record (attendance_record_id, corrected_at),
    CONSTRAINT chk_attendance_correction_changed
        CHECK (previous_status <> new_status
            OR NOT (previous_arrival_at <=> new_arrival_at)
            OR NOT (previous_departure_at <=> new_departure_at)),
    CONSTRAINT fk_attendance_corrections_record
        FOREIGN KEY (attendance_record_id) REFERENCES attendance_records (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_attendance_corrections_mentor
        FOREIGN KEY (corrected_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE attendance_record_history (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    attendance_record_id BIGINT UNSIGNED NOT NULL,
    changed_by_mentor_id BIGINT UNSIGNED NULL,
    old_status ENUM('pending', 'present', 'late', 'excused', 'absent') NULL,
    new_status ENUM('pending', 'present', 'late', 'excused', 'absent') NOT NULL,
    event_type ENUM('created', 'marked', 'submitted', 'corrected', 'finalized')
        NOT NULL,
    change_reason TEXT NULL,
    occurred_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_attendance_record_history_record (attendance_record_id, occurred_at),
    CONSTRAINT fk_attendance_record_history_record
        FOREIGN KEY (attendance_record_id) REFERENCES attendance_records (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_attendance_record_history_mentor
        FOREIGN KEY (changed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE attendance_insights (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NOT NULL,
    insight_type ENUM(
        'repeated_late_arrivals', 'declining_attendance',
        'frequent_absences', 'session_pattern', 'other'
    ) NOT NULL,
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    insight_text TEXT NOT NULL,
    supporting_data JSON NULL,
    status ENUM('pending_review', 'reviewed', 'dismissed', 'action_created')
        NOT NULL DEFAULT 'pending_review',
    reviewed_by_mentor_id BIGINT UNSIGNED NULL,
    reviewed_at DATETIME(3) NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_attendance_insights_student_status (student_id, status, created_at),
    CONSTRAINT chk_attendance_insight_period CHECK (period_end >= period_start),
    CONSTRAINT chk_attendance_insight_review
        CHECK (status = 'pending_review' OR (reviewed_by_mentor_id IS NOT NULL AND reviewed_at IS NOT NULL)),
    CONSTRAINT fk_attendance_insights_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_attendance_insights_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_attendance_insights_reviewer
        FOREIGN KEY (reviewed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE attendance_audit_history (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    actor_mentor_id BIGINT UNSIGNED NULL,
    actor_student_id BIGINT UNSIGNED NULL,
    entity_type VARCHAR(100) NOT NULL,
    entity_id BIGINT UNSIGNED NOT NULL,
    action ENUM(
        'created', 'updated', 'submitted', 'approved', 'rejected',
        'finalized', 'corrected', 'cancelled', 'accessed'
    ) NOT NULL,
    change_summary JSON NULL,
    occurred_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_attendance_audit_entity (entity_type, entity_id, occurred_at),
    KEY ix_attendance_audit_mentor (actor_mentor_id, occurred_at),
    KEY ix_attendance_audit_student (actor_student_id, occurred_at),
    CONSTRAINT chk_attendance_audit_single_actor
        CHECK (actor_mentor_id IS NULL OR actor_student_id IS NULL),
    CONSTRAINT fk_attendance_audit_mentor
        FOREIGN KEY (actor_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_attendance_audit_student
        FOREIGN KEY (actor_student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

-- Sample data for a freshly created database.
INSERT INTO students (
    id, external_user_id, student_code, display_name, email, status
) VALUES
    (1, 'user-student-001', 'STU-001', 'Aarav Patel', 'aarav.patel@example.com', 'active'),
    (2, 'user-student-002', 'STU-002', 'Maya Shah', 'maya.shah@example.com', 'active'),
    (3, 'user-student-003', 'STU-003', 'Rohan Desai', 'rohan.desai@example.com', 'active');

INSERT INTO mentors (id, external_user_id, display_name, email, status) VALUES
    (1, 'user-mentor-001', 'Priya Mehta', 'priya.mehta@example.com', 'active'),
    (2, 'user-mentor-002', 'Kunal Joshi', 'kunal.joshi@example.com', 'active');

INSERT INTO batches (id, batch_code, name, starts_on, ends_on, status) VALUES
    (1, 'BATCH-2025-01', 'Full Stack Development - Jan 2025', '2025-01-15', '2025-04-30', 'active');

INSERT INTO enrollments (id, student_id, batch_id, enrolled_at, status) VALUES
    (1, 1, 1, '2025-01-15', 'active'),
    (2, 2, 1, '2025-01-15', 'active'),
    (3, 3, 1, '2025-01-20', 'active');

INSERT INTO attendance_policies (
    id, policy_code, version_number, name, reporting_time,
    grace_period_minutes, late_counts_as_attended,
    include_excused_in_denominator, allow_partial_session,
    require_session_finalization, status, created_by_mentor_id
) VALUES (
    1, 'STANDARD-2025', 1, 'Standard Training Attendance', '09:00:00',
    10, TRUE, TRUE, FALSE, TRUE, 'active', 1
);

INSERT INTO batch_policy_assignments (
    id, batch_id, policy_id, effective_from, assigned_by_mentor_id
) VALUES
    (1, 1, 1, '2025-01-15', 1);

INSERT INTO attendance_sessions (
    id, batch_id, policy_id, session_date, session_name, session_type,
    starts_at, ends_at, grace_period_minutes, time_zone, status,
    created_by_mentor_id, finalized_by_mentor_id, finalized_at
) VALUES
    (1, 1, 1, '2025-03-03', 'JavaScript Fundamentals', 'lecture',
     '2025-03-03 09:00:00.000', '2025-03-03 11:00:00.000', 10, 'Asia/Kolkata',
     'finalized', 1, 1, '2025-03-03 11:15:00.000'),
    (2, 1, 1, '2025-03-05', 'DOM and Browser APIs', 'workshop',
     '2025-03-05 09:00:00.000', '2025-03-05 11:00:00.000', 10, 'Asia/Kolkata',
     'open', 1, NULL, NULL),
    (3, 1, 1, '2025-03-07', 'Asynchronous JavaScript', 'lecture',
     '2025-03-07 09:00:00.000', '2025-03-07 11:00:00.000', 10, 'Asia/Kolkata',
     'scheduled', 2, NULL, NULL);

INSERT INTO leave_requests (
    id, enrollment_id, batch_id, request_code, starts_on, ends_on,
    reason_category, reason_description, status, submitted_at
) VALUES (
    1, 3, 1, 'LR-2025-0001', '2025-03-03', '2025-03-03',
    'medical', 'Medical appointment; supporting note submitted to the mentor.',
    'approved', '2025-03-02 16:30:00.000'
);

INSERT INTO leave_request_decisions (
    id, leave_request_id, decided_by_mentor_id, decision, decision_notes, decided_at
) VALUES (
    1, 1, 1, 'approved', 'Approved for the requested session.',
    '2025-03-02 17:00:00.000'
);

INSERT INTO approved_leave_sessions (
    id, leave_request_id, leave_decision_id, enrollment_id, session_id,
    batch_id, approved_by_mentor_id, approved_at
) VALUES (
    1, 1, 1, 3, 1, 1, 1, '2025-03-02 17:00:00.000'
);

INSERT INTO attendance_records (
    id, session_id, batch_id, enrollment_id, status, arrival_at, departure_at,
    leave_session_id, remarks, recorded_by_mentor_id, recorded_at
) VALUES
    (1, 1, 1, 1, 'present', '2025-03-03 08:55:00.000', '2025-03-03 11:00:00.000',
     NULL, 'Arrived before reporting time.', 1, '2025-03-03 11:05:00.000'),
    (2, 1, 1, 2, 'late', '2025-03-03 09:18:00.000', '2025-03-03 11:00:00.000',
     NULL, 'Arrival time corrected after review.', 1, '2025-03-03 11:06:00.000'),
    (3, 1, 1, 3, 'excused', NULL, NULL,
     1, 'Approved medical leave.', 1, '2025-03-03 11:07:00.000'),
    (4, 2, 1, 1, 'present', '2025-03-05 09:00:00.000', '2025-03-05 11:00:00.000',
     NULL, NULL, 2, '2025-03-05 11:02:00.000'),
    (5, 2, 1, 2, 'absent', NULL, NULL,
     NULL, 'No attendance recorded.', 2, '2025-03-05 11:02:00.000'),
    (6, 2, 1, 3, 'pending', NULL, NULL,
     NULL, NULL, NULL, '2025-03-05 09:00:00.000');

INSERT INTO attendance_corrections (
    id, attendance_record_id, corrected_by_mentor_id,
    previous_status, new_status, previous_arrival_at, new_arrival_at,
    previous_departure_at, new_departure_at, correction_reason, corrected_at
) VALUES (
    1, 2, 1, 'present', 'late',
    '2025-03-03 09:05:00.000', '2025-03-03 09:18:00.000',
    '2025-03-03 11:00:00.000', '2025-03-03 11:00:00.000',
    'Corrected arrival time using the session check-in log.',
    '2025-03-03 11:10:00.000'
);

INSERT INTO attendance_record_history (
    id, attendance_record_id, changed_by_mentor_id, old_status, new_status,
    event_type, change_reason, occurred_at
) VALUES
    (1, 1, 1, NULL, 'present', 'created', 'Attendance recorded at session close.',
     '2025-03-03 11:05:00.000'),
    (2, 2, 1, NULL, 'present', 'created', 'Initial check-in entry.',
     '2025-03-03 11:06:00.000'),
    (3, 2, 1, 'present', 'late', 'corrected', 'Arrival time verified against check-in log.',
     '2025-03-03 11:10:00.000'),
    (4, 3, 1, NULL, 'excused', 'created', 'Approved leave linked to this session.',
     '2025-03-03 11:07:00.000');

INSERT INTO attendance_insights (
    id, student_id, batch_id, insight_type, period_start, period_end,
    insight_text, supporting_data, status
) VALUES (
    1, 2, 1, 'frequent_absences', '2025-02-01', '2025-03-05',
    'Review recent attendance with the student and offer support.',
    JSON_OBJECT('absences', 2, 'sessions_reviewed', 12),
    'pending_review'
);

INSERT INTO attendance_audit_history (
    id, actor_mentor_id, actor_student_id, entity_type, entity_id,
    action, change_summary, occurred_at
) VALUES
    (1, 1, NULL, 'leave_request', 1, 'approved',
     JSON_OBJECT('decision', 'approved', 'request_code', 'LR-2025-0001'),
     '2025-03-02 17:00:00.000'),
    (2, 1, NULL, 'attendance_session', 1, 'finalized',
     JSON_OBJECT('session_name', 'JavaScript Fundamentals'),
     '2025-03-03 11:15:00.000'),
    (3, NULL, 2, 'attendance_record', 2, 'accessed',
     JSON_OBJECT('purpose', 'attendance review'),
     '2025-03-04 10:00:00.000');
