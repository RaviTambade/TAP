CREATE DATABASE IF NOT EXISTS tflmentor_learning
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE tflmentor_learning;

CREATE TABLE programs (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    program_code VARCHAR(50) NOT NULL,
    name VARCHAR(200) NOT NULL,
    description TEXT NULL,
    duration_months SMALLINT UNSIGNED NULL,
    status ENUM('draft', 'active', 'archived') NOT NULL DEFAULT 'draft',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_programs_code (program_code)
) ENGINE = InnoDB;

CREATE TABLE learning_tracks (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    program_id BIGINT UNSIGNED NOT NULL,
    track_code VARCHAR(50) NOT NULL,
    name VARCHAR(200) NOT NULL,
    technology VARCHAR(100) NULL,
    description TEXT NULL,
    status ENUM('draft', 'active', 'archived') NOT NULL DEFAULT 'draft',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_tracks_program_code (program_id, track_code),
    UNIQUE KEY uq_tracks_id_program (id, program_id),
    CONSTRAINT fk_tracks_program
        FOREIGN KEY (program_id) REFERENCES programs (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE curriculums (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    track_id BIGINT UNSIGNED NOT NULL,
    curriculum_code VARCHAR(50) NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NULL,
    version_number INT UNSIGNED NOT NULL DEFAULT 1,
    status ENUM('draft', 'published', 'archived') NOT NULL DEFAULT 'draft',
    published_at DATETIME(3) NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_curriculums_track_code (track_id, curriculum_code),
    CONSTRAINT fk_curriculums_track
        FOREIGN KEY (track_id) REFERENCES learning_tracks (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE curriculum_modules (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    curriculum_id BIGINT UNSIGNED NOT NULL,
    parent_module_id BIGINT UNSIGNED NULL,
    module_code VARCHAR(50) NOT NULL,
    name VARCHAR(200) NOT NULL,
    description TEXT NULL,
    sequence_number INT UNSIGNED NOT NULL DEFAULT 1,
    phase_name VARCHAR(100) NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_modules_curriculum_code (curriculum_id, module_code),
    UNIQUE KEY uq_modules_curriculum_sequence (curriculum_id, sequence_number),
    UNIQUE KEY uq_modules_id_curriculum (id, curriculum_id),
    CONSTRAINT chk_modules_not_own_parent
        CHECK (parent_module_id IS NULL OR parent_module_id <> id),
    CONSTRAINT fk_modules_curriculum
        FOREIGN KEY (curriculum_id) REFERENCES curriculums (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_modules_parent_same_curriculum
        FOREIGN KEY (parent_module_id, curriculum_id)
        REFERENCES curriculum_modules (id, curriculum_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE mentors (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    external_user_id VARCHAR(191) NULL,
    display_name VARCHAR(200) NOT NULL,
    email VARCHAR(254) NULL,
    status ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_mentors_external_user (external_user_id),
    UNIQUE KEY uq_mentors_email (email)
) ENGINE = InnoDB;

CREATE TABLE students (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    external_user_id VARCHAR(191) NULL,
    display_name VARCHAR(200) NOT NULL,
    email VARCHAR(254) NULL,
    status ENUM('active', 'inactive', 'withdrawn') NOT NULL DEFAULT 'active',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_students_external_user (external_user_id),
    UNIQUE KEY uq_students_email (email)
) ENGINE = InnoDB;

CREATE TABLE batches (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    program_id BIGINT UNSIGNED NOT NULL,
    track_id BIGINT UNSIGNED NOT NULL,
    batch_code VARCHAR(50) NOT NULL,
    name VARCHAR(200) NOT NULL,
    starts_on DATE NULL,
    ends_on DATE NULL,
    status ENUM('planned', 'active', 'completed', 'cancelled')
        NOT NULL DEFAULT 'planned',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_batches_code (batch_code),
    UNIQUE KEY uq_batches_id_track (id, track_id),
    CONSTRAINT chk_batches_dates
        CHECK (ends_on IS NULL OR starts_on IS NULL OR ends_on >= starts_on),
    CONSTRAINT fk_batches_program_track
        FOREIGN KEY (track_id, program_id)
        REFERENCES learning_tracks (id, program_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE batch_students (
    batch_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    enrolled_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    status ENUM('active', 'completed', 'withdrawn') NOT NULL DEFAULT 'active',
    PRIMARY KEY (batch_id, student_id),
    CONSTRAINT fk_batch_students_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_batch_students_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE squads (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    batch_id BIGINT UNSIGNED NOT NULL,
    squad_code VARCHAR(50) NOT NULL,
    name VARCHAR(150) NOT NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_squads_batch_code (batch_id, squad_code),
    UNIQUE KEY uq_squads_id_batch (id, batch_id),
    CONSTRAINT fk_squads_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE squad_members (
    squad_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    joined_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (squad_id, student_id),
    CONSTRAINT fk_squad_members_squad_batch
        FOREIGN KEY (squad_id, batch_id) REFERENCES squads (id, batch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_squad_members_batch_student
        FOREIGN KEY (batch_id, student_id) REFERENCES batch_students (batch_id, student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE lessons (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    module_id BIGINT UNSIGNED NOT NULL,
    lesson_code VARCHAR(50) NOT NULL,
    created_by_mentor_id BIGINT UNSIGNED NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_lessons_module_code (module_id, lesson_code),
    CONSTRAINT fk_lessons_module
        FOREIGN KEY (module_id) REFERENCES curriculum_modules (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_lessons_creator
        FOREIGN KEY (created_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE lesson_versions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    lesson_id BIGINT UNSIGNED NOT NULL,
    version_number INT UNSIGNED NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NULL,
    business_context TEXT NULL,
    concept_explanation MEDIUMTEXT NULL,
    demonstration_notes MEDIUMTEXT NULL,
    duration_minutes SMALLINT UNSIGNED NULL,
    difficulty ENUM('beginner', 'intermediate', 'advanced') NULL,
    status ENUM('draft', 'published', 'archived') NOT NULL DEFAULT 'draft',
    created_by_mentor_id BIGINT UNSIGNED NULL,
    published_at DATETIME(3) NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_lesson_versions_number (lesson_id, version_number),
    UNIQUE KEY uq_lesson_versions_id_lesson (id, lesson_id),
    CONSTRAINT fk_lesson_versions_lesson
        FOREIGN KEY (lesson_id) REFERENCES lessons (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_lesson_versions_creator
        FOREIGN KEY (created_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE lesson_version_prerequisites (
    lesson_version_id BIGINT UNSIGNED NOT NULL,
    prerequisite_lesson_version_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (lesson_version_id, prerequisite_lesson_version_id),
    CONSTRAINT chk_lesson_prerequisite_not_self
        CHECK (lesson_version_id <> prerequisite_lesson_version_id),
    CONSTRAINT fk_lesson_prerequisites_lesson
        FOREIGN KEY (lesson_version_id) REFERENCES lesson_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_lesson_prerequisites_prerequisite
        FOREIGN KEY (prerequisite_lesson_version_id) REFERENCES lesson_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE learning_objectives (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    lesson_version_id BIGINT UNSIGNED NOT NULL,
    objective_code VARCHAR(50) NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NULL,
    expected_outcome TEXT NOT NULL,
    sequence_number INT UNSIGNED NOT NULL DEFAULT 1,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_objectives_version_sequence (lesson_version_id, sequence_number),
    UNIQUE KEY uq_objectives_version_code (lesson_version_id, objective_code),
    CONSTRAINT fk_objectives_lesson_version
        FOREIGN KEY (lesson_version_id) REFERENCES lesson_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE skills (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    skill_code VARCHAR(50) NOT NULL,
    name VARCHAR(200) NOT NULL,
    description TEXT NULL,
    technology VARCHAR(100) NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_skills_code (skill_code)
) ENGINE = InnoDB;

CREATE TABLE objective_skills (
    objective_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (objective_id, skill_id),
    CONSTRAINT fk_objective_skills_objective
        FOREIGN KEY (objective_id) REFERENCES learning_objectives (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_objective_skills_skill
        FOREIGN KEY (skill_id) REFERENCES skills (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE activities (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    lesson_version_id BIGINT UNSIGNED NOT NULL,
    activity_code VARCHAR(50) NOT NULL,
    title VARCHAR(200) NOT NULL,
    activity_type ENUM(
        'coding_exercise', 'problem_solving', 'lab', 'research',
        'group_activity', 'debugging', 'assignment', 'project_task',
        'reflection', 'peer_review', 'other'
    ) NOT NULL,
    description TEXT NULL,
    problem_statement MEDIUMTEXT NOT NULL,
    expected_deliverables TEXT NOT NULL,
    difficulty ENUM('beginner', 'intermediate', 'advanced') NULL,
    estimated_minutes SMALLINT UNSIGNED NULL,
    submission_type ENUM(
        'text', 'file', 'repository_url', 'document_url', 'presentation',
        'demonstration', 'multiple', 'other'
    ) NOT NULL DEFAULT 'multiple',
    resubmissions_allowed BOOLEAN NOT NULL DEFAULT TRUE,
    max_attempts SMALLINT UNSIGNED NULL,
    status ENUM('draft', 'published', 'archived') NOT NULL DEFAULT 'draft',
    created_by_mentor_id BIGINT UNSIGNED NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_activities_lesson_code (lesson_version_id, activity_code),
    UNIQUE KEY uq_activities_id_lesson_version (id, lesson_version_id),
    CONSTRAINT chk_activity_max_attempts
        CHECK (max_attempts IS NULL OR max_attempts >= 1),
    CONSTRAINT fk_activities_lesson_version
        FOREIGN KEY (lesson_version_id) REFERENCES lesson_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_activities_creator
        FOREIGN KEY (created_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE learning_resources (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    resource_code VARCHAR(50) NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NULL,
    resource_type ENUM(
        'document', 'video', 'source_code', 'diagram', 'presentation',
        'external_reference', 'dataset', 'exercise', 'ai_resource', 'other'
    ) NOT NULL,
    visibility ENUM('mentor_only', 'enrolled_students', 'public', 'restricted')
        NOT NULL DEFAULT 'enrolled_students',
    uploaded_by_mentor_id BIGINT UNSIGNED NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_learning_resources_code (resource_code),
    CONSTRAINT fk_resources_uploader
        FOREIGN KEY (uploaded_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE resource_versions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    resource_id BIGINT UNSIGNED NOT NULL,
    version_number INT UNSIGNED NOT NULL,
    location VARCHAR(2048) NOT NULL,
    media_type VARCHAR(150) NULL,
    file_size_bytes BIGINT UNSIGNED NULL,
    technology VARCHAR(100) NULL,
    topic VARCHAR(200) NULL,
    license_name VARCHAR(200) NULL,
    license_url VARCHAR(2048) NULL,
    status ENUM('draft', 'published', 'archived') NOT NULL DEFAULT 'draft',
    created_by_mentor_id BIGINT UNSIGNED NULL,
    published_at DATETIME(3) NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_resource_versions_number (resource_id, version_number),
    CONSTRAINT fk_resource_versions_resource
        FOREIGN KEY (resource_id) REFERENCES learning_resources (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_resource_versions_creator
        FOREIGN KEY (created_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE resource_tags (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    tag_name VARCHAR(100) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_resource_tags_name (tag_name)
) ENGINE = InnoDB;

CREATE TABLE learning_resource_tags (
    resource_id BIGINT UNSIGNED NOT NULL,
    tag_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (resource_id, tag_id),
    CONSTRAINT fk_learning_resource_tags_resource
        FOREIGN KEY (resource_id) REFERENCES learning_resources (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_learning_resource_tags_tag
        FOREIGN KEY (tag_id) REFERENCES resource_tags (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE lesson_resource_associations (
    lesson_version_id BIGINT UNSIGNED NOT NULL,
    resource_version_id BIGINT UNSIGNED NOT NULL,
    sequence_number INT UNSIGNED NOT NULL DEFAULT 1,
    association_note VARCHAR(500) NULL,
    PRIMARY KEY (lesson_version_id, resource_version_id),
    CONSTRAINT fk_lesson_resources_lesson
        FOREIGN KEY (lesson_version_id) REFERENCES lesson_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_lesson_resources_resource_version
        FOREIGN KEY (resource_version_id) REFERENCES resource_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE activity_resource_associations (
    activity_id BIGINT UNSIGNED NOT NULL,
    resource_version_id BIGINT UNSIGNED NOT NULL,
    sequence_number INT UNSIGNED NOT NULL DEFAULT 1,
    association_note VARCHAR(500) NULL,
    PRIMARY KEY (activity_id, resource_version_id),
    CONSTRAINT fk_activity_resources_activity
        FOREIGN KEY (activity_id) REFERENCES activities (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_activity_resources_resource_version
        FOREIGN KEY (resource_version_id) REFERENCES resource_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE resource_access_grants (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    resource_id BIGINT UNSIGNED NOT NULL,
    target_type ENUM('student', 'batch', 'squad') NOT NULL,
    student_id BIGINT UNSIGNED NULL,
    batch_id BIGINT UNSIGNED NULL,
    squad_id BIGINT UNSIGNED NULL,
    granted_by_mentor_id BIGINT UNSIGNED NULL,
    granted_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_resource_access_student (resource_id, student_id),
    UNIQUE KEY uq_resource_access_batch (resource_id, batch_id),
    UNIQUE KEY uq_resource_access_squad (resource_id, squad_id),
    CONSTRAINT chk_resource_access_target
        CHECK (
            (target_type = 'student' AND student_id IS NOT NULL AND batch_id IS NULL AND squad_id IS NULL)
            OR (target_type = 'batch' AND student_id IS NULL AND batch_id IS NOT NULL AND squad_id IS NULL)
            OR (target_type = 'squad' AND student_id IS NULL AND batch_id IS NULL AND squad_id IS NOT NULL)
        ),
    CONSTRAINT fk_resource_access_resource
        FOREIGN KEY (resource_id) REFERENCES learning_resources (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_resource_access_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_resource_access_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_resource_access_squad
        FOREIGN KEY (squad_id) REFERENCES squads (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_resource_access_grantor
        FOREIGN KEY (granted_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE lesson_batch_assignments (
    lesson_version_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NOT NULL,
    assigned_by_mentor_id BIGINT UNSIGNED NULL,
    assigned_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    available_from DATETIME(3) NULL,
    available_until DATETIME(3) NULL,
    PRIMARY KEY (lesson_version_id, batch_id),
    CONSTRAINT chk_lesson_assignment_window
        CHECK (available_until IS NULL OR available_from IS NULL OR available_until >= available_from),
    CONSTRAINT fk_lesson_batch_assignments_lesson
        FOREIGN KEY (lesson_version_id) REFERENCES lesson_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_lesson_batch_assignments_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_lesson_batch_assignments_mentor
        FOREIGN KEY (assigned_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE scheduled_sessions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    batch_id BIGINT UNSIGNED NOT NULL,
    lesson_version_id BIGINT UNSIGNED NOT NULL,
    activity_id BIGINT UNSIGNED NULL,
    mentor_id BIGINT UNSIGNED NULL,
    title VARCHAR(200) NOT NULL,
    planned_start DATETIME(3) NOT NULL,
    planned_end DATETIME(3) NOT NULL,
    actual_start DATETIME(3) NULL,
    actual_end DATETIME(3) NULL,
    status ENUM('planned', 'in_progress', 'completed', 'cancelled', 'rescheduled')
        NOT NULL DEFAULT 'planned',
    notes TEXT NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    CONSTRAINT chk_scheduled_session_planned_time CHECK (planned_end > planned_start),
    CONSTRAINT chk_scheduled_session_actual_time
        CHECK (actual_end IS NULL OR actual_start IS NULL OR actual_end >= actual_start),
    CONSTRAINT fk_scheduled_sessions_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_scheduled_sessions_lesson
        FOREIGN KEY (lesson_version_id) REFERENCES lesson_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_scheduled_sessions_activity
        FOREIGN KEY (activity_id, lesson_version_id)
        REFERENCES activities (id, lesson_version_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_scheduled_sessions_mentor
        FOREIGN KEY (mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE rubrics (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    rubric_code VARCHAR(50) NOT NULL,
    name VARCHAR(200) NOT NULL,
    description TEXT NULL,
    created_by_mentor_id BIGINT UNSIGNED NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_rubrics_code (rubric_code),
    CONSTRAINT fk_rubrics_creator
        FOREIGN KEY (created_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE rubric_criteria (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    rubric_id BIGINT UNSIGNED NOT NULL,
    criterion_name VARCHAR(200) NOT NULL,
    description TEXT NULL,
    max_score DECIMAL(7,2) NOT NULL,
    sequence_number INT UNSIGNED NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    UNIQUE KEY uq_rubric_criteria_sequence (rubric_id, sequence_number),
    CONSTRAINT chk_rubric_criterion_score CHECK (max_score > 0),
    CONSTRAINT fk_rubric_criteria_rubric
        FOREIGN KEY (rubric_id) REFERENCES rubrics (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE activity_rubrics (
    activity_id BIGINT UNSIGNED NOT NULL,
    rubric_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (activity_id, rubric_id),
    CONSTRAINT fk_activity_rubrics_activity
        FOREIGN KEY (activity_id) REFERENCES activities (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_activity_rubrics_rubric
        FOREIGN KEY (rubric_id) REFERENCES rubrics (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE activity_assignments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    activity_id BIGINT UNSIGNED NOT NULL,
    target_type ENUM('student', 'squad', 'batch') NOT NULL,
    target_student_id BIGINT UNSIGNED NULL,
    target_squad_id BIGINT UNSIGNED NULL,
    target_batch_id BIGINT UNSIGNED NULL,
    assigned_by_mentor_id BIGINT UNSIGNED NULL,
    assigned_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    available_from DATETIME(3) NULL,
    due_at DATETIME(3) NULL,
    status ENUM('assigned', 'in_progress', 'submitted', 'evaluated', 'completed', 'cancelled')
        NOT NULL DEFAULT 'assigned',
    instructions TEXT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_activity_assignment_id_activity (id, activity_id),
    KEY ix_activity_assignments_student (target_student_id, status),
    KEY ix_activity_assignments_squad (target_squad_id, status),
    KEY ix_activity_assignments_batch (target_batch_id, status),
    CONSTRAINT chk_activity_assignment_target
        CHECK (
            (target_type = 'student' AND target_student_id IS NOT NULL AND target_squad_id IS NULL AND target_batch_id IS NULL)
            OR (target_type = 'squad' AND target_student_id IS NULL AND target_squad_id IS NOT NULL AND target_batch_id IS NULL)
            OR (target_type = 'batch' AND target_student_id IS NULL AND target_squad_id IS NULL AND target_batch_id IS NOT NULL)
        ),
    CONSTRAINT chk_activity_assignment_due
        CHECK (due_at IS NULL OR available_from IS NULL OR due_at >= available_from),
    CONSTRAINT fk_activity_assignments_activity
        FOREIGN KEY (activity_id) REFERENCES activities (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_activity_assignments_student
        FOREIGN KEY (target_student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_activity_assignments_squad
        FOREIGN KEY (target_squad_id) REFERENCES squads (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_activity_assignments_batch
        FOREIGN KEY (target_batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_activity_assignments_mentor
        FOREIGN KEY (assigned_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE submissions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    assignment_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    attempt_number SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    submission_type ENUM(
        'text', 'file', 'repository_url', 'document_url', 'presentation',
        'demonstration', 'multiple', 'other'
    ) NOT NULL,
    content MEDIUMTEXT NULL,
    submitted_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    status ENUM('submitted', 'under_review', 'evaluated', 'needs_revision', 'accepted')
        NOT NULL DEFAULT 'submitted',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_submissions_attempt (assignment_id, student_id, attempt_number),
    UNIQUE KEY uq_submissions_id_student (id, student_id),
    KEY ix_submissions_student_status (student_id, status),
    CONSTRAINT chk_submission_attempt CHECK (attempt_number >= 1),
    CONSTRAINT fk_submissions_assignment
        FOREIGN KEY (assignment_id) REFERENCES activity_assignments (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_submissions_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE submission_files (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    submission_id BIGINT UNSIGNED NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    location VARCHAR(2048) NOT NULL,
    media_type VARCHAR(150) NULL,
    file_size_bytes BIGINT UNSIGNED NULL,
    uploaded_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    CONSTRAINT fk_submission_files_submission
        FOREIGN KEY (submission_id) REFERENCES submissions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE submission_evaluations (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    submission_id BIGINT UNSIGNED NOT NULL,
    evaluated_by_mentor_id BIGINT UNSIGNED NULL,
    overall_score DECIMAL(7,2) NULL,
    outcome ENUM('pass', 'needs_revision', 'incomplete') NOT NULL,
    overall_feedback TEXT NULL,
    evaluated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_submission_evaluations_id_submission (id, submission_id),
    CONSTRAINT chk_submission_evaluation_score CHECK (overall_score IS NULL OR overall_score >= 0),
    CONSTRAINT fk_submission_evaluations_submission
        FOREIGN KEY (submission_id) REFERENCES submissions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_submission_evaluations_mentor
        FOREIGN KEY (evaluated_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE evaluation_criterion_scores (
    evaluation_id BIGINT UNSIGNED NOT NULL,
    criterion_id BIGINT UNSIGNED NOT NULL,
    score DECIMAL(7,2) NOT NULL,
    feedback TEXT NULL,
    PRIMARY KEY (evaluation_id, criterion_id),
    CONSTRAINT chk_evaluation_criterion_score CHECK (score >= 0),
    CONSTRAINT fk_criterion_scores_evaluation
        FOREIGN KEY (evaluation_id) REFERENCES submission_evaluations (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_criterion_scores_criterion
        FOREIGN KEY (criterion_id) REFERENCES rubric_criteria (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE lesson_progress (
    student_id BIGINT UNSIGNED NOT NULL,
    lesson_version_id BIGINT UNSIGNED NOT NULL,
    status ENUM('not_started', 'in_progress', 'completed') NOT NULL DEFAULT 'not_started',
    started_at DATETIME(3) NULL,
    completed_at DATETIME(3) NULL,
    completion_evidence TEXT NULL,
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (student_id, lesson_version_id),
    CONSTRAINT chk_lesson_progress_completion
        CHECK (completed_at IS NULL OR started_at IS NULL OR completed_at >= started_at),
    CONSTRAINT fk_lesson_progress_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_lesson_progress_lesson
        FOREIGN KEY (lesson_version_id) REFERENCES lesson_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE student_objective_progress (
    student_id BIGINT UNSIGNED NOT NULL,
    objective_id BIGINT UNSIGNED NOT NULL,
    mastery_level TINYINT UNSIGNED NOT NULL DEFAULT 0,
    status ENUM('not_started', 'introduced', 'practicing', 'independent', 'applied', 'proficient')
        NOT NULL DEFAULT 'not_started',
    assessed_by_mentor_id BIGINT UNSIGNED NULL,
    assessed_at DATETIME(3) NULL,
    mentor_observation TEXT NULL,
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (student_id, objective_id),
    CONSTRAINT chk_objective_mastery_level CHECK (mastery_level <= 5),
    CONSTRAINT fk_objective_progress_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_objective_progress_objective
        FOREIGN KEY (objective_id) REFERENCES learning_objectives (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_objective_progress_mentor
        FOREIGN KEY (assessed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE student_skill_progress (
    student_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    mastery_level TINYINT UNSIGNED NOT NULL DEFAULT 0,
    assessed_by_mentor_id BIGINT UNSIGNED NULL,
    assessed_at DATETIME(3) NULL,
    mentor_observation TEXT NULL,
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (student_id, skill_id),
    CONSTRAINT chk_skill_mastery_level CHECK (mastery_level <= 5),
    CONSTRAINT fk_skill_progress_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_skill_progress_skill
        FOREIGN KEY (skill_id) REFERENCES skills (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_skill_progress_mentor
        FOREIGN KEY (assessed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE skill_evidence (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    objective_id BIGINT UNSIGNED NULL,
    submission_id BIGINT UNSIGNED NULL,
    observed_by_mentor_id BIGINT UNSIGNED NULL,
    evidence_type ENUM('submission', 'observation', 'project', 'assessment', 'other')
        NOT NULL,
    evidence_description TEXT NOT NULL,
    demonstrated_level TINYINT UNSIGNED NOT NULL,
    recorded_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_skill_evidence_student_skill (student_id, skill_id, recorded_at),
    CONSTRAINT chk_skill_evidence_level CHECK (demonstrated_level <= 5),
    CONSTRAINT chk_skill_evidence_source
        CHECK (submission_id IS NOT NULL OR observed_by_mentor_id IS NOT NULL),
    CONSTRAINT fk_skill_evidence_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_skill_evidence_skill
        FOREIGN KEY (skill_id) REFERENCES skills (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_skill_evidence_objective
        FOREIGN KEY (objective_id) REFERENCES learning_objectives (id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_skill_evidence_submission
        FOREIGN KEY (submission_id) REFERENCES submissions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_skill_evidence_mentor
        FOREIGN KEY (observed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE audit_history (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    actor_mentor_id BIGINT UNSIGNED NULL,
    actor_student_id BIGINT UNSIGNED NULL,
    entity_type VARCHAR(100) NOT NULL,
    entity_id BIGINT UNSIGNED NOT NULL,
    action ENUM('created', 'updated', 'published', 'archived', 'deleted', 'accessed')
        NOT NULL,
    change_summary JSON NULL,
    occurred_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_audit_entity (entity_type, entity_id, occurred_at),
    KEY ix_audit_actor_mentor (actor_mentor_id, occurred_at),
    KEY ix_audit_actor_student (actor_student_id, occurred_at),
    CONSTRAINT chk_audit_single_actor
        CHECK (actor_mentor_id IS NULL OR actor_student_id IS NULL),
    CONSTRAINT fk_audit_mentor
        FOREIGN KEY (actor_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_audit_student
        FOREIGN KEY (actor_student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

-- Sample data for a freshly created database.
INSERT INTO programs (id, program_code, name, description, duration_months, status) VALUES
    (1, 'FULLSTACK-2025', 'Full Stack Web Development', 'A practical full stack development program.', 6, 'active');

INSERT INTO learning_tracks (id, program_id, track_code, name, technology, description, status) VALUES
    (1, 1, 'WEB-FOUNDATIONS', 'Web Development Foundations', 'JavaScript', 'Core browser and JavaScript skills.', 'active');

INSERT INTO curriculums (
    id, track_id, curriculum_code, title, description, version_number, status, published_at
) VALUES (
    1, 1, 'WEB-FOUNDATIONS-V1', 'Web Foundations Curriculum',
    'A structured introduction to modern web development.', 1, 'published',
    '2025-01-10 09:00:00.000'
);

INSERT INTO curriculum_modules (
    id, curriculum_id, parent_module_id, module_code, name, description, sequence_number, phase_name
) VALUES (
    1, 1, NULL, 'JS-CORE', 'JavaScript Core',
    'Language fundamentals, browser APIs, and asynchronous programming.', 1, 'Foundations'
);

INSERT INTO curriculum_modules (
    id, curriculum_id, parent_module_id, module_code, name, description, sequence_number, phase_name
) VALUES (
    2, 1, 1, 'JS-DOM', 'DOM and Events',
    'Selecting elements, responding to events, and updating the page.', 2, 'Browser Development'
);

INSERT INTO mentors (id, external_user_id, display_name, email, status) VALUES
    (1, 'mentor-001', 'Priya Mehta', 'priya.mehta@example.com', 'active'),
    (2, 'mentor-002', 'Kunal Joshi', 'kunal.joshi@example.com', 'active');

INSERT INTO students (id, external_user_id, display_name, email, status) VALUES
    (1, 'student-001', 'Aarav Patel', 'aarav.patel@example.com', 'active'),
    (2, 'student-002', 'Maya Shah', 'maya.shah@example.com', 'active'),
    (3, 'student-003', 'Rohan Desai', 'rohan.desai@example.com', 'active');

INSERT INTO batches (
    id, program_id, track_id, batch_code, name, starts_on, ends_on, status
) VALUES (
    1, 1, 1, 'FS-2025-01', 'Full Stack January 2025',
    '2025-01-15', '2025-07-15', 'active'
);

INSERT INTO batch_students (batch_id, student_id, enrolled_at, status) VALUES
    (1, 1, '2025-01-15 09:00:00.000', 'active'),
    (1, 2, '2025-01-15 09:05:00.000', 'active'),
    (1, 3, '2025-01-20 09:00:00.000', 'active');

INSERT INTO squads (id, batch_id, squad_code, name) VALUES
    (1, 1, 'SQUAD-A', 'Frontend Explorers');

INSERT INTO squad_members (squad_id, batch_id, student_id, joined_at) VALUES
    (1, 1, 1, '2025-01-15 09:10:00.000'),
    (1, 1, 2, '2025-01-15 09:10:00.000');

INSERT INTO lessons (id, module_id, lesson_code, created_by_mentor_id) VALUES
    (1, 1, 'JS-VARIABLES', 1),
    (2, 2, 'DOM-SELECTORS', 1);

INSERT INTO lesson_versions (
    id, lesson_id, version_number, title, description, business_context,
    concept_explanation, demonstration_notes, duration_minutes, difficulty,
    status, created_by_mentor_id, published_at
) VALUES
    (1, 1, 1, 'JavaScript Variables and Data Types',
     'Declare variables and work with common JavaScript types.',
     'Reliable data handling is essential for interactive web applications.',
     'Compare let, const, primitive values, and basic type conversion.',
     'Demonstrate declarations and inspect values in the browser console.',
     60, 'beginner', 'published', 1, '2025-01-12 10:00:00.000'),
    (2, 2, 1, 'Selecting DOM Elements',
     'Find and inspect elements in a web document.',
     'Web interfaces need to locate page elements before they can respond to users.',
     'Use querySelector and querySelectorAll to select elements.',
     'Select a heading and a group of buttons, then inspect the results.',
     50, 'beginner', 'published', 1, '2025-01-14 10:00:00.000');

INSERT INTO lesson_version_prerequisites (
    lesson_version_id, prerequisite_lesson_version_id
) VALUES
    (2, 1);

INSERT INTO learning_objectives (
    id, lesson_version_id, objective_code, title, description,
    expected_outcome, sequence_number
) VALUES
    (1, 1, 'OBJ-JS-01', 'Choose variable declarations',
     'Distinguish between bindings that can be reassigned and constants.',
     'Declare values with let or const appropriately and explain the choice.', 1),
    (2, 2, 'OBJ-DOM-01', 'Select document elements',
     'Use standard DOM selectors to locate elements.',
     'Select a single element and a collection of matching elements.', 1);

INSERT INTO skills (id, skill_code, name, description, technology) VALUES
    (1, 'JS-FUNDAMENTALS', 'JavaScript Fundamentals', 'Write and explain basic JavaScript.', 'JavaScript'),
    (2, 'DOM-SELECTION', 'DOM Selection', 'Locate elements in a browser document.', 'JavaScript');

INSERT INTO objective_skills (objective_id, skill_id) VALUES
    (1, 1),
    (2, 2);

INSERT INTO activities (
    id, lesson_version_id, activity_code, title, activity_type, description,
    problem_statement, expected_deliverables, difficulty, estimated_minutes,
    submission_type, resubmissions_allowed, max_attempts, status, created_by_mentor_id
) VALUES (
    1, 1, 'ACT-VARIABLES-01', 'Build a Profile Summary',
    'coding_exercise', 'Practice declarations and string interpolation.',
    'Create a small JavaScript program that stores a learner name, course, and progress percentage, then prints a readable profile summary.',
    'Submit the JavaScript source and a short explanation of each variable declaration.',
    'beginner', 35, 'text', TRUE, 3, 'published', 1
);

INSERT INTO learning_resources (
    id, resource_code, title, description, resource_type, visibility, uploaded_by_mentor_id
) VALUES (
    1, 'RES-JS-VARIABLES', 'JavaScript Variables Quick Reference',
    'A concise reference for variable declarations and basic types.',
    'document', 'enrolled_students', 1
);

INSERT INTO resource_versions (
    id, resource_id, version_number, location, media_type, file_size_bytes,
    technology, topic, license_name, status, created_by_mentor_id, published_at
) VALUES (
    1, 1, 1, 'https://example.com/resources/javascript-variables.pdf',
    'application/pdf', 245760, 'JavaScript', 'variables',
    'TFL Learning Materials', 'published', 1, '2025-01-12 10:30:00.000'
);

INSERT INTO resource_tags (id, tag_name) VALUES
    (1, 'javascript'),
    (2, 'beginner');

INSERT INTO learning_resource_tags (resource_id, tag_id) VALUES
    (1, 1),
    (1, 2);

INSERT INTO lesson_resource_associations (
    lesson_version_id, resource_version_id, sequence_number, association_note
) VALUES (
    1, 1, 1, 'Review this quick reference before attempting the exercise.'
);

INSERT INTO activity_resource_associations (
    activity_id, resource_version_id, sequence_number, association_note
) VALUES (
    1, 1, 1, 'Use as a reference while completing the activity.'
);

INSERT INTO resource_access_grants (
    id, resource_id, target_type, batch_id, granted_by_mentor_id, granted_at
) VALUES (
    1, 1, 'batch', 1, 1, '2025-01-15 09:00:00.000'
);

INSERT INTO lesson_batch_assignments (
    lesson_version_id, batch_id, assigned_by_mentor_id, assigned_at, available_from
) VALUES (
    1, 1, 1, '2025-01-15 09:00:00.000', '2025-01-15 09:00:00.000'
);

INSERT INTO scheduled_sessions (
    id, batch_id, lesson_version_id, activity_id, mentor_id, title,
    planned_start, planned_end, actual_start, actual_end, status, notes
) VALUES (
    1, 1, 1, 1, 1, 'JavaScript Variables Workshop',
    '2025-02-03 09:00:00.000', '2025-02-03 11:00:00.000',
    '2025-02-03 09:05:00.000', '2025-02-03 10:55:00.000',
    'completed', 'Learners completed the profile summary exercise.'
);

INSERT INTO rubrics (id, rubric_code, name, description, created_by_mentor_id) VALUES
    (1, 'RUBRIC-JS-01', 'JavaScript Exercise Rubric', 'Evaluates correctness and explanation.', 1);

INSERT INTO rubric_criteria (
    id, rubric_id, criterion_name, description, max_score, sequence_number
) VALUES
    (1, 1, 'Correctness', 'The program produces the expected profile summary.', 60.00, 1),
    (2, 1, 'Explanation', 'The learner explains the variable choices clearly.', 40.00, 2);

INSERT INTO activity_rubrics (activity_id, rubric_id) VALUES
    (1, 1);

INSERT INTO activity_assignments (
    id, activity_id, target_type, target_student_id, assigned_by_mentor_id,
    assigned_at, available_from, due_at, status, instructions
) VALUES (
    1, 1, 'student', 1, 1, '2025-02-03 11:00:00.000',
    '2025-02-03 11:00:00.000', '2025-02-10 23:59:00.000',
    'evaluated', 'Submit your code and a brief explanation.'
);

INSERT INTO submissions (
    id, assignment_id, student_id, attempt_number, submission_type,
    content, submitted_at, status
) VALUES (
    1, 1, 1, 1, 'text',
    'const learnerName = "Aarav";\nconst courseName = "Web Development";\nlet progress = 25;\nconsole.log(`${learnerName} is learning ${courseName} (${progress}% complete).`);',
    '2025-02-07 15:30:00.000', 'evaluated'
);

INSERT INTO submission_files (
    id, submission_id, file_name, location, media_type, file_size_bytes
) VALUES (
    1, 1, 'profile-summary.js',
    'https://example.com/submissions/1/profile-summary.js',
    'text/javascript', 256
);

INSERT INTO submission_evaluations (
    id, submission_id, evaluated_by_mentor_id, overall_score,
    outcome, overall_feedback, evaluated_at
) VALUES (
    1, 1, 1, 88.00, 'pass',
    'Clear output and appropriate use of const and let. Consider adding input validation.',
    '2025-02-08 10:00:00.000'
);

INSERT INTO evaluation_criterion_scores (evaluation_id, criterion_id, score, feedback) VALUES
    (1, 1, 54.00, 'The output meets the requirements.'),
    (1, 2, 34.00, 'The explanation is clear and mostly complete.');

INSERT INTO lesson_progress (
    student_id, lesson_version_id, status, started_at, completed_at, completion_evidence
) VALUES
    (1, 1, 'completed', '2025-02-03 09:00:00.000', '2025-02-07 15:30:00.000',
     'Completed the profile summary activity and passed its evaluation.'),
    (2, 1, 'in_progress', '2025-02-04 09:00:00.000', NULL, NULL);

INSERT INTO student_objective_progress (
    student_id, objective_id, mastery_level, status, assessed_by_mentor_id,
    assessed_at, mentor_observation
) VALUES (
    1, 1, 4, 'applied', 1, '2025-02-08 10:00:00.000',
    'Applied variable declarations correctly in the submitted exercise.'
);

INSERT INTO student_skill_progress (
    student_id, skill_id, mastery_level, assessed_by_mentor_id, assessed_at, mentor_observation
) VALUES (
    1, 1, 4, 1, '2025-02-08 10:00:00.000',
    'Demonstrated solid understanding of basic JavaScript declarations.'
);

INSERT INTO skill_evidence (
    id, student_id, skill_id, objective_id, submission_id, observed_by_mentor_id,
    evidence_type, evidence_description, demonstrated_level, recorded_at
) VALUES (
    1, 1, 1, 1, 1, 1, 'submission',
    'Profile summary submission demonstrates correct variable usage.',
    4, '2025-02-08 10:00:00.000'
);

INSERT INTO audit_history (
    id, actor_mentor_id, actor_student_id, entity_type, entity_id,
    action, change_summary, occurred_at
) VALUES
    (1, 1, NULL, 'lesson_version', 1, 'published',
     JSON_OBJECT('title', 'JavaScript Variables and Data Types', 'version', 1),
     '2025-01-12 10:00:00.000'),
    (2, NULL, 1, 'submission', 1, 'created',
     JSON_OBJECT('assignment_id', 1, 'attempt_number', 1),
     '2025-02-07 15:30:00.000'),
    (3, 1, NULL, 'submission_evaluation', 1, 'created',
     JSON_OBJECT('outcome', 'pass', 'overall_score', 88),
     '2025-02-08 10:00:00.000');
