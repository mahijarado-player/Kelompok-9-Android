-- Unjuk kerja CRUD. Jalankan satu per satu untuk screenshot.
-- Data uji memakai id sensor 99 agar tidak menimpa data migrasi.
USE smart_farming;

-- ===== KELEMBAPAN =====
-- 1. SELECT dengan filter
SELECT * FROM pembacaan_kelembapan_by_lahan
WHERE id_lahan = 1 AND waktu_baca >= '2020-01-01'
LIMIT 5;

-- 2. INSERT
INSERT INTO pembacaan_kelembapan_by_lahan
  (id_lahan, waktu_baca, id_sensor_kelembapan, nilai_kelembapan)
VALUES (1, '2026-12-16 08:00:00+0700', 99, 45.5);
SELECT * FROM pembacaan_kelembapan_by_lahan WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_kelembapan = 99;

-- 3. UPDATE
UPDATE pembacaan_kelembapan_by_lahan SET nilai_kelembapan = 62.0
WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_kelembapan = 99
IF EXISTS;
SELECT * FROM pembacaan_kelembapan_by_lahan WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_kelembapan = 99;

-- 4. DELETE
DELETE FROM pembacaan_kelembapan_by_lahan
WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_kelembapan = 99;
SELECT * FROM pembacaan_kelembapan_by_lahan WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_kelembapan = 99;

-- ===== CUACA =====
-- 1. SELECT dengan filter
SELECT * FROM data_cuaca_by_lahan
WHERE id_lahan = 1 AND waktu_baca >= '2020-01-01'
LIMIT 5;

-- 2. INSERT
INSERT INTO data_cuaca_by_lahan
  (id_lahan, waktu_baca, id_sensor_cuaca, curah_hujan, kelembapan_udara, suhu)
VALUES (1, '2026-12-16 08:00:00+0700', 99, 0.0, 70.0, 30.5);
SELECT * FROM data_cuaca_by_lahan WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_cuaca = 99;

-- 3. UPDATE
UPDATE data_cuaca_by_lahan SET curah_hujan = 12.5, kelembapan_udara = 85.0, suhu = 26.0
WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_cuaca = 99
IF EXISTS;
SELECT * FROM data_cuaca_by_lahan WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_cuaca = 99;

-- 4. DELETE
DELETE FROM data_cuaca_by_lahan
WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_cuaca = 99;
SELECT * FROM data_cuaca_by_lahan WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_cuaca = 99;

-- ===== HAMA =====
-- 1. SELECT dengan filter
SELECT * FROM pembacaan_hama_by_lahan
WHERE id_lahan = 2 AND waktu_baca >= '2020-01-01'
LIMIT 5;

-- 2. INSERT
INSERT INTO pembacaan_hama_by_lahan
  (id_lahan, waktu_baca, id_sensor_hama, id_hama, nama_hama, tingkat_deteksi)
VALUES (1, '2026-12-16 08:00:00+0700', 99, 1, 'Kutu Kebul (Bemisia tabaci)', 'Rendah');
SELECT * FROM pembacaan_hama_by_lahan WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_hama = 99;

-- 3. UPDATE
UPDATE pembacaan_hama_by_lahan SET tingkat_deteksi = 'Tinggi'
WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_hama = 99
IF EXISTS;
SELECT * FROM pembacaan_hama_by_lahan WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_hama = 99;

-- 4. DELETE
DELETE FROM pembacaan_hama_by_lahan
WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_hama = 99;
SELECT * FROM pembacaan_hama_by_lahan WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_hama = 99;
