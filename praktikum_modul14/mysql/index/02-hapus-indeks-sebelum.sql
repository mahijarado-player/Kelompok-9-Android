-- 02-hapus-indeks-sebelum.sql  -> pilih database smart_farming_uji, lalu Go.
-- Kondisi SEBELUM optimisasi: indeks idx_pk_waktu dihapus (hanya di salinan).
ALTER TABLE smart_farming_uji.pembacaan_kelembapan DROP INDEX idx_pk_waktu;
ANALYZE TABLE smart_farming_uji.pembacaan_kelembapan;
