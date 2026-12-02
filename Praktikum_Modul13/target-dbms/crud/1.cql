@'
USE smart_farming;

-- Create
INSERT INTO pembacaan_kelembapan_by_lahan (id_lahan, waktu_baca, id_sensor_kelembapan, nilai_kelembapan)
VALUES (1, '2026-10-29 06:00:00', 1, 45.00);

-- Read
SELECT * FROM pembacaan_kelembapan_by_lahan WHERE id_lahan = 1;

-- Update (primary key harus lengkap)
UPDATE pembacaan_kelembapan_by_lahan SET nilai_kelembapan = 47.50
WHERE id_lahan = 1 AND waktu_baca = '2026-10-29 06:00:00' AND id_sensor_kelembapan = 1;

-- Delete
DELETE FROM pembacaan_kelembapan_by_lahan
WHERE id_lahan = 1 AND waktu_baca = '2026-10-29 06:00:00' AND id_sensor_kelembapan = 1;
'@ | Set-Content target-dbms\crud\crud.cql -Encoding ascii