-- 01-setup-data-uji.sql
-- Server: MariaDB 10.11 (XAMPP/phpMyAdmin). Cara: tab Import di level SERVER.
-- Membuat database salinan smart_farming_uji. Database asli tidak diubah.
DROP DATABASE IF EXISTS smart_farming_uji;
CREATE DATABASE smart_farming_uji CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;

CREATE TABLE smart_farming_uji.petani               LIKE smart_farming.petani;
CREATE TABLE smart_farming_uji.lahan                LIKE smart_farming.lahan;
CREATE TABLE smart_farming_uji.sensor_kelembapan    LIKE smart_farming.sensor_kelembapan;
CREATE TABLE smart_farming_uji.pembacaan_kelembapan LIKE smart_farming.pembacaan_kelembapan;
CREATE TABLE smart_farming_uji.rekap_lahan          LIKE smart_farming.rekap_lahan;

INSERT INTO smart_farming_uji.petani               SELECT * FROM smart_farming.petani;
INSERT INTO smart_farming_uji.lahan                SELECT * FROM smart_farming.lahan;
INSERT INTO smart_farming_uji.sensor_kelembapan    SELECT * FROM smart_farming.sensor_kelembapan;
INSERT INTO smart_farming_uji.pembacaan_kelembapan SELECT * FROM smart_farming.pembacaan_kelembapan;
INSERT INTO smart_farming_uji.rekap_lahan          SELECT * FROM smart_farming.rekap_lahan;

-- 200.000 data uji (engine SEQUENCE bawaan MariaDB), Agu-Okt 2026, sensor 1-3
INSERT INTO smart_farming_uji.pembacaan_kelembapan
       (id_sensor_kelembapan, nilai_kelembapan, waktu_baca)
SELECT 1 + (seq % 3),
       20 + (seq % 61),
       DATE_ADD('2026-08-01 00:00:00', INTERVAL (seq % 129600) MINUTE)
FROM seq_1_to_200000;

-- Cek: harus 200005
SELECT COUNT(*) AS total_baris FROM smart_farming_uji.pembacaan_kelembapan;
