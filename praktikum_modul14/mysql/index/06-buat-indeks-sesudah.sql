-- 06-buat-indeks-sesudah.sql -> kondisi SESUDAH optimisasi.
CREATE INDEX idx_pk_waktu
ON smart_farming_uji.pembacaan_kelembapan (id_sensor_kelembapan, waktu_baca);
ANALYZE TABLE smart_farming_uji.pembacaan_kelembapan;
