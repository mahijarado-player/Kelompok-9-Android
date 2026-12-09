-- 05-analyze-before.sql: waktu aktual (padanan EXPLAIN ANALYZE di MariaDB). Catat r_rows & waktu.
ANALYZE FORMAT=JSON
SELECT p.nama_petani, l.nama_lahan, l.komoditas,
       ROUND(AVG(pk.nilai_kelembapan), 2) AS rata_kelembapan,
       COUNT(*) AS jumlah_pembacaan
FROM smart_farming_uji.pembacaan_kelembapan pk
JOIN smart_farming_uji.sensor_kelembapan sk ON pk.id_sensor_kelembapan = sk.id_sensor_kelembapan
JOIN smart_farming_uji.lahan l              ON sk.id_lahan = l.id_lahan
JOIN smart_farming_uji.petani p             ON l.id_petani = p.id_petani
WHERE pk.waktu_baca BETWEEN '2026-09-01 00:00:00' AND '2026-09-30 23:59:59'
GROUP BY p.nama_petani, l.nama_lahan, l.komoditas;
