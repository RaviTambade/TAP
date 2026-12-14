CREATE DATABASE IF NOT EXISTS tflmentor_guidance
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE tflmentor_guidance;

CREATE TABLE mentors (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    external_user_id VARCHAR(191) NULL,
    display_name VARCHAR(200) NOT NULL,
    email VARCHAR(254) NULL,
    status ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_guidance_mentors_external_user (external_user_id),
    UNIQUE KEY uq_guidance_mentors_email (email)
) ENGINE = InnoDB;

CREATE TABLE students (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    external_user_id VARCHAR(191) NULL,
    display_name VARCHAR(200) NOT NULL,
    email VARCHAR(254) NULL,
    status ENUM('active', 'inactive', 'withdrawn') NOT NULL DEFAULT 'active',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_guidance_students_external_user (external_user_id),
    UNIQUE KEY uq_guidance_students_email (email)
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
    UNIQUE KEY uq_guidance_batches_code (batch_code),
    CONSTRAINT chk_guidance_batch_dates
        CHECK (ends_on IS NULL OR starts_on IS NULL OR ends_on >= starts_on)
) ENGINE = InnoDB;

CREATE TABLE batch_students (
    batch_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    enrolled_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    status ENUM('active', 'completed', 'withdrawn') NOT NULL DEFAULT 'active',
    PRIMARY KEY (batch_id, student_id),
    CONSTRAINT fk_guidance_batch_students_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_guidance_batch_students_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE squads (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    batch_id BIGINT UNSIGNED NOT NULL,
    squad_code VARCHAR(50) NOT NULL,
    name VARCHAR(150) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_guidance_squads_batch_code (batch_id, squad_code),
    UNIQUE KEY uq_guidance_squads_id_batch (id, batch_id),
    CONSTRAINT fk_guidance_squads_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE squad_members (
    squad_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    joined_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (squad_id, student_id),
    CONSTRAINT fk_guidance_squad_members_squad
        FOREIGN KEY (squad_id, batch_id) REFERENCES squads (id, batch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_guidance_squad_members_enrollment
        FOREIGN KEY (batch_id, student_id) REFERENCES batch_students (batch_id, student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE guidance_areas (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    area_code VARCHAR(50) NOT NULL,
    name VARCHAR(150) NOT NULL,
    description TEXT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_guidance_areas_code (area_code)
) ENGINE = InnoDB;

CREATE TABLE mentor_expertise (
    mentor_id BIGINT UNSIGNED NOT NULL,
    guidance_area_id BIGINT UNSIGNED NOT NULL,
    expertise_description VARCHAR(500) NULL,
    PRIMARY KEY (mentor_id, guidance_area_id),
    CONSTRAINT fk_mentor_expertise_mentor
        FOREIGN KEY (mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_mentor_expertise_area
        FOREIGN KEY (guidance_area_id) REFERENCES guidance_areas (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE mentor_assignments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    mentor_id BIGINT UNSIGNED NOT NULL,
    target_type ENUM('student', 'squad', 'batch') NOT NULL,
    student_id BIGINT UNSIGNED NULL,
    squad_id BIGINT UNSIGNED NULL,
    batch_id BIGINT UNSIGNED NULL,
    assignment_type ENUM('primary', 'specialist', 'coordinator', 'placement')
        NOT NULL DEFAULT 'specialist',
    assigned_by_mentor_id BIGINT UNSIGNED NULL,
    starts_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    ended_at DATETIME(3) NULL,
    assignment_notes TEXT NULL,
    active_primary_student_id BIGINT UNSIGNED
        GENERATED ALWAYS AS (
            CASE
                WHEN target_type = 'student'
                    AND assignment_type = 'primary'
                    AND ended_at IS NULL
                THEN student_id
                ELSE NULL
            END
        ) STORED,
    PRIMARY KEY (id),
    UNIQUE KEY uq_mentor_assignments_active_primary (active_primary_student_id),
    KEY ix_mentor_assignments_mentor_dates (mentor_id, starts_at, ended_at),
    KEY ix_mentor_assignments_student_dates (student_id, starts_at, ended_at),
    KEY ix_mentor_assignments_squad_dates (squad_id, starts_at, ended_at),
    KEY ix_mentor_assignments_batch_dates (batch_id, starts_at, ended_at),
    CONSTRAINT chk_mentor_assignment_target
        CHECK (
            (target_type = 'student' AND student_id IS NOT NULL AND squad_id IS NULL AND batch_id IS NULL)
            OR (target_type = 'squad' AND student_id IS NULL AND squad_id IS NOT NULL AND batch_id IS NULL)
            OR (target_type = 'batch' AND student_id IS NULL AND squad_id IS NULL AND batch_id IS NOT NULL)
        ),
    CONSTRAINT chk_mentor_assignment_dates
        CHECK (ended_at IS NULL OR ended_at >= starts_at),
    CONSTRAINT fk_mentor_assignments_mentor
        FOREIGN KEY (mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_mentor_assignments_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_mentor_assignments_squad
        FOREIGN KEY (squad_id) REFERENCES squads (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_mentor_assignments_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_mentor_assignments_assigner
        FOREIGN KEY (assigned_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE mentor_assignment_areas (
    mentor_assignment_id BIGINT UNSIGNED NOT NULL,
    guidance_area_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (mentor_assignment_id, guidance_area_id),
    CONSTRAINT fk_mentor_assignment_areas_assignment
        FOREIGN KEY (mentor_assignment_id) REFERENCES mentor_assignments (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_mentor_assignment_areas_area
        FOREIGN KEY (guidance_area_id) REFERENCES guidance_areas (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE mentoring_sessions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    session_code VARCHAR(50) NOT NULL,
    mentor_id BIGINT UNSIGNED NOT NULL,
    title VARCHAR(200) NOT NULL,
    session_type ENUM(
        'one_to_one', 'squad', 'technical_doubt', 'architecture_review',
        'code_review', 'mock_interview', 'career_discussion',
        'performance_improvement', 'other'
    ) NOT NULL,
    topic VARCHAR(200) NULL,
    scheduled_at DATETIME(3) NOT NULL,
    duration_minutes SMALLINT UNSIGNED NOT NULL,
    status ENUM('scheduled', 'in_progress', 'completed', 'cancelled', 'rescheduled')
        NOT NULL DEFAULT 'scheduled',
    outcome_summary TEXT NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_mentoring_sessions_code (session_code),
    KEY ix_mentoring_sessions_mentor_schedule (mentor_id, scheduled_at, status),
    CONSTRAINT chk_mentoring_session_duration CHECK (duration_minutes > 0),
    CONSTRAINT fk_mentoring_sessions_mentor
        FOREIGN KEY (mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE session_participants (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    session_id BIGINT UNSIGNED NOT NULL,
    participant_type ENUM('student', 'squad', 'mentor') NOT NULL,
    student_id BIGINT UNSIGNED NULL,
    squad_id BIGINT UNSIGNED NULL,
    mentor_id BIGINT UNSIGNED NULL,
    attendance_status ENUM('invited', 'accepted', 'attended', 'absent', 'declined')
        NOT NULL DEFAULT 'invited',
    PRIMARY KEY (id),
    UNIQUE KEY uq_session_participants_student (session_id, student_id),
    UNIQUE KEY uq_session_participants_squad (session_id, squad_id),
    UNIQUE KEY uq_session_participants_mentor (session_id, mentor_id),
    CONSTRAINT chk_session_participant_target
        CHECK (
            (participant_type = 'student' AND student_id IS NOT NULL AND squad_id IS NULL AND mentor_id IS NULL)
            OR (participant_type = 'squad' AND student_id IS NULL AND squad_id IS NOT NULL AND mentor_id IS NULL)
            OR (participant_type = 'mentor' AND student_id IS NULL AND squad_id IS NULL AND mentor_id IS NOT NULL)
        ),
    CONSTRAINT fk_session_participants_session
        FOREIGN KEY (session_id) REFERENCES mentoring_sessions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_session_participants_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_session_participants_squad
        FOREIGN KEY (squad_id) REFERENCES squads (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_session_participants_mentor
        FOREIGN KEY (mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE session_notes (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    session_id BIGINT UNSIGNED NOT NULL,
    author_mentor_id BIGINT UNSIGNED NOT NULL,
    visibility ENUM('student_visible', 'mentor_only', 'coordinator_restricted')
        NOT NULL DEFAULT 'mentor_only',
    note_type ENUM('discussion', 'observation', 'decision', 'commitment', 'summary')
        NOT NULL,
    note_text MEDIUMTEXT NOT NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_session_notes_session_visibility (session_id, visibility),
    CONSTRAINT fk_session_notes_session
        FOREIGN KEY (session_id) REFERENCES mentoring_sessions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_session_notes_author
        FOREIGN KEY (author_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE feedback_categories (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    category_code VARCHAR(50) NOT NULL,
    name VARCHAR(100) NOT NULL,
    description TEXT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_feedback_categories_code (category_code)
) ENGINE = InnoDB;

INSERT INTO feedback_categories (category_code, name, description) VALUES
    ('technical', 'Technical', 'Technical knowledge and implementation'),
    ('programming', 'Programming', 'Programming practices and code quality'),
    ('problem_solving', 'Problem solving', 'Reasoning and decomposition'),
    ('communication', 'Communication', 'Technical and interpersonal communication'),
    ('teamwork', 'Teamwork', 'Collaboration and squad participation'),
    ('ownership', 'Ownership', 'Responsibility and delivery'),
    ('professional', 'Professional', 'Professional development'),
    ('project', 'Project', 'Project delivery and engineering practice')
ON DUPLICATE KEY UPDATE
    name = VALUES(name),
    description = VALUES(description);

CREATE TABLE mentor_observations (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    mentor_id BIGINT UNSIGNED NOT NULL,
    session_id BIGINT UNSIGNED NULL,
    guidance_area_id BIGINT UNSIGNED NULL,
    context TEXT NOT NULL,
    observed_behavior TEXT NOT NULL,
    impact TEXT NULL,
    source_type ENUM(
        'session', 'assessment', 'assignment', 'project_review',
        'demonstration', 'mentor_observation', 'other'
    ) NOT NULL,
    source_system VARCHAR(100) NULL,
    source_record_id VARCHAR(191) NULL,
    visibility ENUM('mentor_only', 'coordinator_restricted') NOT NULL DEFAULT 'mentor_only',
    observed_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_mentor_observations_student_time (student_id, observed_at),
    CONSTRAINT fk_mentor_observations_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_mentor_observations_mentor
        FOREIGN KEY (mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_mentor_observations_session
        FOREIGN KEY (session_id) REFERENCES mentoring_sessions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_mentor_observations_area
        FOREIGN KEY (guidance_area_id) REFERENCES guidance_areas (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE feedback (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    mentor_id BIGINT UNSIGNED NOT NULL,
    category_id BIGINT UNSIGNED NOT NULL,
    session_id BIGINT UNSIGNED NULL,
    observation_id BIGINT UNSIGNED NULL,
    source_type ENUM(
        'session', 'assessment', 'assignment', 'project_review',
        'mentor_observation', 'career_guidance', 'other'
    ) NOT NULL,
    source_system VARCHAR(100) NULL,
    source_record_id VARCHAR(191) NULL,
    context TEXT NOT NULL,
    observation TEXT NOT NULL,
    impact TEXT NULL,
    recommendation TEXT NOT NULL,
    expected_outcome TEXT NULL,
    visibility ENUM('student_visible', 'mentor_only', 'coordinator_restricted')
        NOT NULL DEFAULT 'student_visible',
    status ENUM('draft', 'published', 'acknowledged', 'archived') NOT NULL DEFAULT 'draft',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    published_at DATETIME(3) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_feedback_id_student (id, student_id),
    KEY ix_feedback_student_created (student_id, created_at),
    KEY ix_feedback_mentor_created (mentor_id, created_at),
    CONSTRAINT fk_feedback_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_feedback_mentor
        FOREIGN KEY (mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_feedback_category
        FOREIGN KEY (category_id) REFERENCES feedback_categories (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_feedback_session
        FOREIGN KEY (session_id) REFERENCES mentoring_sessions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_feedback_observation
        FOREIGN KEY (observation_id) REFERENCES mentor_observations (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE feedback_responses (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    feedback_id BIGINT UNSIGNED NOT NULL,
    author_type ENUM('student', 'mentor') NOT NULL,
    student_id BIGINT UNSIGNED NULL,
    mentor_id BIGINT UNSIGNED NULL,
    response_text TEXT NOT NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_feedback_responses_feedback_time (feedback_id, created_at),
    CONSTRAINT chk_feedback_response_author
        CHECK (
            (author_type = 'student' AND student_id IS NOT NULL AND mentor_id IS NULL)
            OR (author_type = 'mentor' AND student_id IS NULL AND mentor_id IS NOT NULL)
        ),
    CONSTRAINT fk_feedback_responses_feedback
        FOREIGN KEY (feedback_id) REFERENCES feedback (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_feedback_responses_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_feedback_responses_mentor
        FOREIGN KEY (mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE development_plans (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    assigned_by_mentor_id BIGINT UNSIGNED NOT NULL,
    source_feedback_id BIGINT UNSIGNED NULL,
    title VARCHAR(200) NOT NULL,
    objective MEDIUMTEXT NOT NULL,
    development_area VARCHAR(150) NULL,
    start_date DATE NOT NULL,
    target_date DATE NOT NULL,
    status ENUM('draft', 'active', 'completed', 'needs_review', 'cancelled')
        NOT NULL DEFAULT 'draft',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3),
    completed_at DATETIME(3) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_development_plans_id_student (id, student_id),
    KEY ix_development_plans_student_status (student_id, status),
    CONSTRAINT chk_development_plan_dates CHECK (target_date >= start_date),
    CONSTRAINT fk_development_plans_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_development_plans_mentor
        FOREIGN KEY (assigned_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_development_plans_feedback_student
        FOREIGN KEY (source_feedback_id, student_id) REFERENCES feedback (id, student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE development_goals (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    plan_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    title VARCHAR(200) NOT NULL,
    objective MEDIUMTEXT NOT NULL,
    success_criteria MEDIUMTEXT NOT NULL,
    target_date DATE NULL,
    status ENUM('pending', 'in_progress', 'completed', 'needs_reassessment', 'cancelled')
        NOT NULL DEFAULT 'pending',
    sequence_number SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    completed_at DATETIME(3) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_development_goals_plan_sequence (plan_id, sequence_number),
    UNIQUE KEY uq_development_goals_id_student (id, student_id),
    CONSTRAINT fk_development_goals_plan_student
        FOREIGN KEY (plan_id, student_id) REFERENCES development_plans (id, student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE action_items (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    goal_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    supporting_mentor_id BIGINT UNSIGNED NULL,
    title VARCHAR(200) NOT NULL,
    description MEDIUMTEXT NOT NULL,
    success_criteria MEDIUMTEXT NOT NULL,
    action_type ENUM(
        'technical', 'dsa', 'database', 'qa', 'ai_engineering',
        'communication', 'teamwork', 'interview_readiness', 'project', 'other'
    ) NOT NULL DEFAULT 'other',
    due_at DATETIME(3) NULL,
    status ENUM('pending', 'in_progress', 'submitted_for_review', 'completed',
        'needs_reassessment', 'cancelled') NOT NULL DEFAULT 'pending',
    sequence_number SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    completed_at DATETIME(3) NULL,
    outcome_notes TEXT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_action_items_goal_sequence (goal_id, sequence_number),
    UNIQUE KEY uq_action_items_id_student (id, student_id),
    KEY ix_action_items_student_status_due (student_id, status, due_at),
    CONSTRAINT fk_action_items_goal_student
        FOREIGN KEY (goal_id, student_id) REFERENCES development_goals (id, student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_action_items_supporting_mentor
        FOREIGN KEY (supporting_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE action_evidence (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    action_item_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    evidence_type ENUM('repository', 'file', 'document', 'presentation', 'demonstration', 'other')
        NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    reference_url VARCHAR(2048) NULL,
    source_system VARCHAR(100) NULL,
    source_record_id VARCHAR(191) NULL,
    status ENUM('submitted', 'under_review', 'verified', 'needs_revision', 'rejected')
        NOT NULL DEFAULT 'submitted',
    submitted_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_action_evidence_id_action (id, action_item_id),
    KEY ix_action_evidence_action_status (action_item_id, status, submitted_at),
    CONSTRAINT fk_action_evidence_action_student
        FOREIGN KEY (action_item_id, student_id) REFERENCES action_items (id, student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE action_evidence_files (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    evidence_id BIGINT UNSIGNED NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    location VARCHAR(2048) NOT NULL,
    media_type VARCHAR(150) NULL,
    file_size_bytes BIGINT UNSIGNED NULL,
    uploaded_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    CONSTRAINT fk_action_evidence_files_evidence
        FOREIGN KEY (evidence_id) REFERENCES action_evidence (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE action_deadline_history (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    action_item_id BIGINT UNSIGNED NOT NULL,
    changed_by_mentor_id BIGINT UNSIGNED NULL,
    previous_due_at DATETIME(3) NULL,
    new_due_at DATETIME(3) NOT NULL,
    change_reason TEXT NOT NULL,
    changed_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_action_deadline_history_action (action_item_id, changed_at),
    CONSTRAINT fk_action_deadline_history_action
        FOREIGN KEY (action_item_id) REFERENCES action_items (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_action_deadline_history_mentor
        FOREIGN KEY (changed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE follow_up_reviews (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    action_item_id BIGINT UNSIGNED NOT NULL,
    evidence_id BIGINT UNSIGNED NULL,
    mentor_id BIGINT UNSIGNED NOT NULL,
    decision ENUM('verified', 'not_yet', 'support_required', 'deadline_extended')
        NOT NULL,
    review_comments MEDIUMTEXT NOT NULL,
    reviewed_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    next_follow_up_at DATETIME(3) NULL,
    PRIMARY KEY (id),
    KEY ix_follow_up_reviews_action_date (action_item_id, reviewed_at),
    CONSTRAINT fk_follow_up_reviews_action
        FOREIGN KEY (action_item_id) REFERENCES action_items (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_follow_up_reviews_evidence_action
        FOREIGN KEY (evidence_id, action_item_id) REFERENCES action_evidence (id, action_item_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_follow_up_reviews_mentor
        FOREIGN KEY (mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE plan_status_history (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    plan_id BIGINT UNSIGNED NOT NULL,
    changed_by_mentor_id BIGINT UNSIGNED NULL,
    previous_status ENUM('draft', 'active', 'completed', 'needs_review', 'cancelled') NULL,
    new_status ENUM('draft', 'active', 'completed', 'needs_review', 'cancelled') NOT NULL,
    change_reason TEXT NULL,
    changed_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_plan_status_history_plan (plan_id, changed_at),
    CONSTRAINT fk_plan_status_history_plan
        FOREIGN KEY (plan_id) REFERENCES development_plans (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_plan_status_history_mentor
        FOREIGN KEY (changed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE ai_guidance_suggestions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    mentor_id BIGINT UNSIGNED NOT NULL,
    session_id BIGINT UNSIGNED NULL,
    suggestion_type ENUM(
        'feedback', 'session_summary', 'action_plan', 'follow_up',
        'learning_recommendation', 'interview_preparation', 'other'
    ) NOT NULL,
    model_name VARCHAR(150) NOT NULL,
    suggestion_content JSON NOT NULL,
    status ENUM('pending_review', 'approved', 'rejected', 'published')
        NOT NULL DEFAULT 'pending_review',
    reviewed_by_mentor_id BIGINT UNSIGNED NULL,
    reviewed_at DATETIME(3) NULL,
    published_feedback_id BIGINT UNSIGNED NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_ai_guidance_suggestions_student_status (student_id, status, created_at),
    CONSTRAINT chk_ai_guidance_review
        CHECK (status NOT IN ('approved', 'rejected', 'published')
            OR (reviewed_by_mentor_id IS NOT NULL AND reviewed_at IS NOT NULL)),
    CONSTRAINT chk_ai_guidance_published_feedback
        CHECK (status <> 'published' OR published_feedback_id IS NOT NULL),
    CONSTRAINT fk_ai_guidance_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_ai_guidance_mentor
        FOREIGN KEY (mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_ai_guidance_session
        FOREIGN KEY (session_id) REFERENCES mentoring_sessions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_ai_guidance_reviewer
        FOREIGN KEY (reviewed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_ai_guidance_published_feedback_student
        FOREIGN KEY (published_feedback_id, student_id) REFERENCES feedback (id, student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE guidance_notifications (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    recipient_type ENUM('student', 'mentor') NOT NULL,
    student_id BIGINT UNSIGNED NULL,
    mentor_id BIGINT UNSIGNED NULL,
    notification_type ENUM(
        'session_reminder', 'action_due', 'action_overdue',
        'evidence_reviewed', 'follow_up_due', 'feedback_received', 'other'
    ) NOT NULL,
    title VARCHAR(200) NOT NULL,
    message TEXT NOT NULL,
    reference_type VARCHAR(100) NULL,
    reference_id BIGINT UNSIGNED NULL,
    scheduled_at DATETIME(3) NULL,
    sent_at DATETIME(3) NULL,
    read_at DATETIME(3) NULL,
    status ENUM('pending', 'sent', 'failed', 'cancelled') NOT NULL DEFAULT 'pending',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_guidance_notifications_student (student_id, status, scheduled_at),
    KEY ix_guidance_notifications_mentor (mentor_id, status, scheduled_at),
    CONSTRAINT chk_guidance_notification_recipient
        CHECK (
            (recipient_type = 'student' AND student_id IS NOT NULL AND mentor_id IS NULL)
            OR (recipient_type = 'mentor' AND student_id IS NULL AND mentor_id IS NOT NULL)
        ),
    CONSTRAINT fk_guidance_notifications_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_guidance_notifications_mentor
        FOREIGN KEY (mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE guidance_audit_history (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    actor_mentor_id BIGINT UNSIGNED NULL,
    actor_student_id BIGINT UNSIGNED NULL,
    entity_type VARCHAR(100) NOT NULL,
    entity_id BIGINT UNSIGNED NOT NULL,
    action ENUM(
        'created', 'updated', 'assigned', 'reassigned', 'published',
        'verified', 'rejected', 'deadline_changed', 'accessed'
    ) NOT NULL,
    change_summary JSON NULL,
    occurred_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_guidance_audit_entity (entity_type, entity_id, occurred_at),
    KEY ix_guidance_audit_mentor (actor_mentor_id, occurred_at),
    KEY ix_guidance_audit_student (actor_student_id, occurred_at),
    CONSTRAINT chk_guidance_audit_single_actor
        CHECK (actor_mentor_id IS NULL OR actor_student_id IS NULL),
    CONSTRAINT fk_guidance_audit_mentor
        FOREIGN KEY (actor_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_guidance_audit_student
        FOREIGN KEY (actor_student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

-- Sample data for a freshly created database.
INSERT INTO mentors (id, external_user_id, display_name, email, status) VALUES
    (1, 'mentor-001', 'Priya Mehta', 'priya.mehta@example.com', 'active'),
    (2, 'mentor-002', 'Kunal Joshi', 'kunal.joshi@example.com', 'active');

INSERT INTO students (id, external_user_id, display_name, email, status) VALUES
    (1, 'student-001', 'Aarav Patel', 'aarav.patel@example.com', 'active'),
    (2, 'student-002', 'Maya Shah', 'maya.shah@example.com', 'active');

INSERT INTO batches (id, batch_code, name, starts_on, ends_on, status) VALUES
    (1, 'FS-2025-01', 'Full Stack January 2025', '2025-01-15', '2025-07-15', 'active');

INSERT INTO batch_students (batch_id, student_id, enrolled_at, status) VALUES
    (1, 1, '2025-01-15 09:00:00.000', 'active'),
    (1, 2, '2025-01-15 09:05:00.000', 'active');

INSERT INTO squads (id, batch_id, squad_code, name) VALUES
    (1, 1, 'SQUAD-A', 'Frontend Explorers');

INSERT INTO squad_members (squad_id, batch_id, student_id, joined_at) VALUES
    (1, 1, 1, '2025-01-15 09:10:00.000'),
    (1, 1, 2, '2025-01-15 09:10:00.000');

INSERT INTO guidance_areas (id, area_code, name, description) VALUES
    (1, 'JAVASCRIPT', 'JavaScript', 'JavaScript fundamentals and browser development.'),
    (2, 'CAREER-READINESS', 'Career Readiness', 'Interview preparation and professional development.');

INSERT INTO mentor_expertise (mentor_id, guidance_area_id, expertise_description) VALUES
    (1, 1, 'JavaScript fundamentals, browser APIs, and frontend engineering.'),
    (2, 2, 'Technical interviews and early-career planning.');

INSERT INTO mentor_assignments (
    id, mentor_id, target_type, student_id, assignment_type,
    assigned_by_mentor_id, starts_at, assignment_notes
) VALUES
    (1, 1, 'student', 1, 'primary', 2, '2025-01-15 09:00:00.000',
     'Primary mentor for technical development.'),
    (2, 2, 'student', 2, 'primary', 1, '2025-01-15 09:00:00.000',
     'Primary mentor for career readiness.');

INSERT INTO mentor_assignment_areas (mentor_assignment_id, guidance_area_id) VALUES
    (1, 1),
    (2, 2);

INSERT INTO mentoring_sessions (
    id, session_code, mentor_id, title, session_type, topic, scheduled_at,
    duration_minutes, status, outcome_summary
) VALUES (
    1, 'MENTOR-2025-0001', 1, 'JavaScript Progress Check-in',
    'one_to_one', 'JavaScript foundations',
    '2025-02-10 10:00:00.000', 45, 'completed',
    'Reviewed the learner profile summary and agreed on next steps.'
);

INSERT INTO session_participants (
    id, session_id, participant_type, student_id, attendance_status
) VALUES
    (1, 1, 'student', 1, 'attended');

INSERT INTO session_participants (
    id, session_id, participant_type, mentor_id, attendance_status
) VALUES
    (2, 1, 'mentor', 1, 'attended');

INSERT INTO session_notes (
    id, session_id, author_mentor_id, visibility, note_type, note_text
) VALUES
    (1, 1, 1, 'student_visible', 'summary',
     'Aarav explained the use of const for fixed values and let for reassigned values.'),
    (2, 1, 1, 'mentor_only', 'observation',
     'The learner can explain basic declarations and should continue with DOM practice.');

-- feedback_categories is seeded earlier in this script; category id 1 is Technical.
INSERT INTO mentor_observations (
    id, student_id, mentor_id, session_id, guidance_area_id,
    context, observed_behavior, impact, source_type, source_system,
    source_record_id, visibility, observed_at
) VALUES (
    1, 1, 1, 1, 1,
    'JavaScript progress check-in.',
    'Explained variable declarations and applied them correctly in a small program.',
    'Shows readiness to progress to browser APIs.',
    'session', 'mentoring-platform', 'MENTOR-2025-0001',
    'mentor_only', '2025-02-10 10:30:00.000'
);

INSERT INTO feedback (
    id, student_id, mentor_id, category_id, session_id, observation_id,
    source_type, source_system, source_record_id, context, observation,
    impact, recommendation, expected_outcome, visibility, status, published_at
) VALUES (
    1, 1, 1, 1, 1, 1,
    'session', 'mentoring-platform', 'MENTOR-2025-0001',
    'Review of JavaScript fundamentals.',
    'You selected appropriate declarations and explained why the values should or should not change.',
    'This provides a reliable foundation for interactive browser programming.',
    'Practice selecting DOM elements and updating them in response to user actions.',
    'Build a small interactive page using querySelector and event listeners.',
    'student_visible', 'published', '2025-02-10 11:00:00.000'
);

INSERT INTO feedback_responses (
    id, feedback_id, author_type, student_id, response_text, created_at
) VALUES (
    1, 1, 'student', 1,
    'Thank you. I will complete the DOM practice exercise this week.',
    '2025-02-10 12:00:00.000'
);

INSERT INTO development_plans (
    id, student_id, assigned_by_mentor_id, source_feedback_id, title, objective,
    development_area, start_date, target_date, status, created_at
) VALUES (
    1, 1, 1, 1, 'Build confidence with DOM interactions',
    'Practice selecting page elements and updating the interface in response to user input.',
    'Frontend development', '2025-02-11', '2025-03-15', 'active',
    '2025-02-11 09:00:00.000'
);

INSERT INTO development_goals (
    id, plan_id, student_id, title, objective, success_criteria,
    target_date, status, sequence_number
) VALUES (
    1, 1, 1, 'Create an interactive task list',
    'Use DOM selectors and event listeners to add and remove task items.',
    'The task list works in a browser and the learner can explain the event flow.',
    '2025-03-01', 'in_progress', 1
);

INSERT INTO action_items (
    id, goal_id, student_id, supporting_mentor_id, title, description,
    success_criteria, action_type, due_at, status, sequence_number
) VALUES (
    1, 1, 1, 1, 'Implement task list interactions',
    'Build add and remove controls for a small task list using browser DOM APIs.',
    'A user can add a task and remove it using buttons; code uses event listeners.',
    'technical', '2025-02-24 23:59:00.000', 'submitted_for_review', 1
);

INSERT INTO action_evidence (
    id, action_item_id, student_id, evidence_type, title, description,
    reference_url, source_system, source_record_id, status, submitted_at
) VALUES (
    1, 1, 1, 'repository', 'Interactive task list implementation',
    'Submitted the task list source code with add and remove interactions.',
    'https://example.com/projects/aarav-task-list',
    'learning-platform', 'PROJECT-2025-0042', 'under_review',
    '2025-02-23 16:00:00.000'
);

INSERT INTO action_evidence_files (
    id, evidence_id, file_name, location, media_type, file_size_bytes
) VALUES (
    1, 1, 'task-list.js', 'https://example.com/files/task-list.js',
    'text/javascript', 1536
);

INSERT INTO action_deadline_history (
    id, action_item_id, changed_by_mentor_id, previous_due_at, new_due_at,
    change_reason, changed_at
) VALUES (
    1, 1, 1, '2025-02-20 23:59:00.000', '2025-02-24 23:59:00.000',
    'Extended the deadline to allow time for testing and documentation.',
    '2025-02-18 10:00:00.000'
);

INSERT INTO follow_up_reviews (
    id, action_item_id, evidence_id, mentor_id, decision,
    review_comments, reviewed_at, next_follow_up_at
) VALUES (
    1, 1, 1, 1, 'support_required',
    'The core interactions work. Please add keyboard support and a short README.',
    '2025-02-24 10:00:00.000', '2025-02-27 10:00:00.000'
);

INSERT INTO plan_status_history (
    id, plan_id, changed_by_mentor_id, previous_status, new_status,
    change_reason, changed_at
) VALUES (
    1, 1, 1, 'draft', 'active',
    'Plan reviewed with the learner and started.',
    '2025-02-11 09:00:00.000'
);

INSERT INTO ai_guidance_suggestions (
    id, student_id, mentor_id, session_id, suggestion_type, model_name,
    suggestion_content, status, reviewed_by_mentor_id, reviewed_at,
    published_feedback_id, created_at
) VALUES (
    1, 1, 1, 1, 'learning_recommendation', 'sample-guidance-model-v1',
    JSON_OBJECT(
        'recommendation', 'Practice DOM selectors and event listeners.',
        'reason', 'The learner has demonstrated JavaScript declaration fundamentals.'
    ),
    'published', 1, '2025-02-10 10:50:00.000', 1,
    '2025-02-10 10:45:00.000'
);

INSERT INTO guidance_notifications (
    id, recipient_type, student_id, notification_type, title, message,
    reference_type, reference_id, scheduled_at, sent_at, read_at, status
) VALUES (
    1, 'student', 1, 'feedback_received', 'New mentor feedback',
    'Your mentor shared feedback and a recommendation for your next learning activity.',
    'feedback', 1, '2025-02-10 11:00:00.000',
    '2025-02-10 11:00:05.000', '2025-02-10 12:00:00.000', 'sent'
);

INSERT INTO guidance_audit_history (
    id, actor_mentor_id, actor_student_id, entity_type, entity_id,
    action, change_summary, occurred_at
) VALUES
    (1, 1, NULL, 'mentor_assignment', 1, 'assigned',
     JSON_OBJECT('target_student_id', 1, 'assignment_type', 'primary'),
     '2025-01-15 09:00:00.000'),
    (2, NULL, 1, 'feedback', 1, 'published',
     JSON_OBJECT('category', 'technical', 'status', 'published'),
     '2025-02-10 11:00:00.000'),
    (3, 1, NULL, 'action_item', 1, 'deadline_changed',
     JSON_OBJECT('new_due_at', '2025-02-24 23:59:00.000'),
     '2025-02-18 10:00:00.000');
