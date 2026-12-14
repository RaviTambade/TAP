CREATE DATABASE IF NOT EXISTS tflmentor_assessment
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE tflmentor_assessment;

CREATE TABLE mentors (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    external_user_id VARCHAR(191) NULL,
    display_name VARCHAR(200) NOT NULL,
    email VARCHAR(254) NULL,
    status ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_assessment_mentors_external_user (external_user_id),
    UNIQUE KEY uq_assessment_mentors_email (email)
) ENGINE = InnoDB;

CREATE TABLE students (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    external_user_id VARCHAR(191) NULL,
    display_name VARCHAR(200) NOT NULL,
    email VARCHAR(254) NULL,
    status ENUM('active', 'inactive', 'withdrawn') NOT NULL DEFAULT 'active',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_assessment_students_external_user (external_user_id),
    UNIQUE KEY uq_assessment_students_email (email)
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
    UNIQUE KEY uq_assessment_batches_code (batch_code),
    CONSTRAINT chk_assessment_batch_dates
        CHECK (ends_on IS NULL OR starts_on IS NULL OR ends_on >= starts_on)
) ENGINE = InnoDB;

CREATE TABLE batch_students (
    batch_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    enrolled_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    status ENUM('active', 'completed', 'withdrawn') NOT NULL DEFAULT 'active',
    PRIMARY KEY (batch_id, student_id),
    CONSTRAINT fk_assessment_batch_students_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assessment_batch_students_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE squads (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    batch_id BIGINT UNSIGNED NOT NULL,
    squad_code VARCHAR(50) NOT NULL,
    name VARCHAR(150) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_assessment_squads_batch_code (batch_id, squad_code),
    UNIQUE KEY uq_assessment_squads_id_batch (id, batch_id),
    CONSTRAINT fk_assessment_squads_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE squad_members (
    squad_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    joined_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (squad_id, student_id),
    CONSTRAINT fk_assessment_squad_members_squad
        FOREIGN KEY (squad_id, batch_id) REFERENCES squads (id, batch_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assessment_squad_members_enrollment
        FOREIGN KEY (batch_id, student_id) REFERENCES batch_students (batch_id, student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE question_banks (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    bank_code VARCHAR(50) NOT NULL,
    name VARCHAR(200) NOT NULL,
    description TEXT NULL,
    technology VARCHAR(100) NULL,
    created_by_mentor_id BIGINT UNSIGNED NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_question_banks_code (bank_code),
    CONSTRAINT fk_question_banks_creator
        FOREIGN KEY (created_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE questions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    bank_id BIGINT UNSIGNED NOT NULL,
    question_code VARCHAR(50) NOT NULL,
    created_by_mentor_id BIGINT UNSIGNED NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_questions_bank_code (bank_id, question_code),
    CONSTRAINT fk_questions_bank
        FOREIGN KEY (bank_id) REFERENCES question_banks (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_questions_creator
        FOREIGN KEY (created_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE question_versions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    question_id BIGINT UNSIGNED NOT NULL,
    version_number INT UNSIGNED NOT NULL,
    question_type ENUM(
        'multiple_choice', 'multiple_select', 'short_answer', 'coding',
        'debugging', 'sql', 'system_design', 'scenario', 'practical', 'oral'
    ) NOT NULL,
    difficulty ENUM('beginner', 'intermediate', 'advanced') NOT NULL,
    question_text MEDIUMTEXT NOT NULL,
    expected_answer MEDIUMTEXT NULL,
    evaluation_guide MEDIUMTEXT NULL,
    input_expectations MEDIUMTEXT NULL,
    output_expectations MEDIUMTEXT NULL,
    constraints_text MEDIUMTEXT NULL,
    maximum_marks DECIMAL(8,2) NOT NULL,
    time_limit_seconds INT UNSIGNED NULL,
    status ENUM('draft', 'pending_review', 'approved', 'rejected', 'archived')
        NOT NULL DEFAULT 'draft',
    created_by_mentor_id BIGINT UNSIGNED NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_question_versions_number (question_id, version_number),
    UNIQUE KEY uq_question_versions_id_question (id, question_id),
    CONSTRAINT chk_question_version_marks CHECK (maximum_marks > 0),
    CONSTRAINT fk_question_versions_question
        FOREIGN KEY (question_id) REFERENCES questions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_question_versions_creator
        FOREIGN KEY (created_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE question_reviews (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    question_version_id BIGINT UNSIGNED NOT NULL,
    reviewer_mentor_id BIGINT UNSIGNED NOT NULL,
    decision ENUM('approved', 'rejected', 'changes_requested') NOT NULL,
    review_notes TEXT NULL,
    reviewed_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_question_reviews_version (question_version_id, reviewed_at),
    CONSTRAINT fk_question_reviews_version
        FOREIGN KEY (question_version_id) REFERENCES question_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_question_reviews_reviewer
        FOREIGN KEY (reviewer_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE question_options (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    question_version_id BIGINT UNSIGNED NOT NULL,
    option_text MEDIUMTEXT NOT NULL,
    is_correct BOOLEAN NOT NULL DEFAULT FALSE,
    sequence_number SMALLINT UNSIGNED NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_question_options_sequence (question_version_id, sequence_number),
    UNIQUE KEY uq_question_options_id_version (id, question_version_id),
    CONSTRAINT fk_question_options_version
        FOREIGN KEY (question_version_id) REFERENCES question_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE topics (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    parent_topic_id BIGINT UNSIGNED NULL,
    topic_code VARCHAR(50) NOT NULL,
    name VARCHAR(150) NOT NULL,
    description TEXT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_assessment_topics_code (topic_code),
    CONSTRAINT chk_assessment_topic_not_own_parent
        CHECK (parent_topic_id IS NULL OR parent_topic_id <> id),
    CONSTRAINT fk_assessment_topics_parent
        FOREIGN KEY (parent_topic_id) REFERENCES topics (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE question_version_topics (
    question_version_id BIGINT UNSIGNED NOT NULL,
    topic_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (question_version_id, topic_id),
    CONSTRAINT fk_question_version_topics_question
        FOREIGN KEY (question_version_id) REFERENCES question_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_question_version_topics_topic
        FOREIGN KEY (topic_id) REFERENCES topics (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE assessment_skills (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    skill_code VARCHAR(50) NOT NULL,
    name VARCHAR(200) NOT NULL,
    description TEXT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_assessment_skills_code (skill_code)
) ENGINE = InnoDB;

CREATE TABLE question_version_skills (
    question_version_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (question_version_id, skill_id),
    CONSTRAINT fk_question_version_skills_question
        FOREIGN KEY (question_version_id) REFERENCES question_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_question_version_skills_skill
        FOREIGN KEY (skill_id) REFERENCES assessment_skills (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE question_tags (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    tag_name VARCHAR(100) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_assessment_question_tags_name (tag_name)
) ENGINE = InnoDB;

CREATE TABLE question_version_tags (
    question_version_id BIGINT UNSIGNED NOT NULL,
    tag_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (question_version_id, tag_id),
    CONSTRAINT fk_question_version_tags_question
        FOREIGN KEY (question_version_id) REFERENCES question_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_question_version_tags_tag
        FOREIGN KEY (tag_id) REFERENCES question_tags (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE rubrics (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    rubric_code VARCHAR(50) NOT NULL,
    name VARCHAR(200) NOT NULL,
    description TEXT NULL,
    created_by_mentor_id BIGINT UNSIGNED NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_assessment_rubrics_code (rubric_code),
    CONSTRAINT fk_assessment_rubrics_creator
        FOREIGN KEY (created_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE rubric_versions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    rubric_id BIGINT UNSIGNED NOT NULL,
    version_number INT UNSIGNED NOT NULL,
    maximum_score DECIMAL(8,2) NOT NULL,
    status ENUM('draft', 'published', 'archived') NOT NULL DEFAULT 'draft',
    created_by_mentor_id BIGINT UNSIGNED NULL,
    published_at DATETIME(3) NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_rubric_versions_number (rubric_id, version_number),
    CONSTRAINT chk_rubric_version_max_score CHECK (maximum_score > 0),
    CONSTRAINT fk_rubric_versions_rubric
        FOREIGN KEY (rubric_id) REFERENCES rubrics (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_rubric_versions_creator
        FOREIGN KEY (created_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE rubric_criteria (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    rubric_version_id BIGINT UNSIGNED NOT NULL,
    criterion_name VARCHAR(200) NOT NULL,
    description TEXT NULL,
    weight DECIMAL(8,2) NOT NULL,
    sequence_number SMALLINT UNSIGNED NOT NULL,
    evidence_required TEXT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_rubric_criteria_sequence (rubric_version_id, sequence_number),
    UNIQUE KEY uq_rubric_criteria_id_version (id, rubric_version_id),
    CONSTRAINT chk_rubric_criterion_weight CHECK (weight > 0),
    CONSTRAINT fk_rubric_criteria_version
        FOREIGN KEY (rubric_version_id) REFERENCES rubric_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE rubric_performance_levels (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    criterion_id BIGINT UNSIGNED NOT NULL,
    level_number TINYINT UNSIGNED NOT NULL,
    level_name VARCHAR(100) NOT NULL,
    description TEXT NOT NULL,
    score_multiplier DECIMAL(5,4) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_rubric_levels_criterion_number (criterion_id, level_number),
    UNIQUE KEY uq_rubric_levels_id_criterion (id, criterion_id),
    CONSTRAINT chk_rubric_level_score_multiplier
        CHECK (score_multiplier >= 0 AND score_multiplier <= 1),
    CONSTRAINT fk_rubric_levels_criterion
        FOREIGN KEY (criterion_id) REFERENCES rubric_criteria (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE assessments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    assessment_code VARCHAR(50) NOT NULL,
    created_by_mentor_id BIGINT UNSIGNED NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_assessments_code (assessment_code),
    CONSTRAINT fk_assessments_creator
        FOREIGN KEY (created_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE assessment_versions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    assessment_id BIGINT UNSIGNED NOT NULL,
    version_number INT UNSIGNED NOT NULL,
    title VARCHAR(200) NOT NULL,
    description MEDIUMTEXT NULL,
    assessment_type ENUM(
        'diagnostic', 'concept_test', 'coding_test', 'dsa_test',
        'practical_test', 'mock_interview', 'capstone', 'other'
    ) NOT NULL,
    objective TEXT NOT NULL,
    duration_minutes SMALLINT UNSIGNED NOT NULL,
    total_marks DECIMAL(8,2) NOT NULL,
    passing_marks DECIMAL(8,2) NULL,
    negative_marking BOOLEAN NOT NULL DEFAULT FALSE,
    late_submission_policy ENUM('not_allowed', 'allow_with_penalty', 'allow')
        NOT NULL DEFAULT 'not_allowed',
    maximum_attempts SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    rubric_version_id BIGINT UNSIGNED NULL,
    status ENUM('draft', 'published', 'archived') NOT NULL DEFAULT 'draft',
    starts_at DATETIME(3) NULL,
    ends_at DATETIME(3) NULL,
    created_by_mentor_id BIGINT UNSIGNED NULL,
    published_at DATETIME(3) NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_assessment_versions_number (assessment_id, version_number),
    UNIQUE KEY uq_assessment_versions_id_assessment (id, assessment_id),
    UNIQUE KEY uq_assessment_versions_id_rubric (id, rubric_version_id),
    CONSTRAINT chk_assessment_version_duration CHECK (duration_minutes > 0),
    CONSTRAINT chk_assessment_version_attempts CHECK (maximum_attempts > 0),
    CONSTRAINT chk_assessment_version_marks
        CHECK (total_marks > 0 AND (passing_marks IS NULL OR (passing_marks >= 0 AND passing_marks <= total_marks))),
    CONSTRAINT chk_assessment_version_window
        CHECK (ends_at IS NULL OR starts_at IS NULL OR ends_at > starts_at),
    CONSTRAINT fk_assessment_versions_assessment
        FOREIGN KEY (assessment_id) REFERENCES assessments (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assessment_versions_rubric
        FOREIGN KEY (rubric_version_id) REFERENCES rubric_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assessment_versions_creator
        FOREIGN KEY (created_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE assessment_questions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    assessment_version_id BIGINT UNSIGNED NOT NULL,
    question_version_id BIGINT UNSIGNED NOT NULL,
    sequence_number SMALLINT UNSIGNED NOT NULL,
    marks DECIMAL(8,2) NOT NULL,
    negative_marks DECIMAL(8,2) NOT NULL DEFAULT 0,
    is_required BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (id),
    UNIQUE KEY uq_assessment_questions_order (assessment_version_id, sequence_number),
    UNIQUE KEY uq_assessment_questions_question (assessment_version_id, question_version_id),
    UNIQUE KEY uq_assessment_questions_id_version (id, assessment_version_id),
    UNIQUE KEY uq_assessment_questions_id_question_version
        (id, assessment_version_id, question_version_id),
    CONSTRAINT chk_assessment_question_marks CHECK (marks > 0 AND negative_marks >= 0),
    CONSTRAINT fk_assessment_questions_assessment
        FOREIGN KEY (assessment_version_id) REFERENCES assessment_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assessment_questions_question
        FOREIGN KEY (question_version_id) REFERENCES question_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE assessment_assignments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    assessment_version_id BIGINT UNSIGNED NOT NULL,
    target_type ENUM('student', 'squad', 'batch') NOT NULL,
    target_student_id BIGINT UNSIGNED NULL,
    target_squad_id BIGINT UNSIGNED NULL,
    target_batch_id BIGINT UNSIGNED NULL,
    assigned_by_mentor_id BIGINT UNSIGNED NULL,
    assigned_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    available_from DATETIME(3) NULL,
    due_at DATETIME(3) NULL,
    status ENUM('assigned', 'in_progress', 'evaluating', 'completed', 'cancelled')
        NOT NULL DEFAULT 'assigned',
    instructions TEXT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_assessment_assignments_id_version (id, assessment_version_id),
    KEY ix_assessment_assignments_student (target_student_id, status),
    KEY ix_assessment_assignments_squad (target_squad_id, status),
    KEY ix_assessment_assignments_batch (target_batch_id, status),
    CONSTRAINT chk_assessment_assignment_target
        CHECK (
            (target_type = 'student' AND target_student_id IS NOT NULL AND target_squad_id IS NULL AND target_batch_id IS NULL)
            OR (target_type = 'squad' AND target_student_id IS NULL AND target_squad_id IS NOT NULL AND target_batch_id IS NULL)
            OR (target_type = 'batch' AND target_student_id IS NULL AND target_squad_id IS NULL AND target_batch_id IS NOT NULL)
        ),
    CONSTRAINT chk_assessment_assignment_window
        CHECK (due_at IS NULL OR available_from IS NULL OR due_at >= available_from),
    CONSTRAINT fk_assessment_assignments_version
        FOREIGN KEY (assessment_version_id) REFERENCES assessment_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assessment_assignments_student
        FOREIGN KEY (target_student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assessment_assignments_squad
        FOREIGN KEY (target_squad_id) REFERENCES squads (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assessment_assignments_batch
        FOREIGN KEY (target_batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assessment_assignments_mentor
        FOREIGN KEY (assigned_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE assessment_attempts (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    assignment_id BIGINT UNSIGNED NOT NULL,
    assessment_version_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    attempt_number SMALLINT UNSIGNED NOT NULL,
    status ENUM('in_progress', 'submitted', 'under_review', 'evaluated', 'voided')
        NOT NULL DEFAULT 'in_progress',
    started_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    submitted_at DATETIME(3) NULL,
    time_spent_seconds INT UNSIGNED NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_assessment_attempts_number (assignment_id, student_id, attempt_number),
    UNIQUE KEY uq_assessment_attempts_id_version (id, assessment_version_id),
    UNIQUE KEY uq_assessment_attempts_id_student (id, student_id),
    KEY ix_assessment_attempts_student_status (student_id, status),
    CONSTRAINT chk_assessment_attempt_number CHECK (attempt_number > 0),
    CONSTRAINT chk_assessment_attempt_times
        CHECK (submitted_at IS NULL OR submitted_at >= started_at),
    CONSTRAINT fk_assessment_attempts_assignment_version
        FOREIGN KEY (assignment_id, assessment_version_id)
        REFERENCES assessment_assignments (id, assessment_version_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assessment_attempts_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE assessment_answers (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    attempt_id BIGINT UNSIGNED NOT NULL,
    assessment_version_id BIGINT UNSIGNED NOT NULL,
    assessment_question_id BIGINT UNSIGNED NOT NULL,
    question_version_id BIGINT UNSIGNED NOT NULL,
    response_text MEDIUMTEXT NULL,
    response_json JSON NULL,
    answered_at DATETIME(3) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_assessment_answers_attempt_question (attempt_id, assessment_question_id),
    UNIQUE KEY uq_assessment_answers_id_attempt (id, attempt_id),
    UNIQUE KEY uq_assessment_answers_id_question_version (id, question_version_id),
    CONSTRAINT fk_assessment_answers_attempt_version
        FOREIGN KEY (attempt_id, assessment_version_id)
        REFERENCES assessment_attempts (id, assessment_version_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assessment_answers_assessment_question
        FOREIGN KEY (assessment_question_id, assessment_version_id, question_version_id)
        REFERENCES assessment_questions (id, assessment_version_id, question_version_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE assessment_answer_options (
    answer_id BIGINT UNSIGNED NOT NULL,
    question_version_id BIGINT UNSIGNED NOT NULL,
    option_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (answer_id, option_id),
    CONSTRAINT fk_assessment_answer_options_answer
        FOREIGN KEY (answer_id, question_version_id)
        REFERENCES assessment_answers (id, question_version_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assessment_answer_options_option
        FOREIGN KEY (option_id, question_version_id)
        REFERENCES question_options (id, question_version_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE assessment_evaluations (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    attempt_id BIGINT UNSIGNED NOT NULL,
    evaluated_by_mentor_id BIGINT UNSIGNED NULL,
    supersedes_evaluation_id BIGINT UNSIGNED NULL,
    total_score DECIMAL(8,2) NOT NULL,
    outcome ENUM('pass', 'fail', 'needs_review', 'incomplete') NOT NULL,
    status ENUM('draft', 'reviewed', 'published', 'corrected') NOT NULL DEFAULT 'draft',
    is_ai_assisted BOOLEAN NOT NULL DEFAULT FALSE,
    strengths TEXT NULL,
    improvement_areas TEXT NULL,
    next_action TEXT NULL,
    evaluated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    published_at DATETIME(3) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_assessment_evaluations_id_attempt (id, attempt_id),
    UNIQUE KEY uq_assessment_evaluations_supersedes (supersedes_evaluation_id),
    CONSTRAINT chk_assessment_evaluation_score CHECK (total_score >= 0),
    CONSTRAINT fk_assessment_evaluations_attempt
        FOREIGN KEY (attempt_id) REFERENCES assessment_attempts (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assessment_evaluations_mentor
        FOREIGN KEY (evaluated_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_assessment_evaluations_supersedes
        FOREIGN KEY (supersedes_evaluation_id) REFERENCES assessment_evaluations (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE assessment_answer_scores (
    evaluation_id BIGINT UNSIGNED NOT NULL,
    attempt_id BIGINT UNSIGNED NOT NULL,
    answer_id BIGINT UNSIGNED NOT NULL,
    score DECIMAL(8,2) NOT NULL,
    evaluator_feedback TEXT NULL,
    PRIMARY KEY (evaluation_id, answer_id),
    CONSTRAINT chk_assessment_answer_score CHECK (score >= 0),
    CONSTRAINT fk_assessment_answer_scores_evaluation
        FOREIGN KEY (evaluation_id, attempt_id)
        REFERENCES assessment_evaluations (id, attempt_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assessment_answer_scores_answer
        FOREIGN KEY (answer_id, attempt_id)
        REFERENCES assessment_answers (id, attempt_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE practical_assignments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    assignment_code VARCHAR(50) NOT NULL,
    created_by_mentor_id BIGINT UNSIGNED NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_practical_assignments_code (assignment_code),
    CONSTRAINT fk_practical_assignments_creator
        FOREIGN KEY (created_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE practical_assignment_versions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    assignment_id BIGINT UNSIGNED NOT NULL,
    version_number INT UNSIGNED NOT NULL,
    title VARCHAR(200) NOT NULL,
    category ENUM(
        'programming', 'dsa', 'database', 'web_development', 'frontend',
        'testing', 'system_design', 'ai_engineering', 'project', 'research', 'other'
    ) NOT NULL,
    problem_statement MEDIUMTEXT NOT NULL,
    expected_deliverables TEXT NOT NULL,
    technology VARCHAR(150) NULL,
    difficulty ENUM('beginner', 'intermediate', 'advanced') NULL,
    maximum_marks DECIMAL(8,2) NOT NULL,
    rubric_version_id BIGINT UNSIGNED NULL,
    late_submission_policy ENUM('not_allowed', 'allow_with_penalty', 'allow')
        NOT NULL DEFAULT 'not_allowed',
    resubmissions_allowed BOOLEAN NOT NULL DEFAULT TRUE,
    maximum_attempts SMALLINT UNSIGNED NULL,
    status ENUM('draft', 'published', 'archived') NOT NULL DEFAULT 'draft',
    created_by_mentor_id BIGINT UNSIGNED NULL,
    published_at DATETIME(3) NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_practical_assignment_versions_number (assignment_id, version_number),
    UNIQUE KEY uq_practical_assignment_versions_id_rubric (id, rubric_version_id),
    CONSTRAINT chk_practical_assignment_marks CHECK (maximum_marks > 0),
    CONSTRAINT chk_practical_assignment_attempts
        CHECK (maximum_attempts IS NULL OR maximum_attempts > 0),
    CONSTRAINT fk_practical_assignment_versions_assignment
        FOREIGN KEY (assignment_id) REFERENCES practical_assignments (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_practical_assignment_versions_rubric
        FOREIGN KEY (rubric_version_id) REFERENCES rubric_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_practical_assignment_versions_creator
        FOREIGN KEY (created_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE practical_assignment_assignments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    assignment_version_id BIGINT UNSIGNED NOT NULL,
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
    PRIMARY KEY (id),
    UNIQUE KEY uq_practical_assignment_assignments_id_version (id, assignment_version_id),
    KEY ix_practical_assignment_targets_student (target_student_id, status),
    KEY ix_practical_assignment_targets_squad (target_squad_id, status),
    KEY ix_practical_assignment_targets_batch (target_batch_id, status),
    CONSTRAINT chk_practical_assignment_target
        CHECK (
            (target_type = 'student' AND target_student_id IS NOT NULL AND target_squad_id IS NULL AND target_batch_id IS NULL)
            OR (target_type = 'squad' AND target_student_id IS NULL AND target_squad_id IS NOT NULL AND target_batch_id IS NULL)
            OR (target_type = 'batch' AND target_student_id IS NULL AND target_squad_id IS NULL AND target_batch_id IS NOT NULL)
        ),
    CONSTRAINT chk_practical_assignment_window
        CHECK (due_at IS NULL OR available_from IS NULL OR due_at >= available_from),
    CONSTRAINT fk_practical_assignment_assignments_version
        FOREIGN KEY (assignment_version_id) REFERENCES practical_assignment_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_practical_assignment_assignments_student
        FOREIGN KEY (target_student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_practical_assignment_assignments_squad
        FOREIGN KEY (target_squad_id) REFERENCES squads (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_practical_assignment_assignments_batch
        FOREIGN KEY (target_batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_practical_assignment_assignments_mentor
        FOREIGN KEY (assigned_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE assignment_submissions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    assignment_assignment_id BIGINT UNSIGNED NOT NULL,
    assignment_version_id BIGINT UNSIGNED NOT NULL,
    submitted_by_student_id BIGINT UNSIGNED NULL,
    squad_id BIGINT UNSIGNED NULL,
    attempt_number SMALLINT UNSIGNED NOT NULL DEFAULT 1,
    repository_url VARCHAR(2048) NULL,
    documentation MEDIUMTEXT NULL,
    status ENUM('submitted', 'under_review', 'evaluated', 'needs_revision', 'accepted')
        NOT NULL DEFAULT 'submitted',
    submitted_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_assignment_submissions_id_student (id, submitted_by_student_id),
    UNIQUE KEY uq_assignment_submissions_id_squad (id, squad_id),
    KEY ix_assignment_submissions_student (submitted_by_student_id, status),
    KEY ix_assignment_submissions_squad (squad_id, status),
    CONSTRAINT chk_assignment_submission_target
        CHECK ((submitted_by_student_id IS NOT NULL AND squad_id IS NULL)
            OR (submitted_by_student_id IS NULL AND squad_id IS NOT NULL)),
    CONSTRAINT chk_assignment_submission_attempt CHECK (attempt_number > 0),
    CONSTRAINT fk_assignment_submissions_assignment_version
        FOREIGN KEY (assignment_assignment_id, assignment_version_id)
        REFERENCES practical_assignment_assignments (id, assignment_version_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assignment_submissions_student
        FOREIGN KEY (submitted_by_student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assignment_submissions_squad
        FOREIGN KEY (squad_id) REFERENCES squads (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE assignment_submission_files (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    submission_id BIGINT UNSIGNED NOT NULL,
    file_name VARCHAR(255) NOT NULL,
    location VARCHAR(2048) NOT NULL,
    media_type VARCHAR(150) NULL,
    file_size_bytes BIGINT UNSIGNED NULL,
    uploaded_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    CONSTRAINT fk_assignment_submission_files_submission
        FOREIGN KEY (submission_id) REFERENCES assignment_submissions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE assignment_contributions (
    submission_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    contribution_description TEXT NOT NULL,
    contribution_percentage DECIMAL(5,2) NULL,
    recorded_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (submission_id, student_id),
    CONSTRAINT chk_assignment_contribution_percentage
        CHECK (contribution_percentage IS NULL OR (contribution_percentage >= 0 AND contribution_percentage <= 100)),
    CONSTRAINT fk_assignment_contributions_submission
        FOREIGN KEY (submission_id) REFERENCES assignment_submissions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assignment_contributions_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE assignment_evaluations (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    submission_id BIGINT UNSIGNED NOT NULL,
    rubric_version_id BIGINT UNSIGNED NOT NULL,
    evaluated_by_mentor_id BIGINT UNSIGNED NULL,
    supersedes_evaluation_id BIGINT UNSIGNED NULL,
    total_score DECIMAL(8,2) NOT NULL,
    status ENUM('draft', 'reviewed', 'published', 'corrected') NOT NULL DEFAULT 'draft',
    is_ai_assisted BOOLEAN NOT NULL DEFAULT FALSE,
    strengths TEXT NULL,
    improvement_areas TEXT NULL,
    next_action TEXT NULL,
    evaluated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    published_at DATETIME(3) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_assignment_evaluations_id_rubric (id, rubric_version_id),
    UNIQUE KEY uq_assignment_evaluations_supersedes (supersedes_evaluation_id),
    CONSTRAINT chk_assignment_evaluation_score CHECK (total_score >= 0),
    CONSTRAINT fk_assignment_evaluations_submission
        FOREIGN KEY (submission_id) REFERENCES assignment_submissions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assignment_evaluations_rubric
        FOREIGN KEY (rubric_version_id) REFERENCES rubric_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assignment_evaluations_mentor
        FOREIGN KEY (evaluated_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_assignment_evaluations_supersedes
        FOREIGN KEY (supersedes_evaluation_id) REFERENCES assignment_evaluations (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE assignment_criterion_scores (
    evaluation_id BIGINT UNSIGNED NOT NULL,
    rubric_version_id BIGINT UNSIGNED NOT NULL,
    criterion_id BIGINT UNSIGNED NOT NULL,
    performance_level_id BIGINT UNSIGNED NULL,
    score DECIMAL(8,2) NOT NULL,
    feedback TEXT NULL,
    PRIMARY KEY (evaluation_id, criterion_id),
    CONSTRAINT chk_assignment_criterion_score CHECK (score >= 0),
    CONSTRAINT fk_assignment_criterion_scores_evaluation
        FOREIGN KEY (evaluation_id, rubric_version_id)
        REFERENCES assignment_evaluations (id, rubric_version_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assignment_criterion_scores_criterion
        FOREIGN KEY (criterion_id, rubric_version_id)
        REFERENCES rubric_criteria (id, rubric_version_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assignment_criterion_scores_level
        FOREIGN KEY (performance_level_id, criterion_id)
        REFERENCES rubric_performance_levels (id, criterion_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE evaluation_feedback (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    assessment_evaluation_id BIGINT UNSIGNED NULL,
    assignment_evaluation_id BIGINT UNSIGNED NULL,
    feedback_type ENUM('strength', 'improvement', 'next_action', 'general') NOT NULL,
    feedback_text TEXT NOT NULL,
    created_by_mentor_id BIGINT UNSIGNED NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_evaluation_feedback_assessment (assessment_evaluation_id),
    KEY ix_evaluation_feedback_assignment (assignment_evaluation_id),
    CONSTRAINT chk_evaluation_feedback_target
        CHECK ((assessment_evaluation_id IS NOT NULL AND assignment_evaluation_id IS NULL)
            OR (assessment_evaluation_id IS NULL AND assignment_evaluation_id IS NOT NULL)),
    CONSTRAINT fk_evaluation_feedback_assessment
        FOREIGN KEY (assessment_evaluation_id) REFERENCES assessment_evaluations (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_evaluation_feedback_assignment
        FOREIGN KEY (assignment_evaluation_id) REFERENCES assignment_evaluations (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_evaluation_feedback_mentor
        FOREIGN KEY (created_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE skill_evidence (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    assessment_evaluation_id BIGINT UNSIGNED NULL,
    assignment_evaluation_id BIGINT UNSIGNED NULL,
    demonstrated_level TINYINT UNSIGNED NOT NULL,
    evidence_description TEXT NOT NULL,
    recorded_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_skill_evidence_student_skill (student_id, skill_id, recorded_at),
    CONSTRAINT chk_assessment_skill_evidence_level CHECK (demonstrated_level <= 5),
    CONSTRAINT chk_assessment_skill_evidence_source
        CHECK ((assessment_evaluation_id IS NOT NULL AND assignment_evaluation_id IS NULL)
            OR (assessment_evaluation_id IS NULL AND assignment_evaluation_id IS NOT NULL)),
    CONSTRAINT fk_assessment_skill_evidence_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assessment_skill_evidence_skill
        FOREIGN KEY (skill_id) REFERENCES assessment_skills (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assessment_skill_evidence_assessment_evaluation
        FOREIGN KEY (assessment_evaluation_id) REFERENCES assessment_evaluations (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_assessment_skill_evidence_assignment_evaluation
        FOREIGN KEY (assignment_evaluation_id) REFERENCES assignment_evaluations (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE ai_evaluation_runs (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    assignment_submission_id BIGINT UNSIGNED NULL,
    assessment_attempt_id BIGINT UNSIGNED NULL,
    model_name VARCHAR(150) NOT NULL,
    status ENUM('queued', 'running', 'completed', 'failed', 'reviewed')
        NOT NULL DEFAULT 'queued',
    observations JSON NULL,
    suggested_score DECIMAL(8,2) NULL,
    reviewed_by_mentor_id BIGINT UNSIGNED NULL,
    reviewed_at DATETIME(3) NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_ai_evaluation_runs_submission (assignment_submission_id, created_at),
    KEY ix_ai_evaluation_runs_attempt (assessment_attempt_id, created_at),
    CONSTRAINT chk_ai_evaluation_run_target
        CHECK ((assignment_submission_id IS NOT NULL AND assessment_attempt_id IS NULL)
            OR (assignment_submission_id IS NULL AND assessment_attempt_id IS NOT NULL)),
    CONSTRAINT chk_ai_evaluation_suggested_score
        CHECK (suggested_score IS NULL OR suggested_score >= 0),
    CONSTRAINT fk_ai_evaluation_runs_assignment_submission
        FOREIGN KEY (assignment_submission_id) REFERENCES assignment_submissions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_ai_evaluation_runs_assessment_attempt
        FOREIGN KEY (assessment_attempt_id) REFERENCES assessment_attempts (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_ai_evaluation_runs_reviewer
        FOREIGN KEY (reviewed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE assessment_audit_history (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    actor_mentor_id BIGINT UNSIGNED NULL,
    actor_student_id BIGINT UNSIGNED NULL,
    entity_type VARCHAR(100) NOT NULL,
    entity_id BIGINT UNSIGNED NOT NULL,
    action ENUM('created', 'updated', 'approved', 'published', 'evaluated', 'corrected', 'accessed')
        NOT NULL,
    change_summary JSON NULL,
    occurred_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_assessment_audit_entity (entity_type, entity_id, occurred_at),
    KEY ix_assessment_audit_mentor (actor_mentor_id, occurred_at),
    KEY ix_assessment_audit_student (actor_student_id, occurred_at),
    CONSTRAINT chk_assessment_audit_single_actor
        CHECK (actor_mentor_id IS NULL OR actor_student_id IS NULL),
    CONSTRAINT fk_assessment_audit_mentor
        FOREIGN KEY (actor_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_assessment_audit_student
        FOREIGN KEY (actor_student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

-- Sample data for a freshly created database.
INSERT INTO mentors (id, external_user_id, display_name, email, status) VALUES
    (1, 'mentor-001', 'Priya Mehta', 'priya.mehta@example.com', 'active'),
    (2, 'mentor-002', 'Kunal Joshi', 'kunal.joshi@example.com', 'active');

INSERT INTO students (id, external_user_id, display_name, email, status) VALUES
    (1, 'student-001', 'Aarav Patel', 'aarav.patel@example.com', 'active'),
    (2, 'student-002', 'Maya Shah', 'maya.shah@example.com', 'active'),
    (3, 'student-003', 'Rohan Desai', 'rohan.desai@example.com', 'active');

INSERT INTO batches (id, batch_code, name, starts_on, ends_on, status) VALUES
    (1, 'FS-2025-01', 'Full Stack January 2025', '2025-01-15', '2025-07-15', 'active');

INSERT INTO batch_students (batch_id, student_id, enrolled_at, status) VALUES
    (1, 1, '2025-01-15 09:00:00.000', 'active'),
    (1, 2, '2025-01-15 09:05:00.000', 'active'),
    (1, 3, '2025-01-20 09:00:00.000', 'active');

INSERT INTO squads (id, batch_id, squad_code, name) VALUES
    (1, 1, 'SQUAD-A', 'Frontend Explorers');

INSERT INTO squad_members (squad_id, batch_id, student_id, joined_at) VALUES
    (1, 1, 1, '2025-01-15 09:10:00.000'),
    (1, 1, 2, '2025-01-15 09:10:00.000');

INSERT INTO question_banks (
    id, bank_code, name, description, technology, created_by_mentor_id
) VALUES (
    1, 'JS-FOUNDATIONS', 'JavaScript Foundations',
    'Questions covering JavaScript fundamentals.', 'JavaScript', 1
);

INSERT INTO questions (id, bank_id, question_code, created_by_mentor_id) VALUES
    (1, 1, 'JS-LET-CONST-01', 1),
    (2, 1, 'JS-DATA-TYPES-01', 1);

INSERT INTO question_versions (
    id, question_id, version_number, question_type, difficulty,
    question_text, expected_answer, evaluation_guide, maximum_marks,
    time_limit_seconds, status, created_by_mentor_id
) VALUES
    (1, 1, 1, 'multiple_choice', 'beginner',
     'Which declaration should be used for a value that will not be reassigned?',
     'const', 'Award full marks for selecting const.', 10.00, 60, 'approved', 1),
    (2, 2, 1, 'short_answer', 'beginner',
     'Name two primitive JavaScript data types.',
     'Examples include string, number, boolean, null, undefined, bigint, and symbol.',
     'Award credit for any two valid primitive types.', 10.00, 120, 'approved', 1);

INSERT INTO question_reviews (
    id, question_version_id, reviewer_mentor_id, decision, review_notes, reviewed_at
) VALUES
    (1, 1, 2, 'approved', 'Clear wording and a single unambiguous correct answer.',
     '2025-01-12 14:00:00.000'),
    (2, 2, 2, 'approved', 'Expected answer gives multiple acceptable examples.',
     '2025-01-12 14:15:00.000');

INSERT INTO question_options (
    id, question_version_id, option_text, is_correct, sequence_number
) VALUES
    (1, 1, 'let', FALSE, 1),
    (2, 1, 'const', TRUE, 2),
    (3, 1, 'var', FALSE, 3);

INSERT INTO topics (id, parent_topic_id, topic_code, name, description) VALUES
    (1, NULL, 'JAVASCRIPT', 'JavaScript', 'The JavaScript programming language.'),
    (2, 1, 'JS-DECLARATIONS', 'Variable Declarations', 'Declaring and assigning variables.');

INSERT INTO question_version_topics (question_version_id, topic_id) VALUES
    (1, 2),
    (2, 1);

INSERT INTO assessment_skills (id, skill_code, name, description) VALUES
    (1, 'JS-BASICS', 'JavaScript Basics', 'Understand core language constructs.'),
    (2, 'JS-REASONING', 'Programming Reasoning', 'Explain choices made in code.');

INSERT INTO question_version_skills (question_version_id, skill_id) VALUES
    (1, 1),
    (2, 1),
    (2, 2);

INSERT INTO question_tags (id, tag_name) VALUES
    (1, 'beginner'),
    (2, 'multiple-choice');

INSERT INTO question_version_tags (question_version_id, tag_id) VALUES
    (1, 1),
    (1, 2),
    (2, 1);

INSERT INTO rubrics (id, rubric_code, name, description, created_by_mentor_id) VALUES
    (1, 'RUBRIC-JS-01', 'JavaScript Assessment Rubric',
     'Scores correctness and clarity of explanation.', 1);

INSERT INTO rubric_versions (
    id, rubric_id, version_number, maximum_score, status,
    created_by_mentor_id, published_at
) VALUES (
    1, 1, 1, 100.00, 'published', 1, '2025-01-13 09:00:00.000'
);

INSERT INTO rubric_criteria (
    id, rubric_version_id, criterion_name, description, weight,
    sequence_number, evidence_required
) VALUES
    (1, 1, 'Technical correctness', 'Selects and applies correct JavaScript concepts.', 70.00, 1,
     'Correct answer or implementation.'),
    (2, 1, 'Explanation', 'Communicates reasoning clearly.', 30.00, 2,
     'A concise explanation of the approach.');

INSERT INTO rubric_performance_levels (
    id, criterion_id, level_number, level_name, description, score_multiplier
) VALUES
    (1, 1, 1, 'Beginning', 'Shows limited understanding of the criterion.', 0.0000),
    (2, 1, 2, 'Developing', 'Shows partial understanding with some errors.', 0.5000),
    (3, 1, 3, 'Proficient', 'Meets the criterion accurately.', 1.0000),
    (4, 2, 1, 'Beginning', 'Explanation is missing or unclear.', 0.0000),
    (5, 2, 2, 'Developing', 'Explanation is partly clear.', 0.5000),
    (6, 2, 3, 'Proficient', 'Explanation is clear and relevant.', 1.0000);

INSERT INTO assessments (id, assessment_code, created_by_mentor_id) VALUES
    (1, 'JS-CHECKPOINT-01', 1);

INSERT INTO assessment_versions (
    id, assessment_id, version_number, title, description, assessment_type,
    objective, duration_minutes, total_marks, passing_marks, negative_marking,
    late_submission_policy, maximum_attempts, rubric_version_id, status,
    starts_at, ends_at, created_by_mentor_id, published_at
) VALUES (
    1, 1, 1, 'JavaScript Foundations Checkpoint',
    'A short check of fundamental JavaScript concepts.',
    'concept_test', 'Assess understanding of declarations and primitive types.',
    20, 100.00, 70.00, FALSE, 'not_allowed', 2, 1, 'published',
    '2025-02-01 09:00:00.000', '2025-02-28 23:59:00.000',
    1, '2025-01-15 10:00:00.000'
);

INSERT INTO assessment_questions (
    id, assessment_version_id, question_version_id, sequence_number,
    marks, negative_marks, is_required
) VALUES
    (1, 1, 1, 1, 100.00, 0.00, TRUE);

INSERT INTO assessment_assignments (
    id, assessment_version_id, target_type, target_student_id,
    assigned_by_mentor_id, assigned_at, available_from, due_at, status, instructions
) VALUES (
    1, 1, 'student', 1, 1,
    '2025-02-01 09:00:00.000', '2025-02-01 09:00:00.000',
    '2025-02-28 23:59:00.000', 'completed',
    'Complete the checkpoint independently before the due date.'
);

INSERT INTO assessment_attempts (
    id, assignment_id, assessment_version_id, student_id, attempt_number,
    status, started_at, submitted_at, time_spent_seconds
) VALUES (
    1, 1, 1, 1, 1, 'evaluated',
    '2025-02-10 09:00:00.000', '2025-02-10 09:12:00.000', 720
);

INSERT INTO assessment_answers (
    id, attempt_id, assessment_version_id, assessment_question_id,
    question_version_id, response_text, response_json, answered_at
) VALUES (
    1, 1, 1, 1, 1, 'const',
    JSON_OBJECT('selected_option', 2),
    '2025-02-10 09:05:00.000'
);

INSERT INTO assessment_answer_options (answer_id, question_version_id, option_id) VALUES
    (1, 1, 2);

INSERT INTO assessment_evaluations (
    id, attempt_id, evaluated_by_mentor_id, total_score, outcome, status,
    is_ai_assisted, strengths, improvement_areas, next_action,
    evaluated_at, published_at
) VALUES (
    1, 1, 1, 100.00, 'pass', 'published', FALSE,
    'Correctly identified the immutable declaration.',
    'Continue practicing the distinction between let and const.',
    'Proceed to the next JavaScript module.',
    '2025-02-11 10:00:00.000', '2025-02-11 10:15:00.000'
);

INSERT INTO assessment_answer_scores (
    evaluation_id, attempt_id, answer_id, score, evaluator_feedback
) VALUES (
    1, 1, 1, 100.00, 'Correct answer.'
);

INSERT INTO practical_assignments (id, assignment_code, created_by_mentor_id) VALUES
    (1, 'PRACTICAL-JS-01', 1);

INSERT INTO practical_assignment_versions (
    id, assignment_id, version_number, title, category, problem_statement,
    expected_deliverables, technology, difficulty, maximum_marks,
    rubric_version_id, late_submission_policy, resubmissions_allowed,
    maximum_attempts, status, created_by_mentor_id, published_at
) VALUES (
    1, 1, 1, 'Build a Profile Summary', 'programming',
    'Write a small JavaScript program that stores a learner name, course, and progress percentage, then prints a readable profile summary.',
    'Submit the JavaScript source and a brief explanation of the variable declarations.',
    'JavaScript', 'beginner', 100.00, 1, 'allow', TRUE, 3,
    'published', 1, '2025-02-01 10:00:00.000'
);

INSERT INTO practical_assignment_assignments (
    id, assignment_version_id, target_type, target_student_id,
    assigned_by_mentor_id, assigned_at, available_from, due_at, status
) VALUES (
    1, 1, 'student', 1, 1,
    '2025-02-03 09:00:00.000', '2025-02-03 09:00:00.000',
    '2025-02-10 23:59:00.000', 'evaluated'
);

INSERT INTO assignment_submissions (
    id, assignment_assignment_id, assignment_version_id, submitted_by_student_id,
    squad_id, attempt_number, repository_url, documentation, status, submitted_at
) VALUES (
    1, 1, 1, 1, NULL, 1,
    'https://example.com/submissions/profile-summary',
    'Uses const for fixed values and let for the progress value.',
    'evaluated', '2025-02-07 15:30:00.000'
);

INSERT INTO assignment_submission_files (
    id, submission_id, file_name, location, media_type, file_size_bytes
) VALUES (
    1, 1, 'profile-summary.js',
    'https://example.com/submissions/profile-summary.js',
    'text/javascript', 256
);

INSERT INTO assignment_contributions (
    submission_id, student_id, contribution_description, contribution_percentage
) VALUES (
    1, 1, 'Implemented the JavaScript program and wrote the explanation.', 100.00
);

INSERT INTO assignment_evaluations (
    id, submission_id, rubric_version_id, evaluated_by_mentor_id,
    total_score, status, is_ai_assisted, strengths, improvement_areas,
    next_action, evaluated_at, published_at
) VALUES (
    1, 1, 1, 1, 92.00, 'published', FALSE,
    'The program is correct and uses declarations appropriately.',
    'Add input validation in a future iteration.',
    'Continue to DOM selection activities.',
    '2025-02-08 10:00:00.000', '2025-02-08 10:15:00.000'
);

INSERT INTO assignment_criterion_scores (
    evaluation_id, rubric_version_id, criterion_id, performance_level_id, score, feedback
) VALUES
    (1, 1, 1, 3, 66.00, 'The program meets the functional requirements.'),
    (1, 1, 2, 6, 26.00, 'The explanation is clear and concise.');

INSERT INTO evaluation_feedback (
    id, assignment_evaluation_id, feedback_type, feedback_text, created_by_mentor_id
) VALUES
    (1, 1, 'strength', 'Good use of const for values that do not change.', 1),
    (2, 1, 'improvement', 'Consider validating the progress value before displaying it.', 1),
    (3, 1, 'next_action', 'Move on to selecting and updating DOM elements.', 1);

INSERT INTO skill_evidence (
    id, student_id, skill_id, assessment_evaluation_id, assignment_evaluation_id,
    demonstrated_level, evidence_description, recorded_at
) VALUES (
    1, 1, 1, NULL, 1, 4,
    'The submitted profile summary demonstrates correct use of JavaScript declarations.',
    '2025-02-08 10:00:00.000'
);

INSERT INTO ai_evaluation_runs (
    id, assignment_submission_id, assessment_attempt_id, model_name, status,
    observations, suggested_score, reviewed_by_mentor_id, reviewed_at
) VALUES (
    1, 1, NULL, 'sample-evaluator-v1', 'reviewed',
    JSON_OBJECT('summary', 'Correct variable usage observed.', 'confidence', 0.94),
    92.00, 1, '2025-02-08 10:00:00.000'
);

INSERT INTO assessment_audit_history (
    id, actor_mentor_id, actor_student_id, entity_type, entity_id,
    action, change_summary, occurred_at
) VALUES
    (1, 1, NULL, 'question_version', 1, 'approved',
     JSON_OBJECT('decision', 'approved', 'reviewer_id', 2),
     '2025-01-12 14:00:00.000'),
    (2, NULL, 1, 'assessment_attempt', 1, 'evaluated',
     JSON_OBJECT('outcome', 'pass', 'score', 100),
     '2025-02-11 10:00:00.000');
