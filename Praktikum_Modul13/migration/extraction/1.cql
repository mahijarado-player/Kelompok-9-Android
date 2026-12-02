@'
-- Ekstraksi data sensor dari MySQL (database smart_farming)
-- View menambahkan id_lahan lewat JOIN ke tabel sensor (denormalisasi)

CREATE VIEW v_export_kelembapan AS
SELECT s.id_lahan, p.waktu_baca, p.id_sensor_kelembapan, p.nilai_kelembapan
FROM pembacaan_kelembapan p
JOIN sensor_kelembapan s ON s.id_sensor_kelembapan = p.id_sensor_kelembapan;

CREATE VIEW v_export_cuaca AS
SELECT s.id_lahan, d.waktu_baca, d.id_sensor_cuaca,
       d.suhu, d.kelembapan_udara, d.curah_hujan
FROM data_cuaca d
JOIN sensor_cuaca s ON s.id_sensor_cuaca = d.id_sensor_cuaca;

CREATE VIEW v_export_hama AS
SELECT s.id_lahan, p.waktu_baca, p.id_sensor_hama, p.tingkat_deteksi
FROM pembacaan_hama p
JOIN sensor_hama s ON s.id_sensor_hama = p.id_sensor_hama;

-- Jumlah data sumber
SELECT COUNT(*) FROM v_export_kelembapan;  -- 5
SELECT COUNT(*) FROM v_export_cuaca;       -- 3
SELECT COUNT(*) FROM v_export_hama;        -- 2
'@ | Set-Content migration\extraction\extract_views.sql -Encoding ascii