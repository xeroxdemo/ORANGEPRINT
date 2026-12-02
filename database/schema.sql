-- ORANGE//PRINT — Full Schema v1
-- Import into database: orange_photocopy
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

-- 1) Customers (phone identity)
CREATE TABLE IF NOT EXISTS customers (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  phone         VARCHAR(15) NOT NULL,
  created_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  last_login_at DATETIME NULL,
  PRIMARY KEY (id),
  UNIQUE KEY uq_customers_phone (phone)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 2) OTP sessions
CREATE TABLE IF NOT EXISTS otp_sessions (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  customer_id  BIGINT UNSIGNED NULL,
  phone        VARCHAR(15) NOT NULL,
  otp_hash     CHAR(64) NOT NULL,              -- sha256(otp)
  purpose      VARCHAR(32) NOT NULL DEFAULT 'login',
  attempts     TINYINT UNSIGNED NOT NULL DEFAULT 0,
  max_attempts TINYINT UNSIGNED NOT NULL DEFAULT 5,
  expires_at   DATETIME NOT NULL,
  verified_at  DATETIME NULL,
  created_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_otp_phone (phone, created_at),
  KEY idx_otp_expires (expires_at),
  CONSTRAINT fk_otp_customer FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 3) Machines (kiosks)
CREATE TABLE IF NOT EXISTS machines (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  machine_code  VARCHAR(32) NOT NULL,          -- e.g. OP-M1
  name          VARCHAR(100) NOT NULL,
  location      VARCHAR(200) NULL,
  api_token_hash CHAR(64) NOT NULL,            -- sha256(machine token)
  status        ENUM('online','offline','unknown','error') NOT NULL DEFAULT 'unknown',
  printer_ready TINYINT(1) NOT NULL DEFAULT 0,
  last_seen_at  DATETIME NULL,
  enabled       TINYINT(1) NOT NULL DEFAULT 1,
  created_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_machines_code (machine_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 4) QR sessions (kiosk → phone handoff)
CREATE TABLE IF NOT EXISTS qr_sessions (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  machine_id   BIGINT UNSIGNED NOT NULL,
  token_hash   CHAR(64) NOT NULL,              -- sha256(token)
  purpose      VARCHAR(32) NOT NULL DEFAULT 'start_job',
  expires_at   DATETIME NOT NULL,
  used_at      DATETIME NULL,
  created_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_qr_token (token_hash),
  KEY idx_qr_machine (machine_id, created_at),
  CONSTRAINT fk_qr_machine FOREIGN KEY (machine_id) REFERENCES machines(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 5) Pricing versions
CREATE TABLE IF NOT EXISTS pricing_versions (
  id             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  version_label  VARCHAR(32) NOT NULL,         -- e.g. 2026-10-v1
  bw_a4_per_page DECIMAL(8,2) NOT NULL DEFAULT 2.00,
  bw_a3_per_page DECIMAL(8,2) NOT NULL DEFAULT 4.00,
  color_a4_per_page DECIMAL(8,2) NOT NULL DEFAULT 10.00,
  color_a3_per_page DECIMAL(8,2) NOT NULL DEFAULT 20.00,
  color_enabled  TINYINT(1) NOT NULL DEFAULT 0,
  active         TINYINT(1) NOT NULL DEFAULT 1,
  created_at     DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_pricing_label (version_label)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 6) Documents (uploaded PDFs)
CREATE TABLE IF NOT EXISTS documents (
  id             BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  customer_id    BIGINT UNSIGNED NULL,
  original_name  VARCHAR(255) NOT NULL,
  stored_name    VARCHAR(255) NOT NULL,        -- filename on disk
  mime_type      VARCHAR(64) NOT NULL DEFAULT 'application/pdf',
  size_bytes     BIGINT UNSIGNED NOT NULL,
  page_count     INT UNSIGNED NOT NULL DEFAULT 0,
  sha256         CHAR(64) NOT NULL,            -- file hash
  uploaded_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  delete_after   DATETIME NOT NULL,            -- 24h retention
  deleted_at     DATETIME NULL,
  PRIMARY KEY (id),
  KEY idx_doc_customer (customer_id),
  KEY idx_doc_delete_after (delete_after, deleted_at),
  CONSTRAINT fk_doc_customer FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 7) Print jobs (state machine)
CREATE TABLE IF NOT EXISTS print_jobs (
  id               BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  job_code         VARCHAR(40) NOT NULL,       -- public id e.g. OPJ-20261021-0001
  customer_id      BIGINT UNSIGNED NULL,
  machine_id       BIGINT UNSIGNED NOT NULL,
  document_id      BIGINT UNSIGNED NOT NULL,
  pricing_id       BIGINT UNSIGNED NOT NULL,
  paper_size       ENUM('A4','A3') NOT NULL DEFAULT 'A4',
  print_mode       ENUM('bw','color') NOT NULL DEFAULT 'bw',
  copies           SMALLINT UNSIGNED NOT NULL DEFAULT 1,
  page_range       VARCHAR(200) NOT NULL DEFAULT 'all',
  pages_to_print   INT UNSIGNED NOT NULL DEFAULT 0,
  amount           DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  state            ENUM('created','uploaded','awaiting_payment','paid','confirmed',
                        'queued','printing','completed','failed','cancelled',
                        'needs_review') NOT NULL DEFAULT 'created',
  customer_confirmed_at DATETIME NULL,
  created_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_job_code (job_code),
  KEY idx_job_machine_state (machine_id, state),
  KEY idx_job_customer (customer_id, created_at),
  CONSTRAINT fk_job_customer FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL,
  CONSTRAINT fk_job_machine FOREIGN KEY (machine_id) REFERENCES machines(id),
  CONSTRAINT fk_job_document FOREIGN KEY (document_id) REFERENCES documents(id),
  CONSTRAINT fk_job_pricing FOREIGN KEY (pricing_id) REFERENCES pricing_versions(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 8) Print job events (audit trail of state changes)
CREATE TABLE IF NOT EXISTS print_job_events (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  job_id      BIGINT UNSIGNED NOT NULL,
  from_state  VARCHAR(32) NULL,
  to_state    VARCHAR(32) NOT NULL,
  note        VARCHAR(255) NULL,
  actor       VARCHAR(32) NOT NULL DEFAULT 'system', -- system|customer|admin|agent
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_evt_job (job_id, created_at),
  CONSTRAINT fk_evt_job FOREIGN KEY (job_id) REFERENCES print_jobs(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 9) Payments
CREATE TABLE IF NOT EXISTS payments (
  id               BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  job_id           BIGINT UNSIGNED NOT NULL,
  provider         ENUM('demo','razorpay','phonepe','manual') NOT NULL DEFAULT 'demo',
  provider_ref     VARCHAR(120) NULL,          -- external ref (txn id)
  amount           DECIMAL(10,2) NOT NULL,
  currency         CHAR(3) NOT NULL DEFAULT 'INR',
  status           ENUM('created','pending','paid','failed','refunded','cancelled') NOT NULL DEFAULT 'created',
  verification_method VARCHAR(32) NULL,        -- webhook|api|manual|demo
  created_at       DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  paid_at          DATETIME NULL,
  PRIMARY KEY (id),
  KEY idx_pay_job (job_id),
  KEY idx_pay_provider_ref (provider, provider_ref),
  CONSTRAINT fk_pay_job FOREIGN KEY (job_id) REFERENCES print_jobs(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 10) Feedback
CREATE TABLE IF NOT EXISTS feedback (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  job_id      BIGINT UNSIGNED NULL,
  customer_id BIGINT UNSIGNED NULL,
  rating      TINYINT UNSIGNED NOT NULL DEFAULT 0, -- 0-5
  comment     TEXT NULL,
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_fb_job (job_id),
  CONSTRAINT fk_fb_job FOREIGN KEY (job_id) REFERENCES print_jobs(id) ON DELETE SET NULL,
  CONSTRAINT fk_fb_customer FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 11) Community posts (ORANGE//CARE)
CREATE TABLE IF NOT EXISTS community_posts (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  customer_id BIGINT UNSIGNED NULL,
  body        TEXT NOT NULL,
  status      ENUM('pending','approved','rejected','hidden') NOT NULL DEFAULT 'pending',
  likes       INT UNSIGNED NOT NULL DEFAULT 0,
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  moderated_at DATETIME NULL,
  PRIMARY KEY (id),
  KEY idx_post_status (status, created_at),
  CONSTRAINT fk_post_customer FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 12) Moderation reports
CREATE TABLE IF NOT EXISTS moderation_reports (
  id           BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  post_id      BIGINT UNSIGNED NOT NULL,
  reporter_id  BIGINT UNSIGNED NULL,
  reason       VARCHAR(200) NOT NULL,
  status       ENUM('open','reviewed','dismissed') NOT NULL DEFAULT 'open',
  created_at   DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_rep_post (post_id),
  CONSTRAINT fk_rep_post FOREIGN KEY (post_id) REFERENCES community_posts(id) ON DELETE CASCADE,
  CONSTRAINT fk_rep_customer FOREIGN KEY (reporter_id) REFERENCES customers(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 13) Admin users
CREATE TABLE IF NOT EXISTS admin_users (
  id            BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  username      VARCHAR(50) NOT NULL,
  password_hash VARCHAR(255) NOT NULL,          -- password_hash()
  role          ENUM('admin','operator') NOT NULL DEFAULT 'admin',
  enabled       TINYINT(1) NOT NULL DEFAULT 1,
  last_login_at DATETIME NULL,
  created_at    DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  UNIQUE KEY uq_admin_username (username)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 14) Alerts
CREATE TABLE IF NOT EXISTS alerts (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  machine_id  BIGINT UNSIGNED NULL,
  severity    ENUM('info','warning','error','critical') NOT NULL DEFAULT 'info',
  code        VARCHAR(50) NOT NULL,
  message     VARCHAR(500) NOT NULL,
  resolved_at DATETIME NULL,
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_alert_open (resolved_at, created_at),
  CONSTRAINT fk_alert_machine FOREIGN KEY (machine_id) REFERENCES machines(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- 15) Audit logs
CREATE TABLE IF NOT EXISTS audit_logs (
  id          BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  actor_type  ENUM('customer','admin','machine','system') NOT NULL,
  actor_id    BIGINT UNSIGNED NULL,
  action      VARCHAR(64) NOT NULL,
  target_type VARCHAR(32) NULL,
  target_id   BIGINT UNSIGNED NULL,
  meta_json   JSON NULL,
  ip          VARCHAR(45) NULL,
  created_at  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  KEY idx_audit_actor (actor_type, actor_id, created_at),
  KEY idx_audit_action (action, created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ---------- Seed data ----------
-- Default admin: username=admin, password=admin123
-- Hash below is password_hash('admin123', PASSWORD_DEFAULT) — CHANGE after first login!
INSERT INTO admin_users (username, password_hash, role)
VALUES ('admin', '$2y$10$e0MYzXyjpJS7Pd0RVvHwHe1HlCS4bZ4Zc1sY3o4nDPQ0S2k7rM4b6', 'admin')
ON DUPLICATE KEY UPDATE username = username;

-- Default pricing v1 (BW only, color disabled)
INSERT INTO pricing_versions (version_label, bw_a4_per_page, bw_a3_per_page,
                              color_a4_per_page, color_a3_per_page, color_enabled, active)
VALUES ('2026-10-v1', 2.00, 4.00, 10.00, 20.00, 0, 1)
ON DUPLICATE KEY UPDATE version_label = version_label;

SET FOREIGN_KEY_CHECKS = 1;