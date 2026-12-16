-- ============================================================================
-- Ekstraksi Data Migrasi Melalui View Denormalisasi (v_export_*)
-- ============================================================================

USE smart_farming;

SELECT * FROM v_export_kelembapan ORDER BY id_lahan, waktu_baca DESC;
SELECT * FROM v_export_cuaca ORDER BY id_lahan, waktu_baca DESC;
SELECT * FROM v_export_hama ORDER BY id_lahan, waktu_baca DESC;
