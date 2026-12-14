CREATE DATABASE IF NOT EXISTS tflmentor_students
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE tflmentor_students;

CREATE TABLE programs (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    program_code VARCHAR(50) NOT NULL,
    name VARCHAR(200) NOT NULL,
    description TEXT NULL,
    duration_months SMALLINT UNSIGNED NULL,
    status ENUM('draft', 'active', 'completed', 'archived')
        NOT NULL DEFAULT 'draft',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_student_programs_code (program_code)
) ENGINE = InnoDB;

CREATE TABLE technology_tracks (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    program_id BIGINT UNSIGNED NOT NULL,
    track_code VARCHAR(50) NOT NULL,
    name VARCHAR(150) NOT NULL,
    description TEXT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_technology_tracks_program_code (program_id, track_code),
    UNIQUE KEY uq_technology_tracks_id_program (id, program_id),
    CONSTRAINT fk_technology_tracks_program
        FOREIGN KEY (program_id) REFERENCES programs (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE mentors (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    external_user_id VARCHAR(191) NULL,
    mentor_code VARCHAR(50) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(254) NULL,
    status ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_student_mentors_external_user (external_user_id),
    UNIQUE KEY uq_student_mentors_code (mentor_code),
    UNIQUE KEY uq_student_mentors_email (email)
) ENGINE = InnoDB;

CREATE TABLE students (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    external_user_id VARCHAR(191) NULL,
    student_code VARCHAR(50) NOT NULL,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(254) NOT NULL,
    mobile VARCHAR(32) NULL,
    address_line_1 VARCHAR(255) NULL,
    address_line_2 VARCHAR(255) NULL,
    city VARCHAR(100) NULL,
    state_or_region VARCHAR(100) NULL,
    postal_code VARCHAR(32) NULL,
    country_code CHAR(2) NULL,
    status ENUM('applicant', 'active', 'completed', 'alumni', 'inactive', 'withdrawn')
        NOT NULL DEFAULT 'applicant',
    registered_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_students_external_user (external_user_id),
    UNIQUE KEY uq_students_code (student_code),
    UNIQUE KEY uq_students_email (email)
) ENGINE = InnoDB;

CREATE TABLE student_education (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    college_name VARCHAR(200) NOT NULL,
    degree_name VARCHAR(150) NULL,
    branch_name VARCHAR(150) NULL,
    graduation_year YEAR NULL,
    is_current BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_student_education_student (student_id),
    CONSTRAINT fk_student_education_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE student_technologies (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    technology_name VARCHAR(100) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_student_technologies_name (technology_name)
) ENGINE = InnoDB;

CREATE TABLE student_technical_background (
    student_id BIGINT UNSIGNED NOT NULL,
    technology_id BIGINT UNSIGNED NOT NULL,
    experience_level ENUM('beginner', 'basic', 'intermediate', 'advanced') NULL,
    notes TEXT NULL,
    added_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (student_id, technology_id),
    CONSTRAINT fk_student_technical_background_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_student_technical_background_technology
        FOREIGN KEY (technology_id) REFERENCES student_technologies (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE student_experiences (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    experience_type ENUM('project', 'internship', 'certification', 'other') NOT NULL,
    title VARCHAR(200) NOT NULL,
    organization_name VARCHAR(200) NULL,
    description TEXT NULL,
    reference_url VARCHAR(2048) NULL,
    started_on DATE NULL,
    ended_on DATE NULL,
    PRIMARY KEY (id),
    KEY ix_student_experiences_student (student_id, experience_type),
    CONSTRAINT chk_student_experience_dates
        CHECK (ended_on IS NULL OR started_on IS NULL OR ended_on >= started_on),
    CONSTRAINT fk_student_experiences_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE student_career_preferences (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    preferred_job_role VARCHAR(150) NOT NULL,
    priority_order SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_student_career_preference (student_id, preferred_job_role),
    UNIQUE KEY uq_student_career_preference_order (student_id, priority_order),
    CONSTRAINT fk_student_career_preferences_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE student_documents (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    document_type ENUM('resume', 'portfolio', 'certificate', 'other') NOT NULL,
    title VARCHAR(200) NOT NULL,
    storage_location VARCHAR(2048) NOT NULL,
    visibility ENUM('student_and_authorized_staff', 'authorized_staff_only')
        NOT NULL DEFAULT 'student_and_authorized_staff',
    uploaded_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    archived_at DATETIME(3) NULL,
    PRIMARY KEY (id),
    KEY ix_student_documents_student_type (student_id, document_type),
    CONSTRAINT fk_student_documents_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE batches (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    program_id BIGINT UNSIGNED NOT NULL,
    track_id BIGINT UNSIGNED NULL,
    batch_code VARCHAR(50) NOT NULL,
    batch_name VARCHAR(200) NOT NULL,
    starts_on DATE NOT NULL,
    ends_on DATE NOT NULL,
    capacity SMALLINT UNSIGNED NOT NULL,
    status ENUM('planned', 'active', 'completed', 'cancelled')
        NOT NULL DEFAULT 'planned',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_batches_code (batch_code),
    UNIQUE KEY uq_batches_id_program (id, program_id),
    CONSTRAINT chk_student_batch_dates CHECK (ends_on >= starts_on),
    CONSTRAINT chk_student_batch_capacity CHECK (capacity > 0),
    CONSTRAINT fk_student_batches_program
        FOREIGN KEY (program_id) REFERENCES programs (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_student_batches_track_program
        FOREIGN KEY (track_id, program_id) REFERENCES technology_tracks (id, program_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE batch_mentor_assignments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    batch_id BIGINT UNSIGNED NOT NULL,
    mentor_id BIGINT UNSIGNED NOT NULL,
    assignment_type ENUM('coordinator', 'primary', 'specialist', 'placement')
        NOT NULL DEFAULT 'specialist',
    starts_on DATE NOT NULL,
    ends_on DATE NULL,
    assigned_by_mentor_id BIGINT UNSIGNED NULL,
    assigned_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    active_coordinator_batch_id BIGINT UNSIGNED
        GENERATED ALWAYS AS (
            CASE
                WHEN assignment_type = 'coordinator' AND ends_on IS NULL
                THEN batch_id
                ELSE NULL
            END
        ) STORED,
    PRIMARY KEY (id),
    UNIQUE KEY uq_batch_mentor_active_coordinator (active_coordinator_batch_id),
    UNIQUE KEY uq_batch_mentor_assignment (batch_id, mentor_id, starts_on),
    CONSTRAINT chk_batch_mentor_assignment_dates
        CHECK (ends_on IS NULL OR ends_on >= starts_on),
    CONSTRAINT fk_batch_mentor_assignments_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_batch_mentor_assignments_mentor
        FOREIGN KEY (mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_batch_mentor_assignments_assigner
        FOREIGN KEY (assigned_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE enrollments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NOT NULL,
    enrollment_date DATE NOT NULL,
    status ENUM('pending', 'active', 'completed', 'withdrawn', 'transferred', 'rejected')
        NOT NULL DEFAULT 'pending',
    approved_by_mentor_id BIGINT UNSIGNED NULL,
    approved_at DATETIME(3) NULL,
    ended_at DATE NULL,
    enrollment_notes TEXT NULL,
    active_student_id BIGINT UNSIGNED
        GENERATED ALWAYS AS (
            CASE WHEN status = 'active' THEN student_id ELSE NULL END
        ) STORED,
    PRIMARY KEY (id),
    UNIQUE KEY uq_enrollments_id_batch (id, batch_id),
    UNIQUE KEY uq_enrollments_active_student_batch (batch_id, active_student_id),
    KEY ix_enrollments_student_status (student_id, status),
    KEY ix_enrollments_batch_status (batch_id, status),
    CONSTRAINT chk_enrollment_end_date CHECK (ended_at IS NULL OR ended_at >= enrollment_date),
    CONSTRAINT chk_enrollment_approval
        CHECK (status NOT IN ('active', 'completed', 'transferred')
            OR (approved_by_mentor_id IS NOT NULL AND approved_at IS NOT NULL)),
    CONSTRAINT fk_enrollments_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_enrollments_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_enrollments_approver
        FOREIGN KEY (approved_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE enrollment_history (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    enrollment_id BIGINT UNSIGNED NOT NULL,
    changed_by_mentor_id BIGINT UNSIGNED NULL,
    previous_status ENUM('pending', 'active', 'completed', 'withdrawn', 'transferred', 'rejected') NULL,
    new_status ENUM('pending', 'active', 'completed', 'withdrawn', 'transferred', 'rejected') NOT NULL,
    change_reason TEXT NULL,
    changed_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_enrollment_history_enrollment (enrollment_id, changed_at),
    CONSTRAINT fk_enrollment_history_enrollment
        FOREIGN KEY (enrollment_id) REFERENCES enrollments (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_enrollment_history_mentor
        FOREIGN KEY (changed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE squads (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    batch_id BIGINT UNSIGNED NOT NULL,
    squad_code VARCHAR(50) NOT NULL,
    squad_name VARCHAR(150) NOT NULL,
    status ENUM('active', 'inactive', 'completed') NOT NULL DEFAULT 'active',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_squads_batch_code (batch_id, squad_code),
    UNIQUE KEY uq_squads_id_batch (id, batch_id),
    CONSTRAINT fk_student_squads_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE squad_assignments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    enrollment_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NOT NULL,
    squad_id BIGINT UNSIGNED NOT NULL,
    assigned_on DATE NOT NULL,
    released_on DATE NULL,
    assigned_by_mentor_id BIGINT UNSIGNED NULL,
    assignment_notes TEXT NULL,
    active_enrollment_id BIGINT UNSIGNED
        GENERATED ALWAYS AS (
            CASE WHEN released_on IS NULL THEN enrollment_id ELSE NULL END
        ) STORED,
    PRIMARY KEY (id),
    UNIQUE KEY uq_squad_assignments_active_enrollment (active_enrollment_id),
    UNIQUE KEY uq_squad_assignments_id_squad_batch_enrollment (id, squad_id, batch_id, enrollment_id),
    KEY ix_squad_assignments_squad_dates (squad_id, assigned_on, released_on),
    CONSTRAINT chk_squad_assignment_dates
        CHECK (released_on IS NULL OR released_on >= assigned_on),
    CONSTRAINT fk_squad_assignments_enrollment_batch
        FOREIGN KEY (enrollment_id, batch_id) REFERENCES enrollments (id, batch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_squad_assignments_squad_batch
        FOREIGN KEY (squad_id, batch_id) REFERENCES squads (id, batch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_squad_assignments_assigner
        FOREIGN KEY (assigned_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE squad_lead_assignments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    squad_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NOT NULL,
    enrollment_id BIGINT UNSIGNED NOT NULL,
    squad_assignment_id BIGINT UNSIGNED NOT NULL,
    appointed_by_mentor_id BIGINT UNSIGNED NULL,
    starts_on DATE NOT NULL,
    ends_on DATE NULL,
    active_squad_id BIGINT UNSIGNED
        GENERATED ALWAYS AS (
            CASE WHEN ends_on IS NULL THEN squad_id ELSE NULL END
        ) STORED,
    PRIMARY KEY (id),
    UNIQUE KEY uq_squad_lead_active_squad (active_squad_id),
    CONSTRAINT chk_squad_lead_dates CHECK (ends_on IS NULL OR ends_on >= starts_on),
    CONSTRAINT fk_squad_leads_squad_assignment
        FOREIGN KEY (squad_assignment_id, squad_id, batch_id, enrollment_id)
        REFERENCES squad_assignments (id, squad_id, batch_id, enrollment_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_squad_leads_appointing_mentor
        FOREIGN KEY (appointed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE squad_roles (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    role_code VARCHAR(50) NOT NULL,
    role_name VARCHAR(120) NOT NULL,
    description TEXT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_squad_roles_code (role_code)
) ENGINE = InnoDB;

CREATE TABLE squad_role_assignments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    squad_assignment_id BIGINT UNSIGNED NOT NULL,
    role_id BIGINT UNSIGNED NOT NULL,
    starts_on DATE NOT NULL,
    ends_on DATE NULL,
    notes TEXT NULL,
    PRIMARY KEY (id),
    KEY ix_squad_role_assignments_assignment (squad_assignment_id, starts_on),
    CONSTRAINT chk_squad_role_assignment_dates
        CHECK (ends_on IS NULL OR ends_on >= starts_on),
    CONSTRAINT fk_squad_role_assignments_squad_assignment
        FOREIGN KEY (squad_assignment_id) REFERENCES squad_assignments (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_squad_role_assignments_role
        FOREIGN KEY (role_id) REFERENCES squad_roles (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE squad_projects (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    squad_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NOT NULL,
    project_code VARCHAR(50) NOT NULL,
    title VARCHAR(200) NOT NULL,
    description MEDIUMTEXT NULL,
    assigned_by_mentor_id BIGINT UNSIGNED NULL,
    starts_on DATE NULL,
    ends_on DATE NULL,
    status ENUM('planned', 'active', 'completed', 'cancelled') NOT NULL DEFAULT 'planned',
    PRIMARY KEY (id),
    UNIQUE KEY uq_squad_projects_code (project_code),
    KEY ix_squad_projects_squad_status (squad_id, status),
    CONSTRAINT chk_squad_project_dates
        CHECK (ends_on IS NULL OR starts_on IS NULL OR ends_on >= starts_on),
    CONSTRAINT fk_squad_projects_squad_batch
        FOREIGN KEY (squad_id, batch_id) REFERENCES squads (id, batch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_squad_projects_assigner
        FOREIGN KEY (assigned_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE squad_sprints (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    project_id BIGINT UNSIGNED NOT NULL,
    sprint_code VARCHAR(50) NOT NULL,
    title VARCHAR(150) NOT NULL,
    starts_on DATE NULL,
    ends_on DATE NULL,
    status ENUM('planned', 'active', 'completed', 'cancelled') NOT NULL DEFAULT 'planned',
    PRIMARY KEY (id),
    UNIQUE KEY uq_squad_sprints_project_code (project_id, sprint_code),
    CONSTRAINT chk_squad_sprint_dates
        CHECK (ends_on IS NULL OR starts_on IS NULL OR ends_on >= starts_on),
    CONSTRAINT fk_squad_sprints_project
        FOREIGN KEY (project_id) REFERENCES squad_projects (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE student_management_audit (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    actor_mentor_id BIGINT UNSIGNED NULL,
    actor_student_id BIGINT UNSIGNED NULL,
    entity_type VARCHAR(100) NOT NULL,
    entity_id BIGINT UNSIGNED NOT NULL,
    action ENUM(
        'created', 'updated', 'verified', 'enrolled', 'transferred',
        'assigned', 'released', 'deactivated', 'accessed'
    ) NOT NULL,
    change_summary JSON NULL,
    occurred_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_student_management_audit_entity (entity_type, entity_id, occurred_at),
    KEY ix_student_management_audit_mentor (actor_mentor_id, occurred_at),
    KEY ix_student_management_audit_student (actor_student_id, occurred_at),
    CONSTRAINT chk_student_management_audit_actor
        CHECK (actor_mentor_id IS NULL OR actor_student_id IS NULL),
    CONSTRAINT fk_student_management_audit_mentor
        FOREIGN KEY (actor_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_student_management_audit_student
        FOREIGN KEY (actor_student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

-- Sample data
START TRANSACTION;

INSERT INTO programs
    (id, program_code, name, description, duration_months, status)
VALUES
    (1, 'TFL-FSD-2026', 'Full Stack Development', 'Hands-on web application development program.', 6, 'active'),
    (2, 'TFL-DATA-2026', 'Data Engineering', 'Foundations of data pipelines and analytics.', 5, 'active');

INSERT INTO technology_tracks
    (id, program_id, track_code, name, description)
VALUES
    (1, 1, 'JAVA', 'Java Full Stack', 'Java, Spring Boot, SQL, and modern web development.'),
    (2, 1, 'DOTNET', '.NET Full Stack', 'C#, ASP.NET Core, SQL, and modern web development.'),
    (3, 2, 'DATA-ENG', 'Data Engineering', 'Python, data modeling, and cloud data pipelines.');

INSERT INTO mentors
    (id, external_user_id, mentor_code, first_name, last_name, email, status)
VALUES
    (1, 'mentor-demo-001', 'MTR-001', 'Aarav', 'Shah', 'aarav.shah@example.test', 'active'),
    (2, 'mentor-demo-002', 'MTR-002', 'Mira', 'Rao', 'mira.rao@example.test', 'active'),
    (3, 'mentor-demo-003', 'MTR-003', 'Kabir', 'Mehta', 'kabir.mehta@example.test', 'active');

INSERT INTO students
    (id, external_user_id, student_code, first_name, last_name, email, mobile,
     address_line_1, city, state_or_region, postal_code, country_code, status,
     registered_at, updated_at)
VALUES
    (1, 'student-demo-001', 'STU-001', 'Anaya', 'Patel', 'anaya.patel@example.test', '+91-90000-10001',
     '12 Lake View Road', 'Pune', 'Maharashtra', '411001', 'IN', 'active', '2026-01-10 09:00:00.000', '2026-01-10 09:00:00.000'),
    (2, 'student-demo-002', 'STU-002', 'Vihaan', 'Kulkarni', 'vihaan.kulkarni@example.test', '+91-90000-10002',
     '8 Park Street', 'Pune', 'Maharashtra', '411004', 'IN', 'active', '2026-01-12 10:30:00.000', '2026-01-12 10:30:00.000'),
    (3, NULL, 'STU-003', 'Isha', 'Nair', 'isha.nair@example.test', '+91-90000-10003',
     '44 Green Avenue', 'Mumbai', 'Maharashtra', '400001', 'IN', 'applicant', '2026-02-02 14:15:00.000', '2026-02-02 14:15:00.000'),
    (4, 'student-demo-004', 'STU-004', 'Reyansh', 'Desai', 'reyansh.desai@example.test', '+91-90000-10004',
     '21 River Road', 'Ahmedabad', 'Gujarat', '380001', 'IN', 'completed', '2025-07-15 08:45:00.000', '2026-01-20 11:00:00.000'),
    (5, 'student-demo-005', 'STU-005', 'Saanvi', 'Joshi', 'saanvi.joshi@example.test', '+91-90000-10005',
     '6 Hill Street', 'Nashik', 'Maharashtra', '422001', 'IN', 'active', '2026-03-01 12:00:00.000', '2026-03-01 12:00:00.000');

INSERT INTO student_education
    (id, student_id, college_name, degree_name, branch_name, graduation_year, is_current)
VALUES
    (1, 1, 'Pune Institute of Technology', 'B.E.', 'Computer Engineering', 2025, FALSE),
    (2, 2, 'Modern College of Engineering', 'B.E.', 'Information Technology', 2026, TRUE),
    (3, 3, 'University of Mumbai', 'B.Sc.', 'Computer Science', 2025, FALSE),
    (4, 4, 'L.D. College of Engineering', 'B.E.', 'Information Technology', 2024, FALSE),
    (5, 5, 'K.K. Wagh Institute of Engineering', 'B.E.', 'Computer Engineering', 2026, TRUE);

INSERT INTO student_technologies
    (id, technology_name)
VALUES
    (1, 'Java'),
    (2, 'C#'),
    (3, 'Python'),
    (4, 'SQL'),
    (5, 'JavaScript'),
    (6, 'Git');

INSERT INTO student_technical_background
    (student_id, technology_id, experience_level, notes)
VALUES
    (1, 1, 'intermediate', 'Built coursework projects with Java.'),
    (1, 4, 'basic', 'Familiar with joins and aggregate queries.'),
    (1, 6, 'basic', 'Uses Git for team assignments.'),
    (2, 2, 'beginner', 'Introductory C# coursework.'),
    (2, 5, 'intermediate', 'Created small browser-based projects.'),
    (3, 3, 'intermediate', 'Used Python for data analysis coursework.'),
    (3, 4, 'basic', 'Introductory relational database experience.'),
    (4, 1, 'advanced', 'Prior experience building Java services.'),
    (4, 4, 'intermediate', 'Comfortable designing relational schemas.'),
    (5, 3, 'basic', 'Completed an introductory Python course.'),
    (5, 5, 'beginner', 'Learning JavaScript fundamentals.');

INSERT INTO student_experiences
    (id, student_id, experience_type, title, organization_name, description,
     reference_url, started_on, ended_on)
VALUES
    (1, 1, 'project', 'Campus Event Portal', 'Pune Institute of Technology',
     'Created a basic event registration portal as a final-year project.', NULL, '2024-08-01', '2025-03-15'),
    (2, 2, 'internship', 'Web Development Intern', 'Bright Path Labs',
     'Assisted with UI fixes and API integration.', NULL, '2025-06-01', '2025-08-31'),
    (3, 3, 'certification', 'Python Foundations', 'Example Learning',
     'Completed an introductory Python programming course.', NULL, '2025-01-10', '2025-03-10'),
    (4, 4, 'project', 'Inventory Service', 'Personal Project',
     'Implemented a REST service for tracking sample inventory.', NULL, '2024-02-01', '2024-06-15'),
    (5, 5, 'other', 'Coding Club Volunteer', 'K.K. Wagh Institute of Engineering',
     'Helped organize introductory programming workshops.', NULL, '2025-09-01', NULL);

INSERT INTO student_career_preferences
    (id, student_id, preferred_job_role, priority_order)
VALUES
    (1, 1, 'Java Developer', 1),
    (2, 1, 'Full Stack Developer', 2),
    (3, 2, '.NET Developer', 1),
    (4, 3, 'Data Engineer', 1),
    (5, 4, 'Backend Developer', 1),
    (6, 5, 'Software Developer', 1);

INSERT INTO student_documents
    (id, student_id, document_type, title, storage_location, visibility, uploaded_at)
VALUES
    (1, 1, 'resume', 'Anaya Patel Resume', 'sample://students/STU-001/resume.pdf', 'student_and_authorized_staff', '2026-01-10 09:15:00.000'),
    (2, 1, 'portfolio', 'Anaya Patel Portfolio', 'sample://students/STU-001/portfolio.pdf', 'authorized_staff_only', '2026-01-11 10:00:00.000'),
    (3, 2, 'resume', 'Vihaan Kulkarni Resume', 'sample://students/STU-002/resume.pdf', 'student_and_authorized_staff', '2026-01-12 10:45:00.000'),
    (4, 4, 'certificate', 'Java Certificate', 'sample://students/STU-004/java-certificate.pdf', 'authorized_staff_only', '2025-07-20 12:00:00.000'),
    (5, 5, 'other', 'Workshop Participation', 'sample://students/STU-005/workshop.pdf', 'student_and_authorized_staff', '2026-03-02 08:30:00.000');

INSERT INTO batches
    (id, program_id, track_id, batch_code, batch_name, starts_on, ends_on, capacity, status)
VALUES
    (1, 1, 1, 'BATCH-JAVA-2026-A', 'Java Full Stack - Spring 2026', '2026-02-01', '2026-07-31', 24, 'active'),
    (2, 1, 2, 'BATCH-DOTNET-2025-B', '.NET Full Stack - Summer 2025', '2025-06-01', '2025-11-30', 20, 'completed'),
    (3, 2, 3, 'BATCH-DATA-2026-A', 'Data Engineering - Spring 2026', '2026-03-15', '2026-08-14', 18, 'planned');

INSERT INTO batch_mentor_assignments
    (id, batch_id, mentor_id, assignment_type, starts_on, ends_on, assigned_by_mentor_id)
VALUES
    (1, 1, 1, 'coordinator', '2026-01-15', NULL, NULL),
    (2, 1, 2, 'specialist', '2026-01-20', NULL, 1),
    (3, 2, 2, 'coordinator', '2025-05-15', '2025-11-30', NULL),
    (4, 2, 3, 'placement', '2025-06-01', '2025-11-30', 2),
    (5, 3, 3, 'coordinator', '2026-03-01', NULL, 1);

INSERT INTO enrollments
    (id, student_id, batch_id, enrollment_date, status, approved_by_mentor_id,
     approved_at, ended_at, enrollment_notes)
VALUES
    (1, 1, 1, '2026-01-20', 'active', 1, '2026-01-22 09:00:00.000', NULL, 'Accepted into the Java track.'),
    (2, 2, 1, '2026-01-21', 'active', 1, '2026-01-23 10:30:00.000', NULL, 'Accepted after orientation.'),
    (3, 3, 1, '2026-02-05', 'pending', NULL, NULL, NULL, 'Application awaiting review.'),
    (4, 4, 2, '2025-05-20', 'completed', 2, '2025-05-22 11:00:00.000', '2025-11-30', 'Completed the .NET program.'),
    (5, 5, 2, '2025-05-25', 'withdrawn', 2, '2025-05-26 13:15:00.000', '2025-07-10', 'Withdrew before program completion.'),
    (6, 5, 1, '2026-02-01', 'active', 1, '2026-02-02 09:30:00.000', NULL, 'Joined the Java track after reapplying.');

INSERT INTO enrollment_history
    (id, enrollment_id, changed_by_mentor_id, previous_status, new_status, change_reason, changed_at)
VALUES
    (1, 1, 1, 'pending', 'active', 'Application approved.', '2026-01-22 09:00:00.000'),
    (2, 2, 1, 'pending', 'active', 'Orientation completed and application approved.', '2026-01-23 10:30:00.000'),
    (3, 4, 2, 'active', 'completed', 'All program requirements completed.', '2025-11-30 16:00:00.000'),
    (4, 5, 2, 'active', 'withdrawn', 'Student requested withdrawal.', '2025-07-10 14:00:00.000'),
    (5, 3, NULL, NULL, 'pending', 'Application submitted.', '2026-02-05 08:00:00.000');

INSERT INTO squads
    (id, batch_id, squad_code, squad_name, status)
VALUES
    (1, 1, 'JAVA-SQ-01', 'Java Builders', 'active'),
    (2, 2, 'NET-SQ-01', 'Dotnet Pioneers', 'completed');

INSERT INTO squad_assignments
    (id, enrollment_id, batch_id, squad_id, assigned_on, released_on, assigned_by_mentor_id, assignment_notes)
VALUES
    (1, 1, 1, 1, '2026-02-03', NULL, 1, 'Assigned during the first team activity.'),
    (2, 2, 1, 1, '2026-02-03', NULL, 1, 'Assigned during the first team activity.'),
    (3, 4, 2, 2, '2025-06-05', '2025-11-30', 2, 'Completed squad assignment.'),
    (4, 5, 2, 2, '2025-06-05', '2025-07-10', 2, 'Released after student withdrawal.'),
    (5, 6, 1, 1, '2026-02-04', NULL, 1, 'Added to the squad after enrollment.');

INSERT INTO squad_lead_assignments
    (id, squad_id, batch_id, enrollment_id, squad_assignment_id, appointed_by_mentor_id, starts_on, ends_on)
VALUES
    (1, 1, 1, 1, 1, 1, '2026-02-10', NULL),
    (2, 2, 2, 4, 3, 2, '2025-06-10', '2025-11-30');

INSERT INTO squad_roles
    (id, role_code, role_name, description)
VALUES
    (1, 'DEVELOPER', 'Developer', 'Implements project features.'),
    (2, 'TESTER', 'Tester', 'Plans and performs testing.'),
    (3, 'DESIGNER', 'Designer', 'Contributes user experience and interface design.'),
    (4, 'SCRUM-FACILITATOR', 'Scrum Facilitator', 'Supports team planning and coordination.');

INSERT INTO squad_role_assignments
    (id, squad_assignment_id, role_id, starts_on, ends_on, notes)
VALUES
    (1, 1, 4, '2026-02-10', NULL, 'Coordinates sprint ceremonies.'),
    (2, 1, 1, '2026-02-10', NULL, 'Contributes to backend implementation.'),
    (3, 2, 2, '2026-02-10', NULL, 'Owns test planning for the squad.'),
    (4, 3, 1, '2025-06-10', '2025-11-30', 'Contributed to the completed project.');

INSERT INTO squad_projects
    (id, squad_id, batch_id, project_code, title, description, assigned_by_mentor_id,
     starts_on, ends_on, status)
VALUES
    (1, 1, 1, 'PRJ-JAVA-001', 'Community Learning Portal',
     'A sample web application for managing learning resources and events.', 1,
     '2026-02-15', '2026-07-15', 'active'),
    (2, 2, 2, 'PRJ-NET-001', 'Inventory Tracker',
     'A sample service for recording and reviewing inventory changes.', 2,
     '2025-06-15', '2025-11-15', 'completed');

INSERT INTO squad_sprints
    (id, project_id, sprint_code, title, starts_on, ends_on, status)
VALUES
    (1, 1, 'SPRINT-01', 'Project setup and requirements', '2026-02-15', '2026-02-28', 'completed'),
    (2, 1, 'SPRINT-02', 'Authentication and resource catalog', '2026-03-01', '2026-03-14', 'active'),
    (3, 2, 'SPRINT-01', 'Inventory API foundation', '2025-06-15', '2025-06-28', 'completed');

INSERT INTO student_management_audit
    (id, actor_mentor_id, actor_student_id, entity_type, entity_id, action, change_summary, occurred_at)
VALUES
    (1, 1, NULL, 'enrollment', 1, 'enrolled',
     JSON_OBJECT('status', 'active', 'batch_code', 'BATCH-JAVA-2026-A'), '2026-01-22 09:00:00.000'),
    (2, NULL, 1, 'student_document', 1, 'created',
     JSON_OBJECT('document_type', 'resume', 'title', 'Anaya Patel Resume'), '2026-01-10 09:15:00.000'),
    (3, 2, NULL, 'squad_assignment', 3, 'released',
     JSON_OBJECT('reason', 'program_completed'), '2025-11-30 16:10:00.000');

COMMIT;
