-- ============================================================================
-- Migrasi Data dari MySQL (via View v_export_*) ke Apache Cassandra
-- Jalankan dengan: cqlsh -f target-db/02_migrasi_data.cql
-- ============================================================================

USE smart_farming;

-- 1. Migrasi Pembacaan Kelembapan
INSERT INTO pembacaan_kelembapan_by_lahan (id_lahan, waktu_baca, id_sensor_kelembapan, nilai_kelembapan) VALUES (1, '2026-10-28 13:00:00+0700', 1, 20.00);
INSERT INTO pembacaan_kelembapan_by_lahan (id_lahan, waktu_baca, id_sensor_kelembapan, nilai_kelembapan) VALUES (1, '2026-10-27 13:00:00+0700', 1, 85.30);
INSERT INTO pembacaan_kelembapan_by_lahan (id_lahan, waktu_baca, id_sensor_kelembapan, nilai_kelembapan) VALUES (1, '2026-10-26 13:00:00+0700', 1, 65.50);
INSERT INTO pembacaan_kelembapan_by_lahan (id_lahan, waktu_baca, id_sensor_kelembapan, nilai_kelembapan) VALUES (2, '2026-10-28 13:00:00+0700', 3, 64.10);
INSERT INTO pembacaan_kelembapan_by_lahan (id_lahan, waktu_baca, id_sensor_kelembapan, nilai_kelembapan) VALUES (2, '2026-10-27 13:00:00+0700', 3, 62.70);
INSERT INTO pembacaan_kelembapan_by_lahan (id_lahan, waktu_baca, id_sensor_kelembapan, nilai_kelembapan) VALUES (3, '2026-10-28 13:00:00+0700', 4, 41.90);

-- 2. Migrasi Data Cuaca
INSERT INTO data_cuaca_by_lahan (id_lahan, waktu_baca, id_sensor_cuaca, curah_hujan, kelembapan_udara, suhu) VALUES (1, '2026-10-28 13:00:00+0700', 1, 0.0, 62.0, 32.1);
INSERT INTO data_cuaca_by_lahan (id_lahan, waktu_baca, id_sensor_cuaca, curah_hujan, kelembapan_udara, suhu) VALUES (1, '2026-10-27 13:00:00+0700', 1, 5.4, 84.0, 26.8);
INSERT INTO data_cuaca_by_lahan (id_lahan, waktu_baca, id_sensor_cuaca, curah_hujan, kelembapan_udara, suhu) VALUES (1, '2026-10-26 13:00:00+0700', 1, 1.2, 81.0, 24.9);
INSERT INTO data_cuaca_by_lahan (id_lahan, waktu_baca, id_sensor_cuaca, curah_hujan, kelembapan_udara, suhu) VALUES (2, '2026-10-28 13:00:00+0700', 2, 8.6, 86.2, 26.2);
INSERT INTO data_cuaca_by_lahan (id_lahan, waktu_baca, id_sensor_cuaca, curah_hujan, kelembapan_udara, suhu) VALUES (3, '2026-10-28 13:00:00+0700', 3, 0.0, 59.0, 33.4);

-- 3. Migrasi Pembacaan Hama
INSERT INTO pembacaan_hama_by_lahan (id_lahan, waktu_baca, id_sensor_hama, id_hama, nama_hama, tingkat_deteksi) VALUES (1, '2026-10-28 13:00:00+0700', 1, 1, 'Kutu Kebul (Bemisia tabaci)', 'Rendah');
INSERT INTO pembacaan_hama_by_lahan (id_lahan, waktu_baca, id_sensor_hama, id_hama, nama_hama, tingkat_deteksi) VALUES (1, '2026-10-27 13:00:00+0700', 1, 1, 'Kutu Kebul (Bemisia tabaci)', 'Sedang');
INSERT INTO pembacaan_hama_by_lahan (id_lahan, waktu_baca, id_sensor_hama, id_hama, nama_hama, tingkat_deteksi) VALUES (2, '2026-10-28 13:00:00+0700', 2, 2, 'Ulat Grayak (Spodoptera litura)', 'Tinggi');
INSERT INTO pembacaan_hama_by_lahan (id_lahan, waktu_baca, id_sensor_hama, id_hama, nama_hama, tingkat_deteksi) VALUES (2, '2026-10-27 13:00:00+0700', 2, 2, 'Ulat Grayak (Spodoptera litura)', 'Sedang');
INSERT INTO pembacaan_hama_by_lahan (id_lahan, waktu_baca, id_sensor_hama, id_hama, nama_hama, tingkat_deteksi) VALUES (2, '2026-10-26 13:00:00+0700', 3, 3, 'Wereng Batang Cokelat', 'Rendah');
INSERT INTO pembacaan_hama_by_lahan (id_lahan, waktu_baca, id_sensor_hama, id_hama, nama_hama, tingkat_deteksi) VALUES (3, '2026-10-28 13:00:00+0700', 4, 1, 'Kutu Kebul (Bemisia tabaci)', 'Rendah');

-- ============================================================================
-- Alternatif: Impor langsung dari file CSV di cqlsh (jalankan dari root repo)
-- ============================================================================
-- COPY pembacaan_kelembapan_by_lahan (id_lahan, waktu_baca, id_sensor_kelembapan, nilai_kelembapan)
--   FROM 'target-db/data_migrasi/pembacaan_kelembapan_by_lahan.csv' WITH HEADER = TRUE;
--
-- COPY data_cuaca_by_lahan (id_lahan, waktu_baca, id_sensor_cuaca, curah_hujan, kelembapan_udara, suhu)
--   FROM 'target-db/data_migrasi/data_cuaca_by_lahan.csv' WITH HEADER = TRUE;
--
-- COPY pembacaan_hama_by_lahan (id_lahan, waktu_baca, id_sensor_hama, id_hama, nama_hama, tingkat_deteksi)
--   FROM 'target-db/data_migrasi/pembacaan_hama_by_lahan.csv' WITH HEADER = TRUE;
