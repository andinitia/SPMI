-- SQA: Smart Quality Assurance (SQA) - Database Schema
-- Repository: andinitia/SPMI
-- Created: 2026-07-09
-- Engine: InnoDB, Charset: utf8mb4

-- NOTE:
-- 1) Sesuaikan nama database saat meng-import: e.g. CREATE DATABASE sqa CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
-- 2) Ganti password hash pada bagian INSERT user admin dengan hasil dari password_hash PHP (bcrypt) atau gunakan script seed di aplikasi.

-- ==========================================
-- Table: roles
-- ==========================================
CREATE TABLE IF NOT EXISTS roles (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  name VARCHAR(50) NOT NULL UNIQUE,
  description VARCHAR(255) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================
-- Table: users
-- ==========================================
CREATE TABLE IF NOT EXISTS users (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  role_id INT UNSIGNED NOT NULL,
  username VARCHAR(100) NOT NULL UNIQUE,
  email VARCHAR(150) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  full_name VARCHAR(150) DEFAULT NULL,
  phone VARCHAR(30) DEFAULT NULL,
  fakultas_id INT UNSIGNED DEFAULT NULL,
  prodi_id INT UNSIGNED DEFAULT NULL,
  is_active TINYINT(1) NOT NULL DEFAULT 1,
  last_login TIMESTAMP NULL DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================
-- Table: fakultas
-- ==========================================
CREATE TABLE IF NOT EXISTS fakultas (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  kode VARCHAR(20) NOT NULL UNIQUE,
  nama VARCHAR(191) NOT NULL,
  keterangan TEXT DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================
-- Table: prodi
-- ==========================================
CREATE TABLE IF NOT EXISTS prodi (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  fakultas_id INT UNSIGNED NOT NULL,
  kode VARCHAR(50) NOT NULL UNIQUE,
  nama VARCHAR(191) NOT NULL,
  akreditasi VARCHAR(10) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  FOREIGN KEY (fakultas_id) REFERENCES fakultas(id) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================
-- Table: dosen
-- ==========================================
CREATE TABLE IF NOT EXISTS dosen (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nidn VARCHAR(50) DEFAULT NULL,
  nama VARCHAR(191) NOT NULL,
  gelar VARCHAR(50) DEFAULT NULL,
  prodi_id INT UNSIGNED DEFAULT NULL,
  email VARCHAR(150) DEFAULT NULL,
  telp VARCHAR(30) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  FOREIGN KEY (prodi_id) REFERENCES prodi(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================
-- Table: mahasiswa
-- ==========================================
CREATE TABLE IF NOT EXISTS mahasiswa (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  nim VARCHAR(50) NOT NULL UNIQUE,
  nama VARCHAR(191) NOT NULL,
  angkatan YEAR DEFAULT NULL,
  prodi_id INT UNSIGNED DEFAULT NULL,
  email VARCHAR(150) DEFAULT NULL,
  telp VARCHAR(30) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  FOREIGN KEY (prodi_id) REFERENCES prodi(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================
-- Table: standar_spmi
-- ==========================================
CREATE TABLE IF NOT EXISTS standar_spmi (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  kode VARCHAR(50) NOT NULL UNIQUE,
  nama VARCHAR(255) NOT NULL,
  deskripsi TEXT DEFAULT NULL,
  bobot DECIMAL(5,2) DEFAULT 0.00,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================
-- Table: indikator_mutu
-- ==========================================
CREATE TABLE IF NOT EXISTS indikator_mutu (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  standar_id INT UNSIGNED NOT NULL,
  kode VARCHAR(80) NOT NULL,
  nama VARCHAR(255) NOT NULL,
  target DECIMAL(8,2) DEFAULT NULL,
  satuan VARCHAR(50) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  FOREIGN KEY (standar_id) REFERENCES standar_spmi(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================
-- Table: dokumen
-- ==========================================
CREATE TABLE IF NOT EXISTS dokumen (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  prodi_id INT UNSIGNED DEFAULT NULL,
  standar_id INT UNSIGNED DEFAULT NULL,
  judul VARCHAR(255) NOT NULL,
  deskripsi TEXT DEFAULT NULL,
  tahun YEAR DEFAULT NULL,
  file_path VARCHAR(255) DEFAULT NULL,
  uploaded_by INT UNSIGNED DEFAULT NULL,
  status ENUM('draft','submitted','validated','rejected') NOT NULL DEFAULT 'draft',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  FOREIGN KEY (prodi_id) REFERENCES prodi(id) ON DELETE SET NULL ON UPDATE CASCADE,
  FOREIGN KEY (standar_id) REFERENCES standar_spmi(id) ON DELETE SET NULL ON UPDATE CASCADE,
  FOREIGN KEY (uploaded_by) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================
-- Table: evidence
-- ==========================================
CREATE TABLE IF NOT EXISTS evidence (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  dokumen_id INT UNSIGNED NOT NULL,
  filename VARCHAR(255) NOT NULL,
  file_type VARCHAR(50) DEFAULT NULL,
  file_size INT UNSIGNED DEFAULT 0,
  path VARCHAR(255) NOT NULL,
  uploaded_by INT UNSIGNED NOT NULL,
  uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  validation_status ENUM('valid','invalid','needs_revision','pending') NOT NULL DEFAULT 'pending',
  validation_note TEXT DEFAULT NULL,
  validated_by INT UNSIGNED DEFAULT NULL,
  validated_at TIMESTAMP NULL DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  FOREIGN KEY (dokumen_id) REFERENCES dokumen(id) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (uploaded_by) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE,
  FOREIGN KEY (validated_by) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE,
  INDEX (validation_status)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================
-- Table: warning
-- ==========================================
CREATE TABLE IF NOT EXISTS warning (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  prodi_id INT UNSIGNED DEFAULT NULL,
  indikator_id INT UNSIGNED DEFAULT NULL,
  level ENUM('green','yellow','red') NOT NULL DEFAULT 'green',
  message VARCHAR(500) NOT NULL,
  metadata JSON DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  resolved_at TIMESTAMP NULL DEFAULT NULL,
  created_by INT UNSIGNED DEFAULT NULL,
  PRIMARY KEY (id),
  FOREIGN KEY (prodi_id) REFERENCES prodi(id) ON DELETE SET NULL ON UPDATE CASCADE,
  FOREIGN KEY (indikator_id) REFERENCES indikator_mutu(id) ON DELETE SET NULL ON UPDATE CASCADE,
  FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================
-- Table: recommendation
-- ==========================================
CREATE TABLE IF NOT EXISTS recommendation (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  warning_id INT UNSIGNED NOT NULL,
  title VARCHAR(255) NOT NULL,
  description TEXT DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  created_by INT UNSIGNED DEFAULT NULL,
  PRIMARY KEY (id),
  FOREIGN KEY (warning_id) REFERENCES warning(id) ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================
-- Table: audit_log
-- ==========================================
CREATE TABLE IF NOT EXISTS audit_log (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id INT UNSIGNED DEFAULT NULL,
  ip_address VARCHAR(45) DEFAULT NULL,
  user_agent VARCHAR(512) DEFAULT NULL,
  activity VARCHAR(255) NOT NULL,
  detail TEXT DEFAULT NULL,
  status VARCHAR(50) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL ON UPDATE CASCADE,
  INDEX (user_id),
  INDEX (created_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================
-- Table: notifications
-- ==========================================
CREATE TABLE IF NOT EXISTS notifications (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT,
  user_id INT UNSIGNED DEFAULT NULL,
  title VARCHAR(255) NOT NULL,
  message TEXT DEFAULT NULL,
  is_read TINYINT(1) DEFAULT 0,
  link VARCHAR(255) DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (id),
  FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================
-- Table: setting
-- ==========================================
CREATE TABLE IF NOT EXISTS setting (
  id INT UNSIGNED NOT NULL AUTO_INCREMENT,
  `key` VARCHAR(191) NOT NULL UNIQUE,
  `value` TEXT DEFAULT NULL,
  description TEXT DEFAULT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ==========================================
-- Sample seed data (roles + admin user placeholder)
-- IMPORTANT: Ganti password dengan hash yang valid melalui PHP password_hash()
-- Contoh di PHP: password_hash('StrongAdminPassword123', PASSWORD_BCRYPT)

INSERT IGNORE INTO roles (id, name, description) VALUES
(1, 'Administrator', 'Full access'),
(2, 'LPM', 'Lembaga Penjaminan Mutu'),
(3, 'Ketua Prodi', 'Ketua Program Studi'),
(4, 'Operator', 'Operator / Staff'),
(5, 'Rektor', 'Pimpinan Rektor');

-- contoh user (username: admin)
INSERT IGNORE INTO users (id, role_id, username, email, password, full_name, is_active) VALUES
(1, 1, 'admin', 'admin@example.com', '$2y$10$REPLACE_WITH_BCRYPT_HASH', 'Administrator SQA', 1);

-- Indexes for performance
CREATE INDEX idx_users_prodi ON users (prodi_id);
CREATE INDEX idx_dosen_prodi ON dosen (prodi_id);
CREATE INDEX idx_mahasiswa_prodi ON mahasiswa (prodi_id);
CREATE INDEX idx_dokumen_status ON dokumen (status);
CREATE INDEX idx_evidence_status ON evidence (validation_status);

-- End of schema
