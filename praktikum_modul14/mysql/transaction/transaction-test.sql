-- transaction-test.sql  (Aktivitas 4) - hanya memakai database salinan smart_farming_uji.
-- SARAN: jalankan di terminal MariaDB (XAMPP Shell: mysql -u root) agar setiap SELECT
-- tampil berurutan. Di phpMyAdmin, jalankan SATU skenario per eksekusi (START ... COMMIT/ROLLBACK
-- dalam satu kiriman) dan taruh SELECT bukti di bagian akhir.
USE smart_farming_uji;

SHOW TABLE STATUS WHERE Name IN ('lahan', 'rekap_lahan');   -- Engine harus InnoDB
SELECT * FROM lahan;

-- ===== SKENARIO 1: UPDATE + COMMIT =====
START TRANSACTION;
UPDATE lahan SET luas_m2 = 5500.00 WHERE id_lahan = 1;
SELECT id_lahan, nama_lahan, luas_m2 FROM lahan WHERE id_lahan = 1;  -- 5500
COMMIT;
SELECT id_lahan, nama_lahan, luas_m2 FROM lahan WHERE id_lahan = 1;  -- tetap 5500

-- ===== SKENARIO 2: UPDATE + ROLLBACK =====
START TRANSACTION;
UPDATE lahan SET luas_m2 = 0.00 WHERE id_lahan = 1;
SELECT id_lahan, nama_lahan, luas_m2 FROM lahan WHERE id_lahan = 1;  -- 0
ROLLBACK;
SELECT id_lahan, nama_lahan, luas_m2 FROM lahan WHERE id_lahan = 1;  -- kembali 5500

-- ===== SKENARIO 3: beberapa operasi + COMMIT =====
START TRANSACTION;
UPDATE lahan       SET id_petani = 2 WHERE id_lahan = 2;
UPDATE rekap_lahan SET nama_petani = 'Rahayu Lestari' WHERE id_lahan = 2;
COMMIT;
SELECT l.id_lahan, l.id_petani, r.nama_petani
FROM lahan l JOIN rekap_lahan r ON r.id_lahan = l.id_lahan WHERE l.id_lahan = 2;

-- ===== SKENARIO 4: kesalahan sebelum COMMIT =====
START TRANSACTION;
UPDATE lahan       SET id_petani = 1 WHERE id_lahan = 3;
UPDATE rekap_lahan SET nama_petani = 'Slamet Riyadi' WHERE id_lahan = 3;
INSERT INTO lahan (id_lahan, id_petani, nama_lahan, lokasi, luas_m2, komoditas)
VALUES (1, 1, 'Lahan Duplikat', 'Madiun, Jawa Timur', 1000.00, 'Padi');  -- ERROR 1062 (sengaja)
ROLLBACK;   -- batalkan seluruh transaksi
SELECT l.id_lahan, l.id_petani, r.nama_petani
FROM lahan l JOIN rekap_lahan r ON r.id_lahan = l.id_lahan WHERE l.id_lahan = 3;  -- tetap petani 2
