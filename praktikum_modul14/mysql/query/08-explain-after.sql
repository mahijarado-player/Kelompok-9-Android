-- 08-explain-after.sql: screenshot hasilnya ke evidence/explain-after/
EXPLAIN
SELECT p.nama_petani, l.nama_lahan, l.komoditas,
       ROUND(AVG(pk.nilai_kelembapan), 2) AS rata_kelembapan,
       COUNT(*) AS jumlah_pembacaan
FROM smart_farming_uji.sensor_kelembapan sk
JOIN smart_farming_uji.lahan l                 ON sk.id_lahan = l.id_lahan
JOIN smart_farming_uji.petani p                ON l.id_petani = p.id_petani
JOIN smart_farming_uji.pembacaan_kelembapan pk ON pk.id_sensor_kelembapan = sk.id_sensor_kelembapan
WHERE pk.waktu_baca >= '2026-09-01 00:00:00'
  AND pk.waktu_baca <  '2026-10-01 00:00:00'
GROUP BY p.nama_petani, l.nama_lahan, l.komoditas;
