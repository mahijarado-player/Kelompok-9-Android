@'
USE smart_farming;

-- Workload utama: riwayat satu lahan pada rentang waktu
SELECT * FROM pembacaan_kelembapan_by_lahan
WHERE id_lahan = 1
  AND waktu_baca >= '2026-10-26 00:00:00' AND waktu_baca < '2026-10-28 00:00:00';

-- Data terbaru satu lahan
SELECT * FROM pembacaan_kelembapan_by_lahan WHERE id_lahan = 1 LIMIT 1;

-- Bukti trade-off: ditolak karena tanpa partition key (butuh ALLOW FILTERING)
SELECT * FROM pembacaan_kelembapan_by_lahan WHERE nilai_kelembapan < 30;
'@ | Set-Content target-dbms\workload-query\workload.cql -Encoding ascii