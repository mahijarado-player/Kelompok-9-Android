-- 10-ukuran-indeks.sql: bahan catatan trade-off penyimpanan indeks.
SELECT table_name,
       ROUND(data_length/1024/1024, 2)  AS data_mb,
       ROUND(index_length/1024/1024, 2) AS index_mb
FROM information_schema.tables
WHERE table_schema = 'smart_farming_uji' AND table_name = 'pembacaan_kelembapan';
