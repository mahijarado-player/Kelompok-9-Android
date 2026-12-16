-- ============================================================================
-- DDL Basis Data Relasional Smart Farming (MySQL / MariaDB 10.4.32 - InnoDB)
-- Kelompok 9 Android — Studi Kasus: Sistem Pemantauan Lahan Pertanian IoT
-- Mencakup 6 Proses Bisnis Utama (P1 - P6) & View Ekspor Migrasi
-- ============================================================================
DROP DATABASE IF EXISTS smart_farming;

CREATE DATABASE smart_farming
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE smart_farming;

-- [P1] 1. Tabel Master Petani
CREATE TABLE IF NOT EXISTS petani (
    id_petani INT AUTO_INCREMENT PRIMARY KEY,
    nama_petani VARCHAR(100) NOT NULL,
    no_hp VARCHAR(20) NOT NULL,
    alamat VARCHAR(200) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

-- [P1] 2. Tabel Master Lahan
CREATE TABLE IF NOT EXISTS lahan (
    id_lahan INT AUTO_INCREMENT PRIMARY KEY,
    id_petani INT NOT NULL,
    nama_lahan VARCHAR(100) NOT NULL,
    lokasi VARCHAR(150) NOT NULL,
    luas_hektar DECIMAL(6,2) NOT NULL,
    jenis_tanaman VARCHAR(80) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_lahan_petani
        FOREIGN KEY (id_petani) REFERENCES petani(id_petani)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- [P2] 3. Tabel Master Sensor Kelembapan Tanah
CREATE TABLE IF NOT EXISTS sensor_kelembapan (
    id_sensor_kelembapan INT AUTO_INCREMENT PRIMARY KEY,
    id_lahan INT NOT NULL,
    kode_perangkat VARCHAR(50) NOT NULL UNIQUE,
    status ENUM('Aktif', 'Nonaktif', 'Perawatan') NOT NULL DEFAULT 'Aktif',
    tanggal_pasang DATE NOT NULL,
    CONSTRAINT fk_sensor_kelembapan_lahan
        FOREIGN KEY (id_lahan) REFERENCES lahan(id_lahan)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- [P2] 4. Tabel Master Sensor Cuaca
CREATE TABLE IF NOT EXISTS sensor_cuaca (
    id_sensor_cuaca INT AUTO_INCREMENT PRIMARY KEY,
    id_lahan INT NOT NULL,
    kode_perangkat VARCHAR(50) NOT NULL UNIQUE,
    status ENUM('Aktif', 'Nonaktif', 'Perawatan') NOT NULL DEFAULT 'Aktif',
    tanggal_pasang DATE NOT NULL,
    CONSTRAINT fk_sensor_cuaca_lahan
        FOREIGN KEY (id_lahan) REFERENCES lahan(id_lahan)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- [P2] 5. Tabel Master Sensor Hama
CREATE TABLE IF NOT EXISTS sensor_hama (
    id_sensor_hama INT AUTO_INCREMENT PRIMARY KEY,
    id_lahan INT NOT NULL,
    kode_perangkat VARCHAR(50) NOT NULL UNIQUE,
    status ENUM('Aktif', 'Nonaktif', 'Perawatan') NOT NULL DEFAULT 'Aktif',
    tanggal_pasang DATE NOT NULL,
    CONSTRAINT fk_sensor_hama_lahan
        FOREIGN KEY (id_lahan) REFERENCES lahan(id_lahan)
        ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- [P4] 6. Tabel Master Hama
CREATE TABLE IF NOT EXISTS hama (
    id_hama INT AUTO_INCREMENT PRIMARY KEY,
    nama_hama VARCHAR(100) NOT NULL,
    kategori VARCHAR(60) NOT NULL,
    gejala_serangan TEXT NOT NULL,
    penanganan_rekomendasi TEXT NOT NULL
) ENGINE=InnoDB;

-- [P3] 7. Tabel Pembacaan Kelembapan (Sumber Migrasi ke Cassandra)
CREATE TABLE IF NOT EXISTS pembacaan_kelembapan (
    id_pembacaan BIGINT AUTO_INCREMENT PRIMARY KEY,
    id_sensor_kelembapan INT NOT NULL,
    waktu_baca DATETIME NOT NULL,
    nilai_kelembapan DECIMAL(5,2) NOT NULL,
    CONSTRAINT fk_pembacaan_kelembapan_sensor
        FOREIGN KEY (id_sensor_kelembapan) REFERENCES sensor_kelembapan(id_sensor_kelembapan)
        ON UPDATE CASCADE ON DELETE CASCADE,
    INDEX idx_kelembapan_sensor_waktu (id_sensor_kelembapan, waktu_baca)
) ENGINE=InnoDB;

-- [P3] 8. Tabel Data Cuaca (Sumber Migrasi ke Cassandra)
CREATE TABLE IF NOT EXISTS data_cuaca (
    id_cuaca BIGINT AUTO_INCREMENT PRIMARY KEY,
    id_sensor_cuaca INT NOT NULL,
    waktu_baca DATETIME NOT NULL,
    curah_hujan DECIMAL(6,2) NOT NULL,
    kelembapan_udara DECIMAL(5,2) NOT NULL,
    suhu DECIMAL(5,2) NOT NULL,
    CONSTRAINT fk_data_cuaca_sensor
        FOREIGN KEY (id_sensor_cuaca) REFERENCES sensor_cuaca(id_sensor_cuaca)
        ON UPDATE CASCADE ON DELETE CASCADE,
    INDEX idx_cuaca_sensor_waktu (id_sensor_cuaca, waktu_baca)
) ENGINE=InnoDB;

-- [P4] 9. Tabel Pembacaan Hama (Sumber Migrasi ke Cassandra)
CREATE TABLE IF NOT EXISTS pembacaan_hama (
    id_deteksi BIGINT AUTO_INCREMENT PRIMARY KEY,
    id_sensor_hama INT NOT NULL,
    id_hama INT NOT NULL,
    waktu_baca DATETIME NOT NULL,
    tingkat_deteksi ENUM('Rendah', 'Sedang', 'Tinggi') NOT NULL,
    CONSTRAINT fk_pembacaan_hama_sensor
        FOREIGN KEY (id_sensor_hama) REFERENCES sensor_hama(id_sensor_hama)
        ON UPDATE CASCADE ON DELETE CASCADE,
    CONSTRAINT fk_pembacaan_hama_master
        FOREIGN KEY (id_hama) REFERENCES hama(id_hama)
        ON UPDATE CASCADE ON DELETE RESTRICT,
    INDEX idx_hama_sensor_waktu (id_sensor_hama, waktu_baca)
) ENGINE=InnoDB;

-- [P5] 10. Tabel Notifikasi Kelembapan
CREATE TABLE IF NOT EXISTS notifikasi_kelembapan (
    id_notif_kelembapan BIGINT AUTO_INCREMENT PRIMARY KEY,
    id_pembacaan BIGINT NOT NULL,
    pesan VARCHAR(255) NOT NULL,
    status_baca ENUM('Belum Dibaca', 'Sudah Dibaca') NOT NULL DEFAULT 'Belum Dibaca',
    waktu_kirim DATETIME NOT NULL,
    CONSTRAINT fk_notif_kelembapan
        FOREIGN KEY (id_pembacaan) REFERENCES pembacaan_kelembapan(id_pembacaan)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- [P5] 11. Tabel Notifikasi Cuaca
CREATE TABLE IF NOT EXISTS notifikasi_cuaca (
    id_notif_cuaca BIGINT AUTO_INCREMENT PRIMARY KEY,
    id_cuaca BIGINT NOT NULL,
    pesan VARCHAR(255) NOT NULL,
    status_baca ENUM('Belum Dibaca', 'Sudah Dibaca') NOT NULL DEFAULT 'Belum Dibaca',
    waktu_kirim DATETIME NOT NULL,
    CONSTRAINT fk_notif_cuaca
        FOREIGN KEY (id_cuaca) REFERENCES data_cuaca(id_cuaca)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- [P5] 12. Tabel Notifikasi Hama
CREATE TABLE IF NOT EXISTS notifikasi_hama (
    id_notif_hama BIGINT AUTO_INCREMENT PRIMARY KEY,
    id_deteksi BIGINT NOT NULL,
    pesan VARCHAR(255) NOT NULL,
    status_baca ENUM('Belum Dibaca', 'Sudah Dibaca') NOT NULL DEFAULT 'Belum Dibaca',
    waktu_kirim DATETIME NOT NULL,
    CONSTRAINT fk_notif_hama
        FOREIGN KEY (id_deteksi) REFERENCES pembacaan_hama(id_deteksi)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- [P6] 13. Tabel Rekap dan Pelaporan per Lahan
CREATE TABLE IF NOT EXISTS rekap_lahan (
    id_rekap INT AUTO_INCREMENT PRIMARY KEY,
    id_lahan INT NOT NULL,
    periode_tanggal DATE NOT NULL,
    rata_rata_kelembapan DECIMAL(5,2) NOT NULL,
    rata_rata_suhu DECIMAL(5,2) NOT NULL,
    total_notifikasi INT NOT NULL DEFAULT 0,
    CONSTRAINT fk_rekap_lahan
        FOREIGN KEY (id_lahan) REFERENCES lahan(id_lahan)
        ON UPDATE CASCADE ON DELETE CASCADE
) ENGINE=InnoDB;

-- ============================================================================
-- VIEW EKSPOR MIGRASI KE APACHE CASSANDRA (Denormalisasi id_lahan)
-- ============================================================================

CREATE OR REPLACE VIEW v_export_kelembapan AS
SELECT
    s.id_lahan,
    CONCAT(DATE_FORMAT(p.waktu_baca, '%Y-%m-%d %H:%i:%s'), '+0700') AS waktu_baca,
    p.id_sensor_kelembapan,
    p.nilai_kelembapan
FROM pembacaan_kelembapan p
JOIN sensor_kelembapan s
    ON p.id_sensor_kelembapan = s.id_sensor_kelembapan;

CREATE OR REPLACE VIEW v_export_cuaca AS
SELECT
    s.id_lahan,
    CONCAT(DATE_FORMAT(c.waktu_baca, '%Y-%m-%d %H:%i:%s'), '+0700') AS waktu_baca,
    c.id_sensor_cuaca,
    c.curah_hujan,
    c.kelembapan_udara,
    c.suhu
FROM data_cuaca c
JOIN sensor_cuaca s
    ON c.id_sensor_cuaca = s.id_sensor_cuaca;

CREATE OR REPLACE VIEW v_export_hama AS
SELECT
    s.id_lahan,
    CONCAT(DATE_FORMAT(h.waktu_baca, '%Y-%m-%d %H:%i:%s'), '+0700') AS waktu_baca,
    h.id_sensor_hama,
    h.id_hama,
    m.nama_hama,
    h.tingkat_deteksi
FROM pembacaan_hama h
JOIN sensor_hama s
    ON h.id_sensor_hama = s.id_sensor_hama
JOIN hama m
    ON h.id_hama = m.id_hama;
