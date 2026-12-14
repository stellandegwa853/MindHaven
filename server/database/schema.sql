-- ============================================================
-- Mental Health Peer Counselling System
-- Database Schema
-- Author: Stella Ndegwa
-- USIU-Africa | Software Engineering Project I
-- ============================================================

CREATE DATABASE IF NOT EXISTS mental_health_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE mental_health_db;

-- ============================================================
-- TABLE: users
-- Central user table for all roles (student, counsellor, admin)
-- ============================================================
CREATE TABLE users (
  user_id       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  full_name     VARCHAR(150)  NOT NULL,
  email         VARCHAR(255)  NOT NULL UNIQUE,
  password_hash VARCHAR(255)  NOT NULL,
  role          ENUM('student', 'counsellor', 'admin') NOT NULL DEFAULT 'student',
  is_active     BOOLEAN       NOT NULL DEFAULT TRUE,
  is_verified   BOOLEAN       NOT NULL DEFAULT FALSE,  -- admin must verify counsellors
  profile_photo VARCHAR(500)  NULL,
  created_at    TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at    TIMESTAMP     NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ============================================================
-- TABLE: student_profiles
-- Extra info specific to students
-- ============================================================
CREATE TABLE student_profiles (
  profile_id    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id       INT UNSIGNED NOT NULL UNIQUE,
  student_id_no VARCHAR(20)  NULL,         -- e.g. "669749"
  department    VARCHAR(150) NULL,
  year_of_study TINYINT      NULL,
  bio           TEXT         NULL,
  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE: counsellor_profiles
-- Extra info and verification status for peer counsellors
-- ============================================================
CREATE TABLE counsellor_profiles (
  profile_id        INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id           INT UNSIGNED NOT NULL UNIQUE,
  specialization    VARCHAR(200) NULL,        -- e.g. "Anxiety, Academic Stress"
  bio               TEXT         NULL,
  verification_doc  VARCHAR(500) NULL,        -- path to uploaded credential doc
  verified_by       INT UNSIGNED NULL,        -- admin user_id who approved
  verified_at       TIMESTAMP    NULL,
  FOREIGN KEY (user_id)      REFERENCES users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (verified_by)  REFERENCES users(user_id) ON DELETE SET NULL
);

-- ============================================================
-- TABLE: counsellor_availability
-- Weekly recurring availability slots for each counsellor
-- ============================================================
CREATE TABLE counsellor_availability (
  availability_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  counsellor_id   INT UNSIGNED NOT NULL,
  day_of_week     ENUM('Monday','Tuesday','Wednesday','Thursday','Friday','Saturday','Sunday') NOT NULL,
  start_time      TIME         NOT NULL,
  end_time        TIME         NOT NULL,
  is_active       BOOLEAN      NOT NULL DEFAULT TRUE,
  FOREIGN KEY (counsellor_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE: appointments
-- Session bookings made by students
-- ============================================================
CREATE TABLE appointments (
  appointment_id  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  student_id      INT UNSIGNED NOT NULL,
  counsellor_id   INT UNSIGNED NOT NULL,
  scheduled_date  DATE         NOT NULL,
  start_time      TIME         NOT NULL,
  end_time        TIME         NOT NULL,
  status          ENUM('pending','confirmed','cancelled','completed') NOT NULL DEFAULT 'pending',
  cancel_reason   TEXT         NULL,
  created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (student_id)    REFERENCES users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (counsellor_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE: sessions
-- The actual counselling session linked to an appointment
-- ============================================================
CREATE TABLE sessions (
  session_id      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  appointment_id  INT UNSIGNED NOT NULL UNIQUE,
  started_at      TIMESTAMP    NULL,
  ended_at        TIMESTAMP    NULL,
  session_notes   TEXT         NULL,   -- counsellor private notes
  session_status  ENUM('scheduled','in_progress','completed','missed') NOT NULL DEFAULT 'scheduled',
  FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE: messages
-- Real-time chat messages within a session
-- ============================================================
CREATE TABLE messages (
  message_id    INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  session_id    INT UNSIGNED NOT NULL,
  sender_id     INT UNSIGNED NOT NULL,
  message_text  TEXT         NOT NULL,
  is_flagged    BOOLEAN      NOT NULL DEFAULT FALSE,  -- risk detection flag
  sent_at       TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (session_id) REFERENCES sessions(session_id) ON DELETE CASCADE,
  FOREIGN KEY (sender_id)  REFERENCES users(user_id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE: journal_entries
-- Private reflections written by students
-- ============================================================
CREATE TABLE journal_entries (
  entry_id      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  student_id    INT UNSIGNED NOT NULL,
  title         VARCHAR(300) NULL,
  body          TEXT         NOT NULL,
  mood          ENUM('great','good','okay','low','very_low') NULL,
  is_flagged    BOOLEAN      NOT NULL DEFAULT FALSE,  -- risk detection flag
  created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (student_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE: mood_tracker
-- Daily mood log entries from the student dashboard widget
-- ============================================================
CREATE TABLE mood_tracker (
  mood_id       INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  student_id    INT UNSIGNED NOT NULL,
  mood_score    TINYINT      NOT NULL CHECK (mood_score BETWEEN 1 AND 5),  -- 1=very low, 5=great
  note          TEXT         NULL,
  logged_date   DATE         NOT NULL,
  logged_at     TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_student_day (student_id, logged_date),
  FOREIGN KEY (student_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE: resources
-- Mental health articles, videos, and self-help materials
-- ============================================================
CREATE TABLE resources (
  resource_id   INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  title         VARCHAR(300) NOT NULL,
  resource_type ENUM('article','video','self_help','external_link') NOT NULL,
  description   TEXT         NULL,
  content_url   VARCHAR(500) NULL,   -- link or file path
  content_body  LONGTEXT     NULL,   -- inline article text
  tags          VARCHAR(500) NULL,   -- comma-separated e.g. "anxiety,stress"
  is_published  BOOLEAN      NOT NULL DEFAULT TRUE,
  created_by    INT UNSIGNED NULL,   -- admin user_id
  created_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at    TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  FOREIGN KEY (created_by) REFERENCES users(user_id) ON DELETE SET NULL
);

-- ============================================================
-- TABLE: notifications
-- In-app alerts for appointments, session reminders, etc.
-- ============================================================
CREATE TABLE notifications (
  notification_id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id         INT UNSIGNED NOT NULL,
  title           VARCHAR(200) NOT NULL,
  body            TEXT         NOT NULL,
  notif_type      ENUM('appointment','session','message','system','risk_alert') NOT NULL,
  is_read         BOOLEAN      NOT NULL DEFAULT FALSE,
  reference_id    INT UNSIGNED NULL,   -- optional: FK to appointment/session/message
  created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE: referrals
-- Records when a student is referred to professional services
-- ============================================================
CREATE TABLE referrals (
  referral_id     INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  student_id      INT UNSIGNED NOT NULL,
  referred_by     INT UNSIGNED NOT NULL,  -- counsellor or admin user_id
  institution     VARCHAR(300) NOT NULL,  -- e.g. "USIU Counselling Centre"
  reason          TEXT         NOT NULL,
  status          ENUM('pending','accepted','completed') NOT NULL DEFAULT 'pending',
  referral_notes  TEXT         NULL,
  created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (student_id)  REFERENCES users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (referred_by) REFERENCES users(user_id) ON DELETE CASCADE
);

-- ============================================================
-- TABLE: risk_flags
-- Logs discreet risk detections from messages or journals
-- ============================================================
CREATE TABLE risk_flags (
  flag_id         INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  student_id      INT UNSIGNED NOT NULL,
  source_type     ENUM('message','journal') NOT NULL,
  source_id       INT UNSIGNED NOT NULL,  -- message_id or entry_id
  risk_level      ENUM('low','medium','high') NOT NULL,
  trigger_keyword VARCHAR(500) NULL,       -- detected keyword(s)
  reviewed_by     INT UNSIGNED NULL,       -- admin or counsellor who reviewed
  reviewed_at     TIMESTAMP    NULL,
  resolution      TEXT         NULL,
  created_at      TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (student_id)  REFERENCES users(user_id) ON DELETE CASCADE,
  FOREIGN KEY (reviewed_by) REFERENCES users(user_id) ON DELETE SET NULL
);

-- ============================================================
-- TABLE: audit_logs
-- Tracks key admin actions for accountability
-- ============================================================
CREATE TABLE audit_logs (
  log_id      INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  actor_id    INT UNSIGNED NOT NULL,   -- user who performed the action
  action      VARCHAR(200) NOT NULL,   -- e.g. "VERIFIED_COUNSELLOR"
  target_type VARCHAR(100) NULL,       -- e.g. "user", "resource"
  target_id   INT UNSIGNED NULL,
  details     TEXT         NULL,
  performed_at TIMESTAMP   NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (actor_id) REFERENCES users(user_id) ON DELETE CASCADE
);

-- ============================================================
-- INDEXES for performance
-- ============================================================
CREATE INDEX idx_appointments_student    ON appointments(student_id);
CREATE INDEX idx_appointments_counsellor ON appointments(counsellor_id);
CREATE INDEX idx_appointments_date       ON appointments(scheduled_date);
CREATE INDEX idx_messages_session        ON messages(session_id);
CREATE INDEX idx_messages_sender         ON messages(sender_id);
CREATE INDEX idx_journal_student         ON journal_entries(student_id);
CREATE INDEX idx_mood_student            ON mood_tracker(student_id);
CREATE INDEX idx_notifications_user      ON notifications(user_id, is_read);
CREATE INDEX idx_risk_flags_student      ON risk_flags(student_id);

-- ============================================================
-- SEED DATA: Default admin account
-- Generate your own hash before running, e.g. from the server folder:
--   node -e "console.log(require('bcryptjs').hashSync('YOUR-PASSWORD', 12))"
-- and paste it in place of the placeholder below.
-- ============================================================
INSERT INTO users (full_name, email, password_hash, role, is_active, is_verified)
VALUES (
  'System Administrator',
  'admin@usiu.ac.ke',
  'REPLACE_WITH_BCRYPT_HASH',
  'admin',
  TRUE,
  TRUE
);

-- ============================================================
-- SEED DATA: Sample mental health resources
-- ============================================================
INSERT INTO resources (title, resource_type, description, tags, is_published, created_by)
VALUES
  ('Understanding Anxiety', 'article', 'An introduction to anxiety, its causes and coping strategies.', 'anxiety,stress,coping', TRUE, 1),
  ('Managing Academic Stress', 'article', 'Practical tips for university students dealing with exam pressure.', 'stress,academic,students', TRUE, 1),
  ('Mindfulness Basics', 'video', 'A short guided mindfulness exercise for beginners.', 'mindfulness,meditation,wellbeing', TRUE, 1),
  ('Crisis Helplines Kenya', 'external_link', 'A curated list of local mental health helplines including Befrienders Kenya.', 'crisis,helpline,kenya', TRUE, 1);
