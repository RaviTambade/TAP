CREATE DATABASE IF NOT EXISTS tflmentor_progress
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE tflmentor_progress;

CREATE TABLE mentors (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    external_user_id VARCHAR(191) NULL,
    display_name VARCHAR(200) NOT NULL,
    email VARCHAR(254) NULL,
    status ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_progress_mentors_external_user (external_user_id),
    UNIQUE KEY uq_progress_mentors_email (email)
) ENGINE = InnoDB;

CREATE TABLE students (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    external_user_id VARCHAR(191) NULL,
    display_name VARCHAR(200) NOT NULL,
    email VARCHAR(254) NULL,
    status ENUM('active', 'inactive', 'withdrawn') NOT NULL DEFAULT 'active',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_progress_students_external_user (external_user_id),
    UNIQUE KEY uq_progress_students_email (email)
) ENGINE = InnoDB;

CREATE TABLE programs (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    program_code VARCHAR(50) NOT NULL,
    name VARCHAR(200) NOT NULL,
    description TEXT NULL,
    status ENUM('draft', 'active', 'archived') NOT NULL DEFAULT 'draft',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_progress_programs_code (program_code)
) ENGINE = InnoDB;

CREATE TABLE program_stages (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    program_id BIGINT UNSIGNED NOT NULL,
    stage_code VARCHAR(50) NOT NULL,
    name VARCHAR(150) NOT NULL,
    description TEXT NULL,
    sequence_number SMALLINT UNSIGNED NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_program_stages_code (program_id, stage_code),
    UNIQUE KEY uq_program_stages_sequence (program_id, sequence_number),
    UNIQUE KEY uq_program_stages_id_program (id, program_id),
    CONSTRAINT fk_progress_program_stages_program
        FOREIGN KEY (program_id) REFERENCES programs (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE batches (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    program_id BIGINT UNSIGNED NOT NULL,
    batch_code VARCHAR(50) NOT NULL,
    name VARCHAR(200) NOT NULL,
    starts_on DATE NULL,
    ends_on DATE NULL,
    status ENUM('planned', 'active', 'completed', 'cancelled')
        NOT NULL DEFAULT 'planned',
    PRIMARY KEY (id),
    UNIQUE KEY uq_progress_batches_code (batch_code),
    UNIQUE KEY uq_progress_batches_id_program (id, program_id),
    CONSTRAINT chk_progress_batch_dates
        CHECK (ends_on IS NULL OR starts_on IS NULL OR ends_on >= starts_on),
    CONSTRAINT fk_progress_batches_program
        FOREIGN KEY (program_id) REFERENCES programs (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE batch_stages (
    batch_id BIGINT UNSIGNED NOT NULL,
    program_id BIGINT UNSIGNED NOT NULL,
    program_stage_id BIGINT UNSIGNED NOT NULL,
    starts_on DATE NULL,
    ends_on DATE NULL,
    status ENUM('planned', 'active', 'completed') NOT NULL DEFAULT 'planned',
    PRIMARY KEY (batch_id, program_stage_id),
    CONSTRAINT chk_progress_batch_stage_dates
        CHECK (ends_on IS NULL OR starts_on IS NULL OR ends_on >= starts_on),
    CONSTRAINT fk_progress_batch_stages_batch_program
        FOREIGN KEY (batch_id, program_id) REFERENCES batches (id, program_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_progress_batch_stages_program_stage
        FOREIGN KEY (program_stage_id, program_id) REFERENCES program_stages (id, program_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE batch_students (
    batch_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    enrolled_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    status ENUM('active', 'completed', 'withdrawn') NOT NULL DEFAULT 'active',
    PRIMARY KEY (batch_id, student_id),
    CONSTRAINT fk_progress_batch_students_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_progress_batch_students_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE squads (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    batch_id BIGINT UNSIGNED NOT NULL,
    squad_code VARCHAR(50) NOT NULL,
    name VARCHAR(150) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_progress_squads_batch_code (batch_id, squad_code),
    UNIQUE KEY uq_progress_squads_id_batch (id, batch_id),
    CONSTRAINT fk_progress_squads_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE squad_members (
    squad_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    joined_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (squad_id, student_id),
    CONSTRAINT fk_progress_squad_members_squad
        FOREIGN KEY (squad_id, batch_id) REFERENCES squads (id, batch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_progress_squad_members_enrollment
        FOREIGN KEY (batch_id, student_id) REFERENCES batch_students (batch_id, student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE skill_domains (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    domain_code VARCHAR(50) NOT NULL,
    name VARCHAR(150) NOT NULL,
    description TEXT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_skill_domains_code (domain_code)
) ENGINE = InnoDB;

CREATE TABLE skill_levels (
    level_number TINYINT UNSIGNED NOT NULL,
    level_name VARCHAR(50) NOT NULL,
    expected_behavior TEXT NOT NULL,
    PRIMARY KEY (level_number),
    UNIQUE KEY uq_skill_levels_name (level_name),
    CONSTRAINT chk_progress_skill_level CHECK (level_number <= 5)
) ENGINE = InnoDB;

INSERT INTO skill_levels (level_number, level_name, expected_behavior) VALUES
    (0, 'Not assessed', 'No evidence available'),
    (1, 'Beginner', 'Understands basic terminology'),
    (2, 'Developing', 'Performs tasks with guidance'),
    (3, 'Competent', 'Completes tasks independently'),
    (4, 'Proficient', 'Applies concepts to unfamiliar problems'),
    (5, 'Advanced', 'Designs, optimizes, and mentors others')
ON DUPLICATE KEY UPDATE
    level_name = VALUES(level_name),
    expected_behavior = VALUES(expected_behavior);

CREATE TABLE skills (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    domain_id BIGINT UNSIGNED NOT NULL,
    skill_code VARCHAR(50) NOT NULL,
    name VARCHAR(200) NOT NULL,
    description TEXT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_progress_skills_code (skill_code),
    UNIQUE KEY uq_progress_skills_id_domain (id, domain_id),
    CONSTRAINT fk_progress_skills_domain
        FOREIGN KEY (domain_id) REFERENCES skill_domains (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE program_skill_targets (
    program_stage_id BIGINT UNSIGNED NOT NULL,
    program_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    target_level TINYINT UNSIGNED NOT NULL,
    importance ENUM('low', 'medium', 'high', 'critical') NOT NULL DEFAULT 'medium',
    rationale TEXT NULL,
    PRIMARY KEY (program_stage_id, skill_id),
    CONSTRAINT chk_program_skill_target_level CHECK (target_level <= 5),
    CONSTRAINT fk_program_skill_targets_stage
        FOREIGN KEY (program_stage_id, program_id) REFERENCES program_stages (id, program_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_program_skill_targets_skill
        FOREIGN KEY (skill_id) REFERENCES skills (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE skill_evidence (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    domain_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NULL,
    squad_id BIGINT UNSIGNED NULL,
    evidence_type ENUM(
        'assessment', 'assignment', 'git', 'project', 'qa',
        'documentation', 'presentation', 'mentor_observation', 'other'
    ) NOT NULL,
    source_system VARCHAR(100) NULL,
    source_record_id VARCHAR(191) NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    reference_url VARCHAR(2048) NULL,
    submitted_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    status ENUM('submitted', 'verified', 'rejected', 'archived')
        NOT NULL DEFAULT 'submitted',
    verified_by_mentor_id BIGINT UNSIGNED NULL,
    verified_at DATETIME(3) NULL,
    verification_notes TEXT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_skill_evidence_id_student_skill (id, student_id, skill_id),
    KEY ix_skill_evidence_student_skill_status (student_id, skill_id, status),
    KEY ix_skill_evidence_batch (batch_id, status),
    CONSTRAINT chk_skill_evidence_squad_batch
        CHECK (squad_id IS NULL OR batch_id IS NOT NULL),
    CONSTRAINT chk_skill_evidence_verification
        CHECK (status <> 'verified' OR (verified_by_mentor_id IS NOT NULL AND verified_at IS NOT NULL)),
    CONSTRAINT fk_progress_skill_evidence_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_progress_skill_evidence_skill_domain
        FOREIGN KEY (skill_id, domain_id) REFERENCES skills (id, domain_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_progress_skill_evidence_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_progress_skill_evidence_squad_batch
        FOREIGN KEY (squad_id, batch_id) REFERENCES squads (id, batch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_progress_skill_evidence_verifier
        FOREIGN KEY (verified_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE evidence_contributions (
    evidence_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    contribution_description TEXT NOT NULL,
    contribution_percentage DECIMAL(5,2) NULL,
    recorded_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (evidence_id, student_id),
    CONSTRAINT chk_evidence_contribution_percentage
        CHECK (contribution_percentage IS NULL OR (contribution_percentage >= 0 AND contribution_percentage <= 100)),
    CONSTRAINT fk_evidence_contributions_evidence
        FOREIGN KEY (evidence_id) REFERENCES skill_evidence (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_evidence_contributions_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE evidence_verification_history (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    evidence_id BIGINT UNSIGNED NOT NULL,
    reviewer_mentor_id BIGINT UNSIGNED NOT NULL,
    decision ENUM('verified', 'rejected', 'changes_requested') NOT NULL,
    notes TEXT NULL,
    reviewed_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_evidence_verification_history_evidence (evidence_id, reviewed_at),
    CONSTRAINT fk_evidence_verification_history_evidence
        FOREIGN KEY (evidence_id) REFERENCES skill_evidence (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_evidence_verification_history_reviewer
        FOREIGN KEY (reviewer_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE skill_assessments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    assessed_level TINYINT UNSIGNED NOT NULL,
    assessment_type ENUM(
        'diagnostic', 'rubric', 'assignment', 'project',
        'mentor_observation', 'reassessment', 'other'
    ) NOT NULL,
    status ENUM('provisional', 'verified', 'rejected') NOT NULL DEFAULT 'provisional',
    assessed_by_mentor_id BIGINT UNSIGNED NULL,
    rationale TEXT NOT NULL,
    assessed_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    verified_at DATETIME(3) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_skill_assessments_id_student_skill (id, student_id, skill_id),
    KEY ix_skill_assessments_student_skill_date (student_id, skill_id, assessed_at),
    CONSTRAINT chk_skill_assessment_level CHECK (assessed_level <= 5),
    CONSTRAINT chk_skill_assessment_verification
        CHECK (status <> 'verified' OR (assessed_by_mentor_id IS NOT NULL AND verified_at IS NOT NULL)),
    CONSTRAINT fk_skill_assessments_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_skill_assessments_skill
        FOREIGN KEY (skill_id) REFERENCES skills (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_skill_assessments_mentor
        FOREIGN KEY (assessed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE skill_assessment_evidence (
    skill_assessment_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    evidence_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (skill_assessment_id, evidence_id),
    CONSTRAINT fk_skill_assessment_evidence_assessment
        FOREIGN KEY (skill_assessment_id, student_id, skill_id)
        REFERENCES skill_assessments (id, student_id, skill_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_skill_assessment_evidence_evidence
        FOREIGN KEY (evidence_id, student_id, skill_id)
        REFERENCES skill_evidence (id, student_id, skill_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE student_skills (
    student_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    current_level TINYINT UNSIGNED NOT NULL DEFAULT 0,
    status ENUM('provisional', 'verified') NOT NULL DEFAULT 'provisional',
    latest_assessment_id BIGINT UNSIGNED NULL,
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (student_id, skill_id),
    CONSTRAINT chk_student_skill_level CHECK (current_level <= 5),
    CONSTRAINT fk_student_skills_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_student_skills_skill
        FOREIGN KEY (skill_id) REFERENCES skills (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_student_skills_latest_assessment
        FOREIGN KEY (latest_assessment_id, student_id, skill_id)
        REFERENCES skill_assessments (id, student_id, skill_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE skill_gaps (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    program_stage_id BIGINT UNSIGNED NULL,
    current_level TINYINT UNSIGNED NOT NULL,
    target_level TINYINT UNSIGNED NOT NULL,
    priority ENUM('low', 'medium', 'high', 'critical') NOT NULL DEFAULT 'medium',
    status ENUM('open', 'in_progress', 'resolved', 'accepted', 'cancelled')
        NOT NULL DEFAULT 'open',
    identified_by_mentor_id BIGINT UNSIGNED NULL,
    identified_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    resolved_at DATETIME(3) NULL,
    resolution_notes TEXT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_skill_gaps_id_student_skill (id, student_id, skill_id),
    KEY ix_skill_gaps_student_status_priority (student_id, status, priority),
    CONSTRAINT chk_skill_gap_levels
        CHECK (current_level <= 5 AND target_level <= 5 AND target_level >= current_level),
    CONSTRAINT chk_skill_gap_resolution
        CHECK (status NOT IN ('resolved', 'accepted') OR resolved_at IS NOT NULL),
    CONSTRAINT fk_skill_gaps_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_skill_gaps_skill
        FOREIGN KEY (skill_id) REFERENCES skills (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_skill_gaps_program_stage
        FOREIGN KEY (program_stage_id) REFERENCES program_stages (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_skill_gaps_mentor
        FOREIGN KEY (identified_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE skill_gap_history (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    gap_id BIGINT UNSIGNED NOT NULL,
    changed_by_mentor_id BIGINT UNSIGNED NULL,
    event_type ENUM('identified', 'reprioritized', 'plan_created', 'reassessed', 'resolved', 'reopened')
        NOT NULL,
    previous_level TINYINT UNSIGNED NULL,
    new_level TINYINT UNSIGNED NULL,
    previous_priority ENUM('low', 'medium', 'high', 'critical') NULL,
    new_priority ENUM('low', 'medium', 'high', 'critical') NULL,
    notes TEXT NULL,
    occurred_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_skill_gap_history_gap (gap_id, occurred_at),
    CONSTRAINT chk_skill_gap_history_levels
        CHECK ((previous_level IS NULL OR previous_level <= 5)
            AND (new_level IS NULL OR new_level <= 5)),
    CONSTRAINT fk_skill_gap_history_gap
        FOREIGN KEY (gap_id) REFERENCES skill_gaps (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_skill_gap_history_mentor
        FOREIGN KEY (changed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE improvement_plans (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    gap_id BIGINT UNSIGNED NULL,
    starting_level TINYINT UNSIGNED NOT NULL,
    expected_level TINYINT UNSIGNED NOT NULL,
    identified_gap TEXT NOT NULL,
    success_criteria TEXT NOT NULL,
    created_by_mentor_id BIGINT UNSIGNED NULL,
    due_at DATETIME(3) NULL,
    status ENUM('created', 'assigned', 'in_progress', 'completed', 'needs_reassessment', 'cancelled')
        NOT NULL DEFAULT 'created',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    completed_at DATETIME(3) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_improvement_plans_id_student_skill (id, student_id, skill_id),
    KEY ix_improvement_plans_student_status (student_id, status),
    CONSTRAINT chk_improvement_plan_levels
        CHECK (starting_level <= 5 AND expected_level <= 5 AND expected_level >= starting_level),
    CONSTRAINT fk_improvement_plans_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_improvement_plans_skill
        FOREIGN KEY (skill_id) REFERENCES skills (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_improvement_plans_gap
        FOREIGN KEY (gap_id, student_id, skill_id)
        REFERENCES skill_gaps (id, student_id, skill_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_improvement_plans_mentor
        FOREIGN KEY (created_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE improvement_activities (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    plan_id BIGINT UNSIGNED NOT NULL,
    title VARCHAR(200) NOT NULL,
    activity_type ENUM('practice', 'assignment', 'mentoring', 'project', 'reassessment', 'other')
        NOT NULL,
    description TEXT NOT NULL,
    success_criteria TEXT NOT NULL,
    due_at DATETIME(3) NULL,
    status ENUM('created', 'assigned', 'in_progress', 'completed', 'needs_reassessment', 'cancelled')
        NOT NULL DEFAULT 'created',
    completed_at DATETIME(3) NULL,
    outcome_notes TEXT NULL,
    sequence_number SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    UNIQUE KEY uq_improvement_activities_plan_sequence (plan_id, sequence_number),
    CONSTRAINT fk_improvement_activities_plan
        FOREIGN KEY (plan_id) REFERENCES improvement_plans (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE improvement_activity_evidence (
    activity_id BIGINT UNSIGNED NOT NULL,
    evidence_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (activity_id, evidence_id),
    CONSTRAINT fk_improvement_activity_evidence_activity
        FOREIGN KEY (activity_id) REFERENCES improvement_activities (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_improvement_activity_evidence_evidence
        FOREIGN KEY (evidence_id) REFERENCES skill_evidence (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE mentor_reviews (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    mentor_id BIGINT UNSIGNED NOT NULL,
    reviewed_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    summary TEXT NOT NULL,
    next_actions TEXT NULL,
    follow_up_at DATETIME(3) NULL,
    status ENUM('open', 'follow_up_scheduled', 'closed') NOT NULL DEFAULT 'open',
    PRIMARY KEY (id),
    KEY ix_mentor_reviews_student_date (student_id, reviewed_at),
    CONSTRAINT fk_mentor_reviews_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_mentor_reviews_mentor
        FOREIGN KEY (mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE mentor_review_skills (
    review_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    current_level TINYINT UNSIGNED NOT NULL,
    target_level TINYINT UNSIGNED NOT NULL,
    observation TEXT NOT NULL,
    PRIMARY KEY (review_id, skill_id),
    CONSTRAINT chk_mentor_review_skill_levels
        CHECK (current_level <= 5 AND target_level <= 5),
    CONSTRAINT fk_mentor_review_skills_review
        FOREIGN KEY (review_id) REFERENCES mentor_reviews (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_mentor_review_skills_skill
        FOREIGN KEY (skill_id) REFERENCES skills (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE mentor_review_plans (
    review_id BIGINT UNSIGNED NOT NULL,
    plan_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (review_id, plan_id),
    CONSTRAINT fk_mentor_review_plans_review
        FOREIGN KEY (review_id) REFERENCES mentor_reviews (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_mentor_review_plans_plan
        FOREIGN KEY (plan_id) REFERENCES improvement_plans (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE progress_snapshots (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NULL,
    snapshot_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    overall_skill_coverage DECIMAL(5,2) NULL,
    average_demonstrated_level DECIMAL(4,2) NULL,
    priority_gap_count INT UNSIGNED NOT NULL DEFAULT 0,
    verified_improvement_count INT UNSIGNED NOT NULL DEFAULT 0,
    summary TEXT NULL,
    metrics JSON NULL,
    generated_by_mentor_id BIGINT UNSIGNED NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_progress_snapshots_id_student (id, student_id),
    KEY ix_progress_snapshots_student_time (student_id, snapshot_at),
    KEY ix_progress_snapshots_batch_time (batch_id, snapshot_at),
    CONSTRAINT chk_progress_snapshot_coverage
        CHECK (overall_skill_coverage IS NULL OR (overall_skill_coverage >= 0 AND overall_skill_coverage <= 100)),
    CONSTRAINT chk_progress_snapshot_average
        CHECK (average_demonstrated_level IS NULL OR (average_demonstrated_level >= 0 AND average_demonstrated_level <= 5)),
    CONSTRAINT fk_progress_snapshots_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_progress_snapshots_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_progress_snapshots_mentor
        FOREIGN KEY (generated_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE progress_snapshot_skills (
    snapshot_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    current_level TINYINT UNSIGNED NOT NULL,
    target_level TINYINT UNSIGNED NOT NULL,
    gap_level TINYINT UNSIGNED NOT NULL,
    is_verified BOOLEAN NOT NULL DEFAULT FALSE,
    PRIMARY KEY (snapshot_id, skill_id),
    CONSTRAINT chk_progress_snapshot_skill_levels
        CHECK (current_level <= 5 AND target_level <= 5 AND gap_level <= 5),
    CONSTRAINT fk_progress_snapshot_skills_snapshot
        FOREIGN KEY (snapshot_id, student_id) REFERENCES progress_snapshots (id, student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_progress_snapshot_skills_skill
        FOREIGN KEY (skill_id) REFERENCES skills (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE readiness_profiles (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NULL,
    readiness_type ENUM('technical_interview', 'project_work', 'employer_evaluation', 'placement')
        NOT NULL,
    readiness_level TINYINT UNSIGNED NOT NULL,
    status ENUM('provisional', 'under_review', 'verified', 'not_ready')
        NOT NULL DEFAULT 'provisional',
    assessed_by_mentor_id BIGINT UNSIGNED NULL,
    rationale TEXT NOT NULL,
    assessed_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    verified_at DATETIME(3) NULL,
    PRIMARY KEY (id),
    KEY ix_readiness_profiles_student_type (student_id, readiness_type, assessed_at),
    CONSTRAINT chk_readiness_level CHECK (readiness_level <= 5),
    CONSTRAINT chk_readiness_verification
        CHECK (status <> 'verified' OR (assessed_by_mentor_id IS NOT NULL AND verified_at IS NOT NULL)),
    CONSTRAINT fk_readiness_profiles_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_readiness_profiles_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_readiness_profiles_mentor
        FOREIGN KEY (assessed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE readiness_profile_evidence (
    readiness_profile_id BIGINT UNSIGNED NOT NULL,
    evidence_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (readiness_profile_id, evidence_id),
    CONSTRAINT fk_readiness_profile_evidence_profile
        FOREIGN KEY (readiness_profile_id) REFERENCES readiness_profiles (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_readiness_profile_evidence_evidence
        FOREIGN KEY (evidence_id) REFERENCES skill_evidence (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE ai_progress_recommendations (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NULL,
    recommendation_type ENUM('skill_gap', 'learning_activity', 'mentor_review', 'readiness', 'summary')
        NOT NULL,
    recommendation_text MEDIUMTEXT NOT NULL,
    supporting_reason TEXT NOT NULL,
    model_name VARCHAR(150) NOT NULL,
    status ENUM('proposed', 'under_review', 'approved', 'rejected', 'implemented')
        NOT NULL DEFAULT 'proposed',
    reviewed_by_mentor_id BIGINT UNSIGNED NULL,
    reviewed_at DATETIME(3) NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_ai_progress_recommendations_student_status (student_id, status, created_at),
    CONSTRAINT chk_ai_recommendation_review
        CHECK (status NOT IN ('approved', 'rejected', 'implemented')
            OR (reviewed_by_mentor_id IS NOT NULL AND reviewed_at IS NOT NULL)),
    CONSTRAINT fk_ai_progress_recommendations_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_ai_progress_recommendations_skill
        FOREIGN KEY (skill_id) REFERENCES skills (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_ai_progress_recommendations_reviewer
        FOREIGN KEY (reviewed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE ai_recommendation_evidence (
    recommendation_id BIGINT UNSIGNED NOT NULL,
    evidence_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (recommendation_id, evidence_id),
    CONSTRAINT fk_ai_recommendation_evidence_recommendation
        FOREIGN KEY (recommendation_id) REFERENCES ai_progress_recommendations (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_ai_recommendation_evidence_evidence
        FOREIGN KEY (evidence_id) REFERENCES skill_evidence (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE progress_audit_history (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    actor_mentor_id BIGINT UNSIGNED NULL,
    actor_student_id BIGINT UNSIGNED NULL,
    entity_type VARCHAR(100) NOT NULL,
    entity_id BIGINT UNSIGNED NOT NULL,
    action ENUM('created', 'updated', 'verified', 'rejected', 'assessed', 'resolved', 'accessed')
        NOT NULL,
    change_summary JSON NULL,
    occurred_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_progress_audit_entity (entity_type, entity_id, occurred_at),
    KEY ix_progress_audit_mentor (actor_mentor_id, occurred_at),
    KEY ix_progress_audit_student (actor_student_id, occurred_at),
    CONSTRAINT chk_progress_audit_single_actor
        CHECK (actor_mentor_id IS NULL OR actor_student_id IS NULL),
    CONSTRAINT fk_progress_audit_mentor
        FOREIGN KEY (actor_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_progress_audit_student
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

INSERT INTO programs (id, program_code, name, description, status) VALUES
    (1, 'FULLSTACK-2025', 'Full Stack Web Development',
     'A practical program covering web development fundamentals and projects.', 'active');

INSERT INTO program_stages (
    id, program_id, stage_code, name, description, sequence_number
) VALUES
    (1, 1, 'FOUNDATIONS', 'Foundations', 'Build core programming skills.', 1),
    (2, 1, 'APPLIED', 'Applied Development', 'Apply skills in browser-based projects.', 2);

INSERT INTO batches (
    id, program_id, batch_code, name, starts_on, ends_on, status
) VALUES (
    1, 1, 'FS-2025-01', 'Full Stack January 2025',
    '2025-01-15', '2025-07-15', 'active'
);

INSERT INTO batch_stages (
    batch_id, program_id, program_stage_id, starts_on, ends_on, status
) VALUES
    (1, 1, 1, '2025-01-15', '2025-03-15', 'completed'),
    (1, 1, 2, '2025-03-16', '2025-07-15', 'active');

INSERT INTO batch_students (batch_id, student_id, enrolled_at, status) VALUES
    (1, 1, '2025-01-15 09:00:00.000', 'active'),
    (1, 2, '2025-01-15 09:05:00.000', 'active');

INSERT INTO squads (id, batch_id, squad_code, name) VALUES
    (1, 1, 'SQUAD-A', 'Frontend Explorers');

INSERT INTO squad_members (squad_id, batch_id, student_id, joined_at) VALUES
    (1, 1, 1, '2025-01-15 09:10:00.000'),
    (1, 1, 2, '2025-01-15 09:10:00.000');

INSERT INTO skill_domains (id, domain_code, name, description) VALUES
    (1, 'WEB-DEVELOPMENT', 'Web Development', 'Skills used to build interactive web applications.');

INSERT INTO skills (id, domain_id, skill_code, name, description, is_active) VALUES
    (1, 1, 'JS-FOUNDATIONS', 'JavaScript Foundations',
     'Use variables, data types, and basic language constructs.', TRUE),
    (2, 1, 'DOM-INTERACTIONS', 'DOM Interactions',
     'Select and update document elements in response to user actions.', TRUE);

INSERT INTO program_skill_targets (
    program_stage_id, program_id, skill_id, target_level, importance, rationale
) VALUES
    (1, 1, 1, 3, 'high', 'Learners should independently use core JavaScript constructs.'),
    (2, 1, 2, 4, 'critical', 'Learners should build and explain interactive browser behavior.');

INSERT INTO skill_evidence (
    id, student_id, skill_id, domain_id, batch_id, evidence_type,
    source_system, source_record_id, title, description, reference_url,
    submitted_at, status, verified_by_mentor_id, verified_at, verification_notes
) VALUES
    (1, 1, 1, 1, 1, 'assignment', 'learning-platform', 'ASSIGN-001',
     'JavaScript profile summary', 'Implemented a profile summary using const and let.',
     'https://example.com/evidence/profile-summary',
     '2025-02-08 10:00:00.000', 'verified', 1, '2025-02-09 11:00:00.000',
     'Submission demonstrates the expected foundation skills.'),
    (2, 2, 2, 1, 1, 'project', 'learning-platform', 'PROJECT-014',
     'Interactive task list', 'Added DOM selection and event handling to a small task list.',
     'https://example.com/evidence/interactive-task-list',
     '2025-04-04 14:30:00.000', 'submitted', NULL, NULL, NULL);

INSERT INTO evidence_contributions (
    evidence_id, student_id, contribution_description, contribution_percentage
) VALUES
    (1, 1, 'Wrote and tested the profile summary implementation.', 100.00),
    (2, 2, 'Implemented element selection and click handling.', 100.00);

INSERT INTO evidence_verification_history (
    id, evidence_id, reviewer_mentor_id, decision, notes, reviewed_at
) VALUES (
    1, 1, 1, 'verified', 'The submitted work demonstrates JavaScript fundamentals.',
    '2025-02-09 11:00:00.000'
);

INSERT INTO skill_assessments (
    id, student_id, skill_id, assessed_level, assessment_type, status,
    assessed_by_mentor_id, rationale, assessed_at, verified_at
) VALUES
    (1, 1, 1, 3, 'assignment', 'verified', 1,
     'Demonstrated independent use of JavaScript declarations.',
     '2025-02-09 11:00:00.000', '2025-02-09 11:00:00.000'),
    (2, 2, 2, 2, 'project', 'provisional', 1,
     'Can select elements and handle simple events with some guidance.',
     '2025-04-05 10:00:00.000', NULL);

INSERT INTO skill_assessment_evidence (
    skill_assessment_id, student_id, skill_id, evidence_id
) VALUES
    (1, 1, 1, 1),
    (2, 2, 2, 2);

INSERT INTO student_skills (
    student_id, skill_id, current_level, status, latest_assessment_id, updated_at
) VALUES
    (1, 1, 3, 'verified', 1, '2025-02-09 11:00:00.000'),
    (2, 2, 2, 'provisional', 2, '2025-04-05 10:00:00.000');

INSERT INTO skill_gaps (
    id, student_id, skill_id, program_stage_id, current_level, target_level,
    priority, status, identified_by_mentor_id, identified_at
) VALUES (
    1, 2, 2, 2, 2, 4, 'high', 'in_progress', 1, '2025-04-05 10:15:00.000'
);

INSERT INTO skill_gap_history (
    id, gap_id, changed_by_mentor_id, event_type, previous_level, new_level,
    previous_priority, new_priority, notes, occurred_at
) VALUES
    (1, 1, 1, 'identified', NULL, 2, NULL, 'high',
     'Initial review identified a need for more DOM practice.',
     '2025-04-05 10:15:00.000'),
    (2, 1, 1, 'plan_created', 2, 2, 'high', 'high',
     'Created a focused improvement plan.',
     '2025-04-05 10:30:00.000');

INSERT INTO improvement_plans (
    id, student_id, skill_id, gap_id, starting_level, expected_level,
    identified_gap, success_criteria, created_by_mentor_id, due_at, status, created_at
) VALUES (
    1, 2, 2, 1, 2, 4,
    'Needs more practice selecting elements and responding to browser events.',
    'Build an interactive page using DOM selectors and event listeners independently.',
    1, '2025-05-15 17:00:00.000', 'assigned', '2025-04-05 10:30:00.000'
);

INSERT INTO improvement_activities (
    id, plan_id, title, activity_type, description, success_criteria,
    due_at, status, sequence_number
) VALUES (
    1, 1, 'Build an interactive task list', 'practice',
    'Create a task list that adds and removes items using browser events.',
    'Use DOM selectors and event listeners without mentor assistance.',
    '2025-04-20 17:00:00.000', 'in_progress', 1
);

INSERT INTO improvement_activity_evidence (activity_id, evidence_id) VALUES
    (1, 2);

INSERT INTO mentor_reviews (
    id, student_id, mentor_id, reviewed_at, summary, next_actions,
    follow_up_at, status
) VALUES (
    1, 2, 1, '2025-04-05 10:20:00.000',
    'Maya is progressing well with JavaScript and is building confidence with DOM interactions.',
    'Complete the interactive task list and review the result with the mentor.',
    '2025-04-21 10:00:00.000', 'follow_up_scheduled'
);

INSERT INTO mentor_review_skills (
    review_id, skill_id, current_level, target_level, observation
) VALUES (
    1, 2, 2, 4, 'Can select elements and handle simple click events with some guidance.'
);

INSERT INTO mentor_review_plans (review_id, plan_id) VALUES
    (1, 1);

INSERT INTO progress_snapshots (
    id, student_id, batch_id, snapshot_at, overall_skill_coverage,
    average_demonstrated_level, priority_gap_count, verified_improvement_count,
    summary, metrics, generated_by_mentor_id
) VALUES (
    1, 2, 1, '2025-04-05 10:30:00.000', 50.00, 2.00, 1, 0,
    'JavaScript foundations are progressing; DOM interactions remain a priority.',
    JSON_OBJECT('skills_assessed', 1, 'open_priority_gaps', 1),
    1
);

INSERT INTO progress_snapshot_skills (
    snapshot_id, student_id, skill_id, current_level, target_level, gap_level, is_verified
) VALUES (
    1, 2, 2, 2, 4, 2, FALSE
);

INSERT INTO readiness_profiles (
    id, student_id, batch_id, readiness_type, readiness_level, status,
    assessed_by_mentor_id, rationale, assessed_at
) VALUES (
    1, 2, 1, 'project_work', 2, 'provisional', 1,
    'Can contribute to a small guided web project; needs more independent DOM practice.',
    '2025-04-05 10:35:00.000'
);

INSERT INTO readiness_profile_evidence (readiness_profile_id, evidence_id) VALUES
    (1, 2);

INSERT INTO ai_progress_recommendations (
    id, student_id, skill_id, recommendation_type, recommendation_text,
    supporting_reason, model_name, status, reviewed_by_mentor_id, reviewed_at
) VALUES (
    1, 2, 2, 'learning_activity',
    'Practice selecting a group of elements and updating them in response to user events.',
    'Recent project evidence shows basic DOM interaction skills that can be strengthened with a focused exercise.',
    'sample-progress-advisor-v1', 'approved', 1, '2025-04-05 10:40:00.000'
);

INSERT INTO ai_recommendation_evidence (recommendation_id, evidence_id) VALUES
    (1, 2);

INSERT INTO progress_audit_history (
    id, actor_mentor_id, actor_student_id, entity_type, entity_id,
    action, change_summary, occurred_at
) VALUES
    (1, 1, NULL, 'skill_evidence', 1, 'verified',
     JSON_OBJECT('skill_code', 'JS-FOUNDATIONS', 'level', 3),
     '2025-02-09 11:00:00.000'),
    (2, NULL, 2, 'skill_evidence', 2, 'created',
     JSON_OBJECT('skill_code', 'DOM-INTERACTIONS', 'status', 'submitted'),
     '2025-04-04 14:30:00.000'),
    (3, 1, NULL, 'skill_gap', 1, 'created',
     JSON_OBJECT('current_level', 2, 'target_level', 4, 'priority', 'high'),
     '2025-04-05 10:15:00.000');
