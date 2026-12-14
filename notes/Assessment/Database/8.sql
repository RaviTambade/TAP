CREATE DATABASE IF NOT EXISTS tflmentor_placement
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_0900_ai_ci;

USE tflmentor_placement;

CREATE TABLE students (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    external_user_id VARCHAR(191) NULL,
    student_code VARCHAR(50) NOT NULL,
    display_name VARCHAR(200) NOT NULL,
    email VARCHAR(254) NOT NULL,
    status ENUM('active', 'completed', 'alumni', 'inactive') NOT NULL DEFAULT 'active',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_placement_students_external_user (external_user_id),
    UNIQUE KEY uq_placement_students_code (student_code),
    UNIQUE KEY uq_placement_students_email (email)
) ENGINE = InnoDB;

CREATE TABLE mentors (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    external_user_id VARCHAR(191) NULL,
    display_name VARCHAR(200) NOT NULL,
    email VARCHAR(254) NULL,
    status ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    PRIMARY KEY (id),
    UNIQUE KEY uq_placement_mentors_external_user (external_user_id),
    UNIQUE KEY uq_placement_mentors_email (email)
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
    UNIQUE KEY uq_placement_batches_code (batch_code),
    CONSTRAINT chk_placement_batch_dates
        CHECK (ends_on IS NULL OR starts_on IS NULL OR ends_on >= starts_on)
) ENGINE = InnoDB;

CREATE TABLE batch_students (
    batch_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    enrolled_at DATE NOT NULL,
    status ENUM('active', 'completed', 'withdrawn') NOT NULL DEFAULT 'active',
    PRIMARY KEY (batch_id, student_id),
    CONSTRAINT fk_placement_batch_students_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_placement_batch_students_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE candidate_profiles (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    career_objective TEXT NULL,
    github_url VARCHAR(2048) NULL,
    linkedin_url VARCHAR(2048) NULL,
    is_placement_active BOOLEAN NOT NULL DEFAULT FALSE,
    profile_status ENUM('draft', 'in_review', 'approved', 'inactive')
        NOT NULL DEFAULT 'draft',
    last_updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_candidate_profiles_student (student_id),
    UNIQUE KEY uq_candidate_profiles_id_student (id, student_id),
    CONSTRAINT fk_candidate_profiles_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE candidate_employer_consents (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    employer_id BIGINT UNSIGNED NOT NULL,
    consent_scope ENUM('profile', 'resume', 'portfolio', 'recruitment')
        NOT NULL DEFAULT 'recruitment',
    consented_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    revoked_at DATETIME(3) NULL,
    consent_text_version VARCHAR(50) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_candidate_consent_id_student_employer (id, student_id, employer_id),
    KEY ix_candidate_consents_student_employer (student_id, employer_id, revoked_at),
    CONSTRAINT chk_candidate_consent_dates
        CHECK (revoked_at IS NULL OR revoked_at >= consented_at),
    CONSTRAINT fk_candidate_consents_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE placement_skills (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    skill_code VARCHAR(50) NOT NULL,
    name VARCHAR(150) NOT NULL,
    domain_name VARCHAR(120) NULL,
    description TEXT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_placement_skills_code (skill_code)
) ENGINE = InnoDB;

CREATE TABLE candidate_skills (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    candidate_profile_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    proficiency_level TINYINT UNSIGNED NOT NULL,
    verification_status ENUM('unverified', 'pending_review', 'verified', 'rejected')
        NOT NULL DEFAULT 'unverified',
    verified_by_mentor_id BIGINT UNSIGNED NULL,
    verified_at DATETIME(3) NULL,
    source_system VARCHAR(100) NULL,
    source_record_id VARCHAR(191) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_candidate_skills_profile_skill (candidate_profile_id, skill_id),
    UNIQUE KEY uq_candidate_skills_id_profile_skill (id, candidate_profile_id, skill_id),
    CONSTRAINT chk_candidate_skill_level CHECK (proficiency_level <= 5),
    CONSTRAINT chk_candidate_skill_verification
        CHECK (verification_status <> 'verified'
            OR (verified_by_mentor_id IS NOT NULL AND verified_at IS NOT NULL)),
    CONSTRAINT fk_candidate_skills_profile_student
        FOREIGN KEY (candidate_profile_id, student_id)
        REFERENCES candidate_profiles (id, student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_candidate_skills_skill
        FOREIGN KEY (skill_id) REFERENCES placement_skills (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_candidate_skills_verifier
        FOREIGN KEY (verified_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE candidate_skill_evidence (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    candidate_skill_id BIGINT UNSIGNED NOT NULL,
    candidate_profile_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    evidence_type ENUM('assessment', 'project', 'assignment', 'interview', 'mentor_review', 'other')
        NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NOT NULL,
    reference_url VARCHAR(2048) NULL,
    source_system VARCHAR(100) NULL,
    source_record_id VARCHAR(191) NULL,
    verified BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    CONSTRAINT fk_candidate_skill_evidence_skill
        FOREIGN KEY (candidate_skill_id, candidate_profile_id, skill_id)
        REFERENCES candidate_skills (id, candidate_profile_id, skill_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE candidate_resumes (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    candidate_profile_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    resume_name VARCHAR(150) NOT NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    archived_at DATETIME(3) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_candidate_resumes_id_student (id, student_id),
    CONSTRAINT fk_candidate_resumes_profile_student
        FOREIGN KEY (candidate_profile_id, student_id)
        REFERENCES candidate_profiles (id, student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE resume_versions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    resume_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    version_number INT UNSIGNED NOT NULL,
    storage_location VARCHAR(2048) NULL,
    resume_content JSON NULL,
    status ENUM('draft', 'pending_review', 'approved', 'rejected', 'archived')
        NOT NULL DEFAULT 'draft',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    approved_at DATETIME(3) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_resume_versions_number (resume_id, version_number),
    UNIQUE KEY uq_resume_versions_id_student (id, student_id),
    CONSTRAINT fk_resume_versions_resume_student
        FOREIGN KEY (resume_id, student_id) REFERENCES candidate_resumes (id, student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE resume_reviews (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    resume_version_id BIGINT UNSIGNED NOT NULL,
    reviewer_mentor_id BIGINT UNSIGNED NOT NULL,
    decision ENUM('approved', 'rejected', 'changes_requested') NOT NULL,
    review_notes TEXT NULL,
    reviewed_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_resume_reviews_version (resume_version_id, reviewed_at),
    CONSTRAINT fk_resume_reviews_version
        FOREIGN KEY (resume_version_id) REFERENCES resume_versions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_resume_reviews_mentor
        FOREIGN KEY (reviewer_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE portfolio_projects (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    project_code VARCHAR(50) NOT NULL,
    title VARCHAR(200) NOT NULL,
    project_category ENUM('individual', 'squad', 'capstone', 'other') NOT NULL,
    business_problem MEDIUMTEXT NOT NULL,
    architecture_description MEDIUMTEXT NULL,
    technology_stack TEXT NULL,
    repository_url VARCHAR(2048) NULL,
    live_application_url VARCHAR(2048) NULL,
    documentation_url VARCHAR(2048) NULL,
    status ENUM('draft', 'in_progress', 'completed', 'reviewed', 'archived')
        NOT NULL DEFAULT 'draft',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_portfolio_projects_code (project_code)
) ENGINE = InnoDB;

CREATE TABLE project_contributions (
    project_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    responsibility VARCHAR(200) NOT NULL,
    contribution_description MEDIUMTEXT NOT NULL,
    demonstration_reference VARCHAR(2048) NULL,
    is_individually_verified BOOLEAN NOT NULL DEFAULT FALSE,
    verified_by_mentor_id BIGINT UNSIGNED NULL,
    verified_at DATETIME(3) NULL,
    PRIMARY KEY (project_id, student_id),
    CONSTRAINT chk_project_contribution_verification
        CHECK (is_individually_verified = FALSE
            OR (verified_by_mentor_id IS NOT NULL AND verified_at IS NOT NULL)),
    CONSTRAINT fk_project_contributions_project
        FOREIGN KEY (project_id) REFERENCES portfolio_projects (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_project_contributions_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_project_contributions_verifier
        FOREIGN KEY (verified_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE portfolio_evidence (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    project_id BIGINT UNSIGNED NOT NULL,
    evidence_type ENUM(
        'source_code', 'documentation', 'test_results', 'deployment',
        'demonstration', 'design', 'other'
    ) NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NULL,
    reference_url VARCHAR(2048) NOT NULL,
    reviewed_by_mentor_id BIGINT UNSIGNED NULL,
    reviewed_at DATETIME(3) NULL,
    review_status ENUM('pending', 'approved', 'rejected') NOT NULL DEFAULT 'pending',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_portfolio_evidence_project (project_id, evidence_type),
    CONSTRAINT fk_portfolio_evidence_project
        FOREIGN KEY (project_id) REFERENCES portfolio_projects (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_portfolio_evidence_reviewer
        FOREIGN KEY (reviewed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE project_skills (
    project_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (project_id, skill_id),
    CONSTRAINT fk_project_skills_project
        FOREIGN KEY (project_id) REFERENCES portfolio_projects (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_project_skills_skill
        FOREIGN KEY (skill_id) REFERENCES placement_skills (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE project_reviews (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    project_id BIGINT UNSIGNED NOT NULL,
    reviewer_mentor_id BIGINT UNSIGNED NOT NULL,
    overall_score DECIMAL(8,2) NULL,
    maximum_score DECIMAL(8,2) NULL,
    business_understanding TEXT NULL,
    strengths TEXT NULL,
    improvement_areas TEXT NULL,
    reviewed_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_project_reviews_project (project_id, reviewed_at),
    CONSTRAINT chk_project_review_scores
        CHECK (overall_score IS NULL OR overall_score >= 0),
    CONSTRAINT chk_project_review_maximum
        CHECK (maximum_score IS NULL OR maximum_score > 0),
    CONSTRAINT fk_project_reviews_project
        FOREIGN KEY (project_id) REFERENCES portfolio_projects (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_project_reviews_mentor
        FOREIGN KEY (reviewer_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE employers (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    employer_code VARCHAR(50) NOT NULL,
    company_name VARCHAR(200) NOT NULL,
    industry VARCHAR(150) NULL,
    website_url VARCHAR(2048) NULL,
    headquarters_location VARCHAR(200) NULL,
    relationship_status ENUM('prospect', 'active', 'inactive', 'former')
        NOT NULL DEFAULT 'prospect',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_employers_code (employer_code),
    UNIQUE KEY uq_employers_id_name (id, company_name)
) ENGINE = InnoDB;

ALTER TABLE candidate_employer_consents
    ADD CONSTRAINT fk_candidate_consents_employer
        FOREIGN KEY (employer_id) REFERENCES employers (id)
        ON UPDATE CASCADE ON DELETE RESTRICT;

CREATE TABLE employer_contacts (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    employer_id BIGINT UNSIGNED NOT NULL,
    contact_name VARCHAR(200) NOT NULL,
    job_title VARCHAR(150) NULL,
    email VARCHAR(254) NULL,
    phone VARCHAR(32) NULL,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    status ENUM('active', 'inactive') NOT NULL DEFAULT 'active',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_employer_contacts_employer (employer_id, status),
    CONSTRAINT fk_employer_contacts_employer
        FOREIGN KEY (employer_id) REFERENCES employers (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE job_opportunities (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    employer_id BIGINT UNSIGNED NOT NULL,
    job_code VARCHAR(50) NOT NULL,
    job_title VARCHAR(200) NOT NULL,
    description MEDIUMTEXT NOT NULL,
    employment_type ENUM('full_time', 'internship', 'apprenticeship', 'contract', 'other')
        NOT NULL DEFAULT 'full_time',
    experience_level VARCHAR(100) NULL,
    minimum_experience_months SMALLINT UNSIGNED NULL,
    location VARCHAR(200) NULL,
    work_mode ENUM('onsite', 'hybrid', 'remote', 'unspecified')
        NOT NULL DEFAULT 'unspecified',
    salary_min DECIMAL(12,2) NULL,
    salary_max DECIMAL(12,2) NULL,
    currency_code CHAR(3) NULL,
    application_deadline DATETIME(3) NULL,
    status ENUM('draft', 'open', 'paused', 'closed', 'cancelled')
        NOT NULL DEFAULT 'draft',
    created_by_contact_id BIGINT UNSIGNED NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_job_opportunities_employer_code (employer_id, job_code),
    UNIQUE KEY uq_job_opportunities_id_employer (id, employer_id),
    KEY ix_job_opportunities_status_deadline (status, application_deadline),
    CONSTRAINT chk_job_salary_range
        CHECK (salary_max IS NULL OR salary_min IS NULL OR salary_max >= salary_min),
    CONSTRAINT fk_job_opportunities_employer
        FOREIGN KEY (employer_id) REFERENCES employers (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_job_opportunities_contact
        FOREIGN KEY (created_by_contact_id) REFERENCES employer_contacts (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE job_skill_requirements (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    job_opportunity_id BIGINT UNSIGNED NOT NULL,
    skill_id BIGINT UNSIGNED NOT NULL,
    requirement_type ENUM('required', 'preferred') NOT NULL,
    minimum_level TINYINT UNSIGNED NULL,
    importance_weight DECIMAL(6,3) NOT NULL DEFAULT 1.000,
    requirement_notes TEXT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_job_skill_requirement (job_opportunity_id, skill_id, requirement_type),
    UNIQUE KEY uq_job_skill_requirements_id_job (id, job_opportunity_id),
    CONSTRAINT chk_job_skill_requirement_level
        CHECK (minimum_level IS NULL OR minimum_level <= 5),
    CONSTRAINT chk_job_skill_requirement_weight CHECK (importance_weight > 0),
    CONSTRAINT fk_job_skill_requirements_job
        FOREIGN KEY (job_opportunity_id) REFERENCES job_opportunities (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_job_skill_requirements_skill
        FOREIGN KEY (skill_id) REFERENCES placement_skills (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE job_eligibility_rules (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    job_opportunity_id BIGINT UNSIGNED NOT NULL,
    rule_type ENUM(
        'academic_percentage', 'backlog_count', 'branch',
        'graduation_year', 'location', 'skill', 'experience',
        'communication', 'other'
    ) NOT NULL,
    operator ENUM('equals', 'not_equals', 'greater_than', 'at_least',
        'less_than', 'at_most', 'in_list', 'contains') NOT NULL,
    rule_value JSON NOT NULL,
    is_mandatory BOOLEAN NOT NULL DEFAULT TRUE,
    rule_description TEXT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_job_eligibility_rules_id_job (id, job_opportunity_id),
    KEY ix_job_eligibility_rules_job (job_opportunity_id, is_mandatory),
    CONSTRAINT fk_job_eligibility_rules_job
        FOREIGN KEY (job_opportunity_id) REFERENCES job_opportunities (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE recruitment_drives (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    employer_id BIGINT UNSIGNED NOT NULL,
    drive_code VARCHAR(50) NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT NULL,
    application_starts_at DATETIME(3) NULL,
    application_ends_at DATETIME(3) NULL,
    vacancies SMALLINT UNSIGNED NULL,
    status ENUM('planned', 'active', 'completed', 'cancelled')
        NOT NULL DEFAULT 'planned',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_recruitment_drives_employer_code (employer_id, drive_code),
    UNIQUE KEY uq_recruitment_drives_id_employer (id, employer_id),
    CONSTRAINT chk_recruitment_drive_dates
        CHECK (application_ends_at IS NULL OR application_starts_at IS NULL
            OR application_ends_at >= application_starts_at),
    CONSTRAINT fk_recruitment_drives_employer
        FOREIGN KEY (employer_id) REFERENCES employers (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE recruitment_drive_jobs (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    drive_id BIGINT UNSIGNED NOT NULL,
    employer_id BIGINT UNSIGNED NOT NULL,
    job_opportunity_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_recruitment_drive_job (drive_id, job_opportunity_id),
    UNIQUE KEY uq_recruitment_drive_jobs_id_job (id, job_opportunity_id),
    CONSTRAINT fk_recruitment_drive_jobs_drive_employer
        FOREIGN KEY (drive_id, employer_id) REFERENCES recruitment_drives (id, employer_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_recruitment_drive_jobs_job_employer
        FOREIGN KEY (job_opportunity_id, employer_id)
        REFERENCES job_opportunities (id, employer_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE recruitment_drive_batches (
    drive_id BIGINT UNSIGNED NOT NULL,
    batch_id BIGINT UNSIGNED NOT NULL,
    PRIMARY KEY (drive_id, batch_id),
    CONSTRAINT fk_recruitment_drive_batches_drive
        FOREIGN KEY (drive_id) REFERENCES recruitment_drives (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_recruitment_drive_batches_batch
        FOREIGN KEY (batch_id) REFERENCES batches (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE candidate_employer_consent_history (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    consent_id BIGINT UNSIGNED NOT NULL,
    action ENUM('granted', 'scope_updated', 'revoked') NOT NULL,
    changed_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    change_reason TEXT NULL,
    PRIMARY KEY (id),
    KEY ix_candidate_consent_history (consent_id, changed_at),
    CONSTRAINT fk_candidate_consent_history_consent
        FOREIGN KEY (consent_id) REFERENCES candidate_employer_consents (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE job_applications (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    job_opportunity_id BIGINT UNSIGNED NOT NULL,
    employer_id BIGINT UNSIGNED NOT NULL,
    resume_version_id BIGINT UNSIGNED NOT NULL,
    consent_id BIGINT UNSIGNED NOT NULL,
    drive_job_id BIGINT UNSIGNED NULL,
    status ENUM(
        'draft', 'applied', 'shortlisted', 'interview_scheduled',
        'selected', 'offered', 'rejected', 'withdrawn', 'joined'
    ) NOT NULL DEFAULT 'draft',
    applied_at DATETIME(3) NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    updated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3)
        ON UPDATE CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_job_applications_id_student (id, student_id),
    UNIQUE KEY uq_job_applications_id_job (id, job_opportunity_id),
    UNIQUE KEY uq_job_applications_id_job_student (id, job_opportunity_id, student_id),
    UNIQUE KEY uq_job_applications_student_job (student_id, job_opportunity_id),
    KEY ix_job_applications_job_status (job_opportunity_id, status),
    KEY ix_job_applications_student_status (student_id, status),
    CONSTRAINT fk_job_applications_job_employer
        FOREIGN KEY (job_opportunity_id, employer_id)
        REFERENCES job_opportunities (id, employer_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_job_applications_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_job_applications_resume_student
        FOREIGN KEY (resume_version_id, student_id) REFERENCES resume_versions (id, student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_job_applications_consent
        FOREIGN KEY (consent_id, student_id, employer_id)
        REFERENCES candidate_employer_consents (id, student_id, employer_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_job_applications_drive_job
        FOREIGN KEY (drive_job_id, job_opportunity_id)
        REFERENCES recruitment_drive_jobs (id, job_opportunity_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE application_status_history (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    application_id BIGINT UNSIGNED NOT NULL,
    previous_status ENUM(
        'draft', 'applied', 'shortlisted', 'interview_scheduled',
        'selected', 'offered', 'rejected', 'withdrawn', 'joined'
    ) NULL,
    new_status ENUM(
        'draft', 'applied', 'shortlisted', 'interview_scheduled',
        'selected', 'offered', 'rejected', 'withdrawn', 'joined'
    ) NOT NULL,
    changed_by_mentor_id BIGINT UNSIGNED NULL,
    changed_by_employer_contact_id BIGINT UNSIGNED NULL,
    change_reason TEXT NULL,
    changed_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_application_status_history_application (application_id, changed_at),
    CONSTRAINT chk_application_status_actor
        CHECK (changed_by_mentor_id IS NULL OR changed_by_employer_contact_id IS NULL),
    CONSTRAINT fk_application_status_history_application
        FOREIGN KEY (application_id) REFERENCES job_applications (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_application_status_history_mentor
        FOREIGN KEY (changed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_application_status_history_employer_contact
        FOREIGN KEY (changed_by_employer_contact_id) REFERENCES employer_contacts (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE job_recruitment_stages (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    job_opportunity_id BIGINT UNSIGNED NOT NULL,
    stage_code VARCHAR(50) NOT NULL,
    stage_name VARCHAR(150) NOT NULL,
    description TEXT NULL,
    sequence_number SMALLINT UNSIGNED NOT NULL,
    is_required BOOLEAN NOT NULL DEFAULT TRUE,
    PRIMARY KEY (id),
    UNIQUE KEY uq_job_recruitment_stages_code (job_opportunity_id, stage_code),
    UNIQUE KEY uq_job_recruitment_stages_sequence (job_opportunity_id, sequence_number),
    UNIQUE KEY uq_job_recruitment_stages_id_job (id, job_opportunity_id),
    CONSTRAINT fk_job_recruitment_stages_job
        FOREIGN KEY (job_opportunity_id) REFERENCES job_opportunities (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE application_stage_history (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    application_id BIGINT UNSIGNED NOT NULL,
    job_opportunity_id BIGINT UNSIGNED NOT NULL,
    recruitment_stage_id BIGINT UNSIGNED NOT NULL,
    stage_status ENUM('pending', 'in_progress', 'passed', 'failed', 'skipped', 'withdrawn')
        NOT NULL DEFAULT 'pending',
    changed_by_mentor_id BIGINT UNSIGNED NULL,
    changed_by_employer_contact_id BIGINT UNSIGNED NULL,
    notes TEXT NULL,
    occurred_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_application_stage_history_application (application_id, occurred_at),
    CONSTRAINT chk_application_stage_actor
        CHECK (changed_by_mentor_id IS NULL OR changed_by_employer_contact_id IS NULL),
    CONSTRAINT fk_application_stage_history_application_job
        FOREIGN KEY (application_id, job_opportunity_id)
        REFERENCES job_applications (id, job_opportunity_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_application_stage_history_stage_job
        FOREIGN KEY (recruitment_stage_id, job_opportunity_id)
        REFERENCES job_recruitment_stages (id, job_opportunity_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_application_stage_history_mentor
        FOREIGN KEY (changed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_application_stage_history_employer_contact
        FOREIGN KEY (changed_by_employer_contact_id) REFERENCES employer_contacts (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE eligibility_assessments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    job_opportunity_id BIGINT UNSIGNED NOT NULL,
    application_id BIGINT UNSIGNED NULL,
    outcome ENUM('eligible', 'not_eligible', 'needs_review') NOT NULL,
    evaluated_by_mentor_id BIGINT UNSIGNED NULL,
    evaluation_notes TEXT NULL,
    evaluated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_eligibility_assessments_id_job (id, job_opportunity_id),
    KEY ix_eligibility_assessments_student_job (student_id, job_opportunity_id, evaluated_at),
    CONSTRAINT fk_eligibility_assessments_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_eligibility_assessments_job
        FOREIGN KEY (job_opportunity_id) REFERENCES job_opportunities (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_eligibility_assessments_application
        FOREIGN KEY (application_id, job_opportunity_id, student_id)
        REFERENCES job_applications (id, job_opportunity_id, student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_eligibility_assessments_mentor
        FOREIGN KEY (evaluated_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE eligibility_rule_results (
    eligibility_assessment_id BIGINT UNSIGNED NOT NULL,
    job_opportunity_id BIGINT UNSIGNED NOT NULL,
    eligibility_rule_id BIGINT UNSIGNED NOT NULL,
    result ENUM('pass', 'fail', 'unknown', 'waived') NOT NULL,
    evidence_summary TEXT NULL,
    PRIMARY KEY (eligibility_assessment_id, eligibility_rule_id),
    CONSTRAINT fk_eligibility_rule_results_assessment
        FOREIGN KEY (eligibility_assessment_id, job_opportunity_id)
        REFERENCES eligibility_assessments (id, job_opportunity_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_eligibility_rule_results_rule
        FOREIGN KEY (eligibility_rule_id, job_opportunity_id)
        REFERENCES job_eligibility_rules (id, job_opportunity_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE mentor_recommendations (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    job_opportunity_id BIGINT UNSIGNED NOT NULL,
    mentor_id BIGINT UNSIGNED NOT NULL,
    recommendation ENUM('recommend', 'do_not_recommend', 'defer') NOT NULL,
    rationale TEXT NOT NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_mentor_recommendations_student_job (student_id, job_opportunity_id, created_at),
    CONSTRAINT fk_mentor_recommendations_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_mentor_recommendations_job
        FOREIGN KEY (job_opportunity_id) REFERENCES job_opportunities (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_mentor_recommendations_mentor
        FOREIGN KEY (mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE interviews (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    application_id BIGINT UNSIGNED NULL,
    interview_type ENUM(
        'diagnostic', 'technical', 'dsa', 'project_discussion',
        'communication', 'behavioral', 'mock', 'employer', 'other'
    ) NOT NULL,
    title VARCHAR(200) NOT NULL,
    technology VARCHAR(100) NULL,
    difficulty ENUM('beginner', 'intermediate', 'advanced') NULL,
    scheduled_at DATETIME(3) NOT NULL,
    duration_minutes SMALLINT UNSIGNED NOT NULL,
    status ENUM('scheduled', 'in_progress', 'completed', 'cancelled', 'rescheduled')
        NOT NULL DEFAULT 'scheduled',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_interviews_id_student (id, student_id),
    KEY ix_interviews_student_schedule (student_id, scheduled_at, status),
    CONSTRAINT chk_interview_duration CHECK (duration_minutes > 0),
    CONSTRAINT fk_interviews_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_interviews_application_student
        FOREIGN KEY (application_id, student_id)
        REFERENCES job_applications (id, student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE interview_panel (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    interview_id BIGINT UNSIGNED NOT NULL,
    mentor_id BIGINT UNSIGNED NULL,
    employer_contact_id BIGINT UNSIGNED NULL,
    panel_role VARCHAR(100) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_interview_panel_mentor (interview_id, mentor_id),
    UNIQUE KEY uq_interview_panel_employer_contact (interview_id, employer_contact_id),
    CONSTRAINT chk_interview_panel_member
        CHECK ((mentor_id IS NOT NULL AND employer_contact_id IS NULL)
            OR (mentor_id IS NULL AND employer_contact_id IS NOT NULL)),
    CONSTRAINT fk_interview_panel_interview
        FOREIGN KEY (interview_id) REFERENCES interviews (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_interview_panel_mentor
        FOREIGN KEY (mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_interview_panel_employer_contact
        FOREIGN KEY (employer_contact_id) REFERENCES employer_contacts (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE interview_questions_asked (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    interview_id BIGINT UNSIGNED NOT NULL,
    question_text MEDIUMTEXT NOT NULL,
    topic VARCHAR(150) NULL,
    candidate_response MEDIUMTEXT NULL,
    response_notes TEXT NULL,
    score DECIMAL(7,2) NULL,
    maximum_score DECIMAL(7,2) NULL,
    sequence_number SMALLINT UNSIGNED NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_interview_questions_order (interview_id, sequence_number),
    CONSTRAINT chk_interview_question_score
        CHECK (score IS NULL OR score >= 0),
    CONSTRAINT chk_interview_question_max_score
        CHECK (maximum_score IS NULL OR maximum_score > 0),
    CONSTRAINT fk_interview_questions_interview
        FOREIGN KEY (interview_id) REFERENCES interviews (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE interview_evaluations (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    interview_id BIGINT UNSIGNED NOT NULL,
    evaluated_by_mentor_id BIGINT UNSIGNED NULL,
    evaluated_by_employer_contact_id BIGINT UNSIGNED NULL,
    technical_score DECIMAL(7,2) NULL,
    problem_solving_score DECIMAL(7,2) NULL,
    communication_score DECIMAL(7,2) NULL,
    total_score DECIMAL(8,2) NULL,
    maximum_score DECIMAL(8,2) NULL,
    recommendation ENUM('strong_yes', 'yes', 'needs_practice', 'no') NULL,
    strengths TEXT NULL,
    improvement_areas TEXT NULL,
    next_preparation_activities TEXT NULL,
    evaluated_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_interview_evaluations_id_interview (id, interview_id),
    CONSTRAINT chk_interview_evaluator
        CHECK ((evaluated_by_mentor_id IS NOT NULL AND evaluated_by_employer_contact_id IS NULL)
            OR (evaluated_by_mentor_id IS NULL AND evaluated_by_employer_contact_id IS NOT NULL)),
    CONSTRAINT chk_interview_evaluation_scores
        CHECK (
            (technical_score IS NULL OR technical_score >= 0)
            AND (problem_solving_score IS NULL OR problem_solving_score >= 0)
            AND (communication_score IS NULL OR communication_score >= 0)
            AND (total_score IS NULL OR total_score >= 0)
            AND (maximum_score IS NULL OR maximum_score > 0)
        ),
    CONSTRAINT fk_interview_evaluations_interview
        FOREIGN KEY (interview_id) REFERENCES interviews (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_interview_evaluations_mentor
        FOREIGN KEY (evaluated_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_interview_evaluations_employer_contact
        FOREIGN KEY (evaluated_by_employer_contact_id) REFERENCES employer_contacts (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE interview_feedback (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    interview_evaluation_id BIGINT UNSIGNED NOT NULL,
    feedback_type ENUM('strength', 'improvement', 'recommendation', 'general') NOT NULL,
    feedback_text MEDIUMTEXT NOT NULL,
    visibility ENUM('student_visible', 'mentor_only', 'employer_shared')
        NOT NULL DEFAULT 'student_visible',
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_interview_feedback_evaluation (interview_evaluation_id),
    CONSTRAINT fk_interview_feedback_evaluation
        FOREIGN KEY (interview_evaluation_id) REFERENCES interview_evaluations (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE readiness_dimensions (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    dimension_code VARCHAR(50) NOT NULL,
    name VARCHAR(150) NOT NULL,
    description TEXT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_readiness_dimensions_code (dimension_code)
) ENGINE = InnoDB;

CREATE TABLE readiness_assessments (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    job_opportunity_id BIGINT UNSIGNED NULL,
    role_title VARCHAR(200) NOT NULL,
    readiness_level TINYINT UNSIGNED NOT NULL,
    overall_score DECIMAL(5,2) NULL,
    status ENUM('draft', 'under_review', 'verified', 'not_ready')
        NOT NULL DEFAULT 'draft',
    assessed_by_mentor_id BIGINT UNSIGNED NOT NULL,
    rationale MEDIUMTEXT NOT NULL,
    assessed_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    verified_at DATETIME(3) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_readiness_assessments_id_student (id, student_id),
    KEY ix_readiness_assessments_student_role (student_id, role_title, assessed_at),
    CONSTRAINT chk_readiness_assessment_level
        CHECK (readiness_level BETWEEN 1 AND 5),
    CONSTRAINT chk_readiness_assessment_score
        CHECK (overall_score IS NULL OR (overall_score >= 0 AND overall_score <= 100)),
    CONSTRAINT chk_readiness_assessment_verification
        CHECK (status <> 'verified' OR verified_at IS NOT NULL),
    CONSTRAINT fk_readiness_assessments_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_readiness_assessments_job
        FOREIGN KEY (job_opportunity_id) REFERENCES job_opportunities (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_readiness_assessments_mentor
        FOREIGN KEY (assessed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE readiness_assessment_dimensions (
    assessment_id BIGINT UNSIGNED NOT NULL,
    dimension_id BIGINT UNSIGNED NOT NULL,
    score DECIMAL(5,2) NOT NULL,
    maximum_score DECIMAL(5,2) NOT NULL,
    evidence_summary TEXT NULL,
    PRIMARY KEY (assessment_id, dimension_id),
    CONSTRAINT chk_readiness_dimension_scores
        CHECK (score >= 0 AND maximum_score > 0 AND score <= maximum_score),
    CONSTRAINT fk_readiness_assessment_dimensions_assessment
        FOREIGN KEY (assessment_id) REFERENCES readiness_assessments (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_readiness_assessment_dimensions_dimension
        FOREIGN KEY (dimension_id) REFERENCES readiness_dimensions (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE readiness_assessment_evidence (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    assessment_id BIGINT UNSIGNED NOT NULL,
    evidence_type ENUM('skill', 'project', 'interview', 'assessment', 'portfolio', 'other')
        NOT NULL,
    source_system VARCHAR(100) NULL,
    source_record_id VARCHAR(191) NULL,
    evidence_description TEXT NOT NULL,
    reference_url VARCHAR(2048) NULL,
    PRIMARY KEY (id),
    KEY ix_readiness_assessment_evidence_assessment (assessment_id),
    CONSTRAINT fk_readiness_assessment_evidence_assessment
        FOREIGN KEY (assessment_id) REFERENCES readiness_assessments (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE job_match_runs (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    student_id BIGINT UNSIGNED NOT NULL,
    job_opportunity_id BIGINT UNSIGNED NOT NULL,
    match_score DECIMAL(5,2) NOT NULL,
    match_strength ENUM('weak', 'moderate', 'strong') NOT NULL,
    matching_method ENUM('rules', 'ai_assisted', 'combined') NOT NULL,
    model_or_rules_version VARCHAR(100) NOT NULL,
    explanation JSON NOT NULL,
    status ENUM('generated', 'mentor_reviewed', 'dismissed', 'recommended')
        NOT NULL DEFAULT 'generated',
    reviewed_by_mentor_id BIGINT UNSIGNED NULL,
    reviewed_at DATETIME(3) NULL,
    created_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_job_match_runs_id_job_student (id, job_opportunity_id, student_id),
    KEY ix_job_match_runs_job_score (job_opportunity_id, match_score),
    KEY ix_job_match_runs_student (student_id, created_at),
    CONSTRAINT chk_job_match_score CHECK (match_score >= 0 AND match_score <= 100),
    CONSTRAINT chk_job_match_review
        CHECK (status NOT IN ('mentor_reviewed', 'recommended')
            OR (reviewed_by_mentor_id IS NOT NULL AND reviewed_at IS NOT NULL)),
    CONSTRAINT fk_job_match_runs_student
        FOREIGN KEY (student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_job_match_runs_job
        FOREIGN KEY (job_opportunity_id) REFERENCES job_opportunities (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_job_match_runs_reviewer
        FOREIGN KEY (reviewed_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE job_match_requirement_results (
    match_run_id BIGINT UNSIGNED NOT NULL,
    job_opportunity_id BIGINT UNSIGNED NOT NULL,
    student_id BIGINT UNSIGNED NOT NULL,
    job_skill_requirement_id BIGINT UNSIGNED NOT NULL,
    result ENUM('verified_match', 'partial_match', 'not_demonstrated', 'not_assessed')
        NOT NULL,
    candidate_level TINYINT UNSIGNED NULL,
    evidence_summary TEXT NULL,
    PRIMARY KEY (match_run_id, job_skill_requirement_id),
    CONSTRAINT chk_job_match_candidate_level
        CHECK (candidate_level IS NULL OR candidate_level <= 5),
    CONSTRAINT fk_job_match_requirement_run
        FOREIGN KEY (match_run_id, job_opportunity_id, student_id)
        REFERENCES job_match_runs (id, job_opportunity_id, student_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_job_match_requirement_requirement
        FOREIGN KEY (job_skill_requirement_id, job_opportunity_id)
        REFERENCES job_skill_requirements (id, job_opportunity_id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE offers (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    application_id BIGINT UNSIGNED NOT NULL,
    offer_reference VARCHAR(100) NULL,
    job_title VARCHAR(200) NOT NULL,
    employment_type ENUM('full_time', 'internship', 'apprenticeship', 'contract', 'other')
        NOT NULL,
    salary_amount DECIMAL(12,2) NULL,
    currency_code CHAR(3) NULL,
    issued_at DATETIME(3) NOT NULL,
    expires_at DATETIME(3) NULL,
    status ENUM('issued', 'accepted', 'declined', 'expired', 'withdrawn')
        NOT NULL DEFAULT 'issued',
    recorded_by_mentor_id BIGINT UNSIGNED NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_offers_id_application (id, application_id),
    KEY ix_offers_application_status (application_id, status),
    CONSTRAINT chk_offer_dates CHECK (expires_at IS NULL OR expires_at >= issued_at),
    CONSTRAINT chk_offer_salary CHECK (salary_amount IS NULL OR salary_amount >= 0),
    CONSTRAINT fk_offers_application
        FOREIGN KEY (application_id) REFERENCES job_applications (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_offers_recorder
        FOREIGN KEY (recorded_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE placement_outcomes (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    application_id BIGINT UNSIGNED NOT NULL,
    offer_id BIGINT UNSIGNED NULL,
    outcome ENUM('placed', 'not_placed', 'withdrew', 'joined') NOT NULL,
    organization_verified BOOLEAN NOT NULL DEFAULT FALSE,
    verified_by_mentor_id BIGINT UNSIGNED NULL,
    outcome_date DATE NULL,
    verification_notes TEXT NULL,
    recorded_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    UNIQUE KEY uq_placement_outcomes_application (application_id),
    CONSTRAINT chk_placement_outcome_verification
        CHECK (organization_verified = FALSE OR verified_by_mentor_id IS NOT NULL),
    CONSTRAINT fk_placement_outcomes_application
        FOREIGN KEY (application_id) REFERENCES job_applications (id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_placement_outcomes_offer_application
        FOREIGN KEY (offer_id, application_id) REFERENCES offers (id, application_id)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    CONSTRAINT fk_placement_outcomes_verifier
        FOREIGN KEY (verified_by_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE = InnoDB;

CREATE TABLE placement_audit_history (
    id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
    actor_mentor_id BIGINT UNSIGNED NULL,
    actor_student_id BIGINT UNSIGNED NULL,
    actor_employer_contact_id BIGINT UNSIGNED NULL,
    entity_type VARCHAR(100) NOT NULL,
    entity_id BIGINT UNSIGNED NOT NULL,
    action ENUM(
        'created', 'updated', 'approved', 'published', 'applied',
        'status_changed', 'evaluated', 'offered', 'joined', 'accessed'
    ) NOT NULL,
    change_summary JSON NULL,
    occurred_at DATETIME(3) NOT NULL DEFAULT CURRENT_TIMESTAMP(3),
    PRIMARY KEY (id),
    KEY ix_placement_audit_entity (entity_type, entity_id, occurred_at),
    KEY ix_placement_audit_mentor (actor_mentor_id, occurred_at),
    KEY ix_placement_audit_student (actor_student_id, occurred_at),
    KEY ix_placement_audit_employer_contact (actor_employer_contact_id, occurred_at),
    CONSTRAINT chk_placement_audit_single_actor
        CHECK (
            (actor_mentor_id IS NOT NULL AND actor_student_id IS NULL AND actor_employer_contact_id IS NULL)
            OR (actor_mentor_id IS NULL AND actor_student_id IS NOT NULL AND actor_employer_contact_id IS NULL)
            OR (actor_mentor_id IS NULL AND actor_student_id IS NULL AND actor_employer_contact_id IS NOT NULL)
        ),
    CONSTRAINT fk_placement_audit_mentor
        FOREIGN KEY (actor_mentor_id) REFERENCES mentors (id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_placement_audit_student
        FOREIGN KEY (actor_student_id) REFERENCES students (id)
        ON UPDATE CASCADE ON DELETE SET NULL,
    CONSTRAINT fk_placement_audit_employer_contact
        FOREIGN KEY (actor_employer_contact_id) REFERENCES employer_contacts (id)
        ON UPDATE CASCADE ON DELETE SET NULL
) ENGINE = InnoDB;

-- Sample data for a freshly created database.
INSERT INTO students (
    id, external_user_id, student_code, display_name, email, status
) VALUES
    (1, 'student-001', 'STU-001', 'Aarav Patel', 'aarav.patel@example.com', 'completed'),
    (2, 'student-002', 'STU-002', 'Maya Shah', 'maya.shah@example.com', 'active');

INSERT INTO mentors (id, external_user_id, display_name, email, status) VALUES
    (1, 'mentor-001', 'Priya Mehta', 'priya.mehta@example.com', 'active'),
    (2, 'mentor-002', 'Kunal Joshi', 'kunal.joshi@example.com', 'active');

INSERT INTO batches (id, batch_code, name, starts_on, ends_on, status) VALUES
    (1, 'FS-2025-01', 'Full Stack January 2025', '2025-01-15', '2025-07-15', 'completed');

INSERT INTO batch_students (batch_id, student_id, enrolled_at, status) VALUES
    (1, 1, '2025-01-15', 'completed'),
    (1, 2, '2025-01-15', 'active');

INSERT INTO candidate_profiles (
    id, student_id, career_objective, github_url, linkedin_url,
    is_placement_active, profile_status, last_updated_at
) VALUES (
    1, 1, 'Seeking a junior full stack developer role focused on web applications.',
    'https://github.com/aarav-patel',
    'https://www.linkedin.com/in/aarav-patel',
    TRUE, 'approved', '2025-03-01 09:00:00.000'
);

INSERT INTO placement_skills (id, skill_code, name, domain_name, description) VALUES
    (1, 'JAVASCRIPT', 'JavaScript', 'Frontend', 'Build interactive browser applications.'),
    (2, 'SQL', 'SQL', 'Database', 'Query and manage relational data.');

INSERT INTO candidate_skills (
    id, candidate_profile_id, student_id, skill_id, proficiency_level,
    verification_status, verified_by_mentor_id, verified_at, source_system, source_record_id
) VALUES
    (1, 1, 1, 1, 4, 'verified', 1, '2025-03-02 10:00:00.000', 'learning-platform', 'SKILL-001'),
    (2, 1, 1, 2, 3, 'verified', 1, '2025-03-02 10:05:00.000', 'learning-platform', 'SKILL-002');

INSERT INTO candidate_skill_evidence (
    id, candidate_skill_id, candidate_profile_id, skill_id, evidence_type,
    title, description, reference_url, source_system, source_record_id, verified
) VALUES
    (1, 1, 1, 1, 'project', 'Interactive task list',
     'Demonstrates JavaScript fundamentals and browser event handling.',
     'https://example.com/portfolio/task-list', 'portfolio', 'PROJECT-001', TRUE),
    (2, 2, 1, 2, 'assessment', 'SQL fundamentals assessment',
     'Passed a practical assessment covering joins and aggregation.',
     'https://example.com/assessments/sql-fundamentals', 'assessment-platform', 'ASSESS-014', TRUE);

INSERT INTO candidate_resumes (
    id, candidate_profile_id, student_id, resume_name, created_at
) VALUES (
    1, 1, 1, 'Aarav Patel - Software Developer Resume', '2025-03-03 09:00:00.000'
);

INSERT INTO resume_versions (
    id, resume_id, student_id, version_number, storage_location,
    resume_content, status, created_at, approved_at
) VALUES (
    1, 1, 1, 1, 'https://example.com/resumes/aarav-patel-v1.pdf',
    JSON_OBJECT(
        'headline', 'Junior Full Stack Developer',
        'skills', JSON_ARRAY('JavaScript', 'SQL'),
        'project', 'Interactive task list'
    ),
    'approved', '2025-03-03 09:00:00.000', '2025-03-04 11:00:00.000'
);

INSERT INTO resume_reviews (
    id, resume_version_id, reviewer_mentor_id, decision, review_notes, reviewed_at
) VALUES (
    1, 1, 1, 'approved',
    'Clear project descriptions and relevant technical skills.',
    '2025-03-04 11:00:00.000'
);

INSERT INTO portfolio_projects (
    id, project_code, title, project_category, business_problem,
    architecture_description, technology_stack, repository_url,
    live_application_url, documentation_url, status
) VALUES (
    1, 'PORT-001', 'Interactive Task List',
    'individual',
    'Users need a simple way to track tasks and mark work as complete.',
    'A browser-based interface stores tasks in application state and updates the DOM.',
    'JavaScript, HTML, CSS',
    'https://github.com/aarav-patel/interactive-task-list',
    'https://example.com/apps/interactive-task-list',
    'https://example.com/docs/interactive-task-list',
    'reviewed'
);

INSERT INTO project_contributions (
    project_id, student_id, responsibility, contribution_description,
    demonstration_reference, is_individually_verified, verified_by_mentor_id, verified_at
) VALUES (
    1, 1, 'Frontend implementation',
    'Designed the task interface and implemented add, complete, and remove interactions.',
    'https://example.com/demos/interactive-task-list',
    TRUE, 1, '2025-03-10 14:00:00.000'
);

INSERT INTO portfolio_evidence (
    id, project_id, evidence_type, title, description, reference_url,
    reviewed_by_mentor_id, reviewed_at, review_status
) VALUES
    (1, 1, 'source_code', 'Project repository', 'Source code and commit history.',
     'https://github.com/aarav-patel/interactive-task-list', 1, '2025-03-10 14:00:00.000', 'approved'),
    (2, 1, 'demonstration', 'Working application', 'Live demonstration of task interactions.',
     'https://example.com/apps/interactive-task-list', 1, '2025-03-10 14:05:00.000', 'approved');

INSERT INTO project_skills (project_id, skill_id) VALUES
    (1, 1),
    (1, 2);

INSERT INTO project_reviews (
    id, project_id, reviewer_mentor_id, overall_score, maximum_score,
    business_understanding, strengths, improvement_areas, reviewed_at
) VALUES (
    1, 1, 1, 88.00, 100.00,
    'Identified a clear everyday task-tracking problem.',
    'The interface is easy to use and the JavaScript interactions work correctly.',
    'Add persistence so tasks remain available after refreshing the page.',
    '2025-03-10 14:15:00.000'
);

INSERT INTO employers (
    id, employer_code, company_name, industry, website_url,
    headquarters_location, relationship_status
) VALUES (
    1, 'ACME-TECH', 'Acme Technologies', 'Software', 'https://example.com',
    'Pune, India', 'active'
);

INSERT INTO employer_contacts (
    id, employer_id, contact_name, job_title, email, phone, is_primary, status
) VALUES (
    1, 1, 'Neha Kulkarni', 'Talent Acquisition Partner',
    'neha.kulkarni@example.com', '+91-2000000000', TRUE, 'active'
);

INSERT INTO job_opportunities (
    id, employer_id, job_code, job_title, description, employment_type,
    experience_level, minimum_experience_months, location, work_mode,
    salary_min, salary_max, currency_code, application_deadline,
    status, created_by_contact_id
) VALUES (
    1, 1, 'SWE-JR-001', 'Junior Software Engineer',
    'Build and maintain web application features with the product engineering team.',
    'full_time', 'Entry level', 0, 'Pune, India', 'hybrid',
    500000.00, 800000.00, 'INR', '2025-04-15 23:59:00.000',
    'open', 1
);

INSERT INTO job_skill_requirements (
    id, job_opportunity_id, skill_id, requirement_type, minimum_level,
    importance_weight, requirement_notes
) VALUES
    (1, 1, 1, 'required', 3, 2.000, 'Working knowledge of JavaScript.'),
    (2, 1, 2, 'preferred', 2, 1.000, 'Basic relational database skills are preferred.');

INSERT INTO job_eligibility_rules (
    id, job_opportunity_id, rule_type, operator, rule_value,
    is_mandatory, rule_description
) VALUES
    (1, 1, 'academic_percentage', 'at_least', JSON_OBJECT('value', 65),
     TRUE, 'Minimum academic percentage is 65.'),
    (2, 1, 'branch', 'in_list', JSON_ARRAY('Computer Science', 'Information Technology'),
     TRUE, 'Eligible degree branches are Computer Science and Information Technology.');

INSERT INTO recruitment_drives (
    id, employer_id, drive_code, title, description,
    application_starts_at, application_ends_at, vacancies, status
) VALUES (
    1, 1, 'DRIVE-2025-01', 'Acme Graduate Hiring',
    'Graduate hiring drive for junior software engineering roles.',
    '2025-03-01 09:00:00.000', '2025-04-15 23:59:00.000', 5, 'active'
);

INSERT INTO recruitment_drive_jobs (id, drive_id, employer_id, job_opportunity_id) VALUES
    (1, 1, 1, 1);

INSERT INTO recruitment_drive_batches (drive_id, batch_id) VALUES
    (1, 1);

INSERT INTO candidate_employer_consents (
    id, student_id, employer_id, consent_scope, consented_at, consent_text_version
) VALUES (
    1, 1, 1, 'recruitment', '2025-03-12 09:00:00.000', '2025-01'
);

INSERT INTO candidate_employer_consent_history (
    id, consent_id, action, changed_at, change_reason
) VALUES (
    1, 1, 'granted', '2025-03-12 09:00:00.000',
    'Candidate granted recruitment contact consent.'
);

INSERT INTO job_applications (
    id, student_id, job_opportunity_id, employer_id, resume_version_id,
    consent_id, drive_job_id, status, applied_at
) VALUES (
    1, 1, 1, 1, 1, 1, 1, 'joined', '2025-03-15 10:00:00.000'
);

INSERT INTO application_status_history (
    id, application_id, previous_status, new_status, changed_by_mentor_id,
    change_reason, changed_at
) VALUES
    (1, 1, 'draft', 'applied', NULL, 'Candidate submitted the application.', '2025-03-15 10:00:00.000'),
    (2, 1, 'applied', 'shortlisted', 1, 'Application met the initial screening criteria.', '2025-03-18 11:00:00.000'),
    (3, 1, 'shortlisted', 'interview_scheduled', 1, 'Interview invitation sent.', '2025-03-20 12:00:00.000'),
    (4, 1, 'interview_scheduled', 'selected', 1, 'Interview panel recommended the candidate.', '2025-03-28 15:00:00.000'),
    (5, 1, 'selected', 'offered', 1, 'Employer issued an offer.', '2025-04-01 10:00:00.000'),
    (6, 1, 'offered', 'joined', 1, 'Candidate joined the employer.', '2025-04-15 09:00:00.000');

INSERT INTO job_recruitment_stages (
    id, job_opportunity_id, stage_code, stage_name, description, sequence_number, is_required
) VALUES
    (1, 1, 'SCREEN', 'Application Screening', 'Review eligibility and application materials.', 1, TRUE),
    (2, 1, 'TECH', 'Technical Interview', 'Assess technical and problem-solving skills.', 2, TRUE),
    (3, 1, 'OFFER', 'Offer', 'Extend and confirm the employment offer.', 3, TRUE);

INSERT INTO application_stage_history (
    id, application_id, job_opportunity_id, recruitment_stage_id, stage_status,
    changed_by_mentor_id, notes, occurred_at
) VALUES
    (1, 1, 1, 1, 'passed', 1, 'Application meets the required criteria.', '2025-03-18 11:00:00.000'),
    (2, 1, 1, 2, 'passed', 1, 'Technical interview completed successfully.', '2025-03-28 15:00:00.000'),
    (3, 1, 1, 3, 'passed', 1, 'Offer accepted and candidate joined.', '2025-04-15 09:00:00.000');

INSERT INTO eligibility_assessments (
    id, student_id, job_opportunity_id, application_id, outcome,
    evaluated_by_mentor_id, evaluation_notes, evaluated_at
) VALUES (
    1, 1, 1, 1, 'eligible', 1,
    'Verified skills meet the required JavaScript level; other eligibility criteria were reviewed.',
    '2025-03-16 10:00:00.000'
);

INSERT INTO eligibility_rule_results (
    eligibility_assessment_id, job_opportunity_id, eligibility_rule_id, result, evidence_summary
) VALUES
    (1, 1, 1, 'pass', 'Academic records meet the stated threshold.'),
    (1, 1, 2, 'pass', 'Candidate degree branch is Information Technology.');

INSERT INTO mentor_recommendations (
    id, student_id, job_opportunity_id, mentor_id, recommendation, rationale, created_at
) VALUES (
    1, 1, 1, 1, 'recommend',
    'The candidate has verified JavaScript skills and a reviewed project portfolio.',
    '2025-03-18 12:00:00.000'
);

INSERT INTO interviews (
    id, student_id, application_id, interview_type, title, technology,
    difficulty, scheduled_at, duration_minutes, status
) VALUES (
    1, 1, 1, 'employer', 'Junior Software Engineer Technical Interview',
    'JavaScript', 'intermediate', '2025-03-28 14:00:00.000', 60, 'completed'
);

INSERT INTO interview_panel (
    id, interview_id, employer_contact_id, panel_role
) VALUES (
    1, 1, 1, 'Technical interviewer'
);

INSERT INTO interview_questions_asked (
    id, interview_id, question_text, topic, candidate_response, response_notes,
    score, maximum_score, sequence_number
) VALUES (
    1, 1, 'How would you update a page when a user clicks a button?',
    'DOM events', 'Select the button, attach a click listener, and update the target element.',
    'Explained event handling and element selection clearly.',
    8.00, 10.00, 1
);

INSERT INTO interview_evaluations (
    id, interview_id, evaluated_by_employer_contact_id, technical_score,
    problem_solving_score, communication_score, total_score, maximum_score,
    recommendation, strengths, improvement_areas, next_preparation_activities,
    evaluated_at
) VALUES (
    1, 1, 1, 8.00, 8.00, 9.00, 25.00, 30.00, 'yes',
    'Communicated clearly and demonstrated a solid JavaScript foundation.',
    'Continue practicing asynchronous programming patterns.',
    'Review promises and async/await with a small API exercise.',
    '2025-03-28 15:00:00.000'
);

INSERT INTO interview_feedback (
    id, interview_evaluation_id, feedback_type, feedback_text, visibility
) VALUES
    (1, 1, 'strength', 'Clear explanation of DOM event handling.', 'student_visible'),
    (2, 1, 'improvement', 'Practice explaining asynchronous code step by step.', 'student_visible');

INSERT INTO readiness_dimensions (id, dimension_code, name, description) VALUES
    (1, 'TECHNICAL', 'Technical Skills', 'Role-specific technical knowledge.'),
    (2, 'COMMUNICATION', 'Communication', 'Ability to explain ideas and collaborate.');

INSERT INTO readiness_assessments (
    id, student_id, job_opportunity_id, role_title, readiness_level,
    overall_score, status, assessed_by_mentor_id, rationale, assessed_at, verified_at
) VALUES (
    1, 1, 1, 'Junior Software Engineer', 4, 85.00, 'verified', 1,
    'Candidate meets the role requirements and has completed a successful technical interview.',
    '2025-03-29 10:00:00.000', '2025-03-29 11:00:00.000'
);

INSERT INTO readiness_assessment_dimensions (
    assessment_id, dimension_id, score, maximum_score, evidence_summary
) VALUES
    (1, 1, 42.00, 50.00, 'Verified skills and project review support technical readiness.'),
    (1, 2, 43.00, 50.00, 'Interview panel noted clear communication.');

INSERT INTO readiness_assessment_evidence (
    id, assessment_id, evidence_type, source_system, source_record_id,
    evidence_description, reference_url
) VALUES (
    1, 1, 'interview', 'placement-platform', 'INTERVIEW-001',
    'Completed employer technical interview with a positive recommendation.',
    'https://example.com/interviews/1'
);

INSERT INTO job_match_runs (
    id, student_id, job_opportunity_id, match_score, match_strength,
    matching_method, model_or_rules_version, explanation, status,
    reviewed_by_mentor_id, reviewed_at
) VALUES (
    1, 1, 1, 86.50, 'strong', 'combined', 'placement-match-v1',
    JSON_OBJECT('matched_required_skills', 1, 'matched_preferred_skills', 1),
    'recommended', 1, '2025-03-14 16:00:00.000'
);

INSERT INTO job_match_requirement_results (
    match_run_id, job_opportunity_id, student_id, job_skill_requirement_id,
    result, candidate_level, evidence_summary
) VALUES
    (1, 1, 1, 1, 'verified_match', 4, 'JavaScript proficiency is verified at level 4.'),
    (1, 1, 1, 2, 'verified_match', 3, 'SQL proficiency is verified at level 3.');

INSERT INTO offers (
    id, application_id, offer_reference, job_title, employment_type,
    salary_amount, currency_code, issued_at, expires_at, status, recorded_by_mentor_id
) VALUES (
    1, 1, 'OFFER-ACME-001', 'Junior Software Engineer', 'full_time',
    700000.00, 'INR', '2025-04-01 10:00:00.000',
    '2025-04-10 23:59:00.000', 'accepted', 1
);

INSERT INTO placement_outcomes (
    id, application_id, offer_id, outcome, organization_verified,
    verified_by_mentor_id, outcome_date, verification_notes
) VALUES (
    1, 1, 1, 'joined', TRUE, 1, '2025-04-15',
    'Joining confirmed with the employer.'
);

INSERT INTO placement_audit_history (
    id, actor_mentor_id, actor_student_id, actor_employer_contact_id,
    entity_type, entity_id, action, change_summary, occurred_at
) VALUES
    (1, 1, NULL, NULL, 'candidate_profile', 1, 'approved',
     JSON_OBJECT('profile_status', 'approved'), '2025-03-04 11:00:00.000'),
    (2, NULL, 1, NULL, 'job_application', 1, 'applied',
     JSON_OBJECT('job_code', 'SWE-JR-001'), '2025-03-15 10:00:00.000'),
    (3, NULL, NULL, 1, 'job_application', 1, 'status_changed',
     JSON_OBJECT('new_status', 'joined'), '2025-04-15 09:00:00.000');
