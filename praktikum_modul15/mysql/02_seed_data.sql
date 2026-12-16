-- ============================================================================
-- Data Uji Basis Data Smart Farming (MySQL / MariaDB)
-- ID sensor menggunakan 1..4 agar ID 99 bebas dipakai saat uji CRUD Cassandra.
-- ============================================================================

USE smart_farming;

-- 1. Data Master Petani
INSERT INTO petani (id_petani, nama_petani, no_hp, alamat) VALUES
    (1, 'Budi Santoso', '081234567801', 'Desa Sumberbrantas, Kota Batu'),
    (2, 'Siti Aminah', '081234567802', 'Desa Pujon Kidul, Kab. Malang'),
    (3, 'Ahmad Fauzi', '081234567803', 'Desa Nglegok, Kab. Blitar');

-- 2. Data Master Lahan
INSERT INTO lahan (id_lahan, id_petani, nama_lahan, lokasi, luas_hektar, jenis_tanaman) VALUES
    (1, 1, 'Lahan Hortikultura A', 'Kota Batu, Jawa Timur', 1.50, 'Cabai Merah'),
    (2, 2, 'Lahan Sayuran B', 'Pujon, Kab. Malang', 2.00, 'Tomat & Sawi'),
    (3, 3, 'Lahan Pangan C', 'Nglegok, Kab. Blitar', 2.75, 'Jagung Manis');

-- 3. Data Master Sensor Kelembapan
INSERT INTO sensor_kelembapan (id_sensor_kelembapan, id_lahan, kode_perangkat, status, tanggal_pasang) VALUES
    (1, 1, 'SM-L1-001', 'Aktif', '2026-09-01'),
    (2, 1, 'SM-L1-002', 'Aktif', '2026-09-01'),
    (3, 2, 'SM-L2-001', 'Aktif', '2026-09-10'),
    (4, 3, 'SM-L3-001', 'Aktif', '2026-09-15');

-- 4. Data Master Sensor Cuaca
INSERT INTO sensor_cuaca (id_sensor_cuaca, id_lahan, kode_perangkat, status, tanggal_pasang) VALUES
    (1, 1, 'WS-L1-001', 'Aktif', '2026-09-01'),
    (2, 2, 'WS-L2-001', 'Aktif', '2026-09-10'),
    (3, 3, 'WS-L3-001', 'Aktif', '2026-09-15');

-- 5. Data Master Sensor Hama
INSERT INTO sensor_hama (id_sensor_hama, id_lahan, kode_perangkat, status, tanggal_pasang) VALUES
    (1, 1, 'PT-L1-001', 'Aktif', '2026-09-05'),
    (2, 2, 'PT-L2-001', 'Aktif', '2026-09-12'),
    (3, 2, 'PT-L2-002', 'Aktif', '2026-09-12'),
    (4, 3, 'PT-L3-001', 'Aktif', '2026-09-18');

-- 6. Data Master Hama
INSERT INTO hama (id_hama, nama_hama, kategori, gejala_serangan, penanganan_rekomendasi) VALUES
    (1, 'Kutu Kebul (Bemisia tabaci)', 'Serangga Penghisap', 'Daun menguning dan keriting', 'Pasang perangkap likat kuning & semprot biopestisida'),
    (2, 'Ulat Grayak (Spodoptera litura)', 'Larva Pemakan Daun', 'Daun berlubang tidak beraturan', 'Pengendalian mekanis & aplikasi agen hayati'),
    (3, 'Wereng Batang Cokelat', 'Hama Batang', 'Tanaman mengering seperti terbakar (hopperburn)', 'Atur pengairan berselang & gunakan varietas tahan');

-- 7. Data Pembacaan Kelembapan
INSERT INTO pembacaan_kelembapan (id_pembacaan, id_sensor_kelembapan, waktu_baca, nilai_kelembapan) VALUES
    (1, 1, '2026-10-28 13:00:00', 20.00),
    (2, 1, '2026-10-27 13:00:00', 85.30),
    (3, 1, '2026-10-26 13:00:00', 65.50),
    (4, 3, '2026-10-28 13:00:00', 64.10),
    (5, 3, '2026-10-27 13:00:00', 62.70),
    (6, 4, '2026-10-28 13:00:00', 41.90);

-- 8. Data Cuaca
INSERT INTO data_cuaca (id_cuaca, id_sensor_cuaca, waktu_baca, curah_hujan, kelembapan_udara, suhu) VALUES
    (1, 1, '2026-10-28 13:00:00', 0.0, 62.0, 32.1),
    (2, 1, '2026-10-27 13:00:00', 5.4, 84.0, 26.8),
    (3, 1, '2026-10-26 13:00:00', 1.2, 81.0, 24.9),
    (4, 2, '2026-10-28 13:00:00', 8.6, 86.2, 26.2),
    (5, 3, '2026-10-28 13:00:00', 0.0, 59.0, 33.4);

-- 9. Data Pembacaan Hama
INSERT INTO pembacaan_hama (id_deteksi, id_sensor_hama, id_hama, waktu_baca, tingkat_deteksi) VALUES
    (1, 1, 1, '2026-10-28 13:00:00', 'Rendah'),
    (2, 1, 1, '2026-10-27 13:00:00', 'Sedang'),
    (3, 2, 2, '2026-10-28 13:00:00', 'Tinggi'),
    (4, 2, 2, '2026-10-27 13:00:00', 'Sedang'),
    (5, 3, 3, '2026-10-26 13:00:00', 'Rendah'),
    (6, 4, 1, '2026-10-28 13:00:00', 'Rendah');

-- 10. Data Notifikasi Otomatis
INSERT INTO notifikasi_kelembapan (id_pembacaan, pesan, status_baca, waktu_kirim) VALUES
    (1, 'Peringatan: Kelembapan tanah Lahan 1 turun ke 20.00%. Segera lakukan penyiraman.', 'Belum Dibaca', '2026-10-28 13:01:00');

INSERT INTO notifikasi_cuaca (id_cuaca, pesan, status_baca, waktu_kirim) VALUES
    (4, 'Info Cuaca: Curah hujan sedang (8.6 mm) terdeteksi di Lahan 2.', 'Sudah Dibaca', '2026-10-28 13:01:00');

INSERT INTO notifikasi_hama (id_deteksi, pesan, status_baca, waktu_kirim) VALUES
    (3, 'Bahaya Hama: Deteksi Ulat Grayak tingkat Tinggi pada Lahan 2!', 'Belum Dibaca', '2026-10-28 13:01:00');

-- 11. Data Rekap Lahan
INSERT INTO rekap_lahan (id_lahan, periode_tanggal, rata_rata_kelembapan, rata_rata_suhu, total_notifikasi) VALUES
    (1, '2026-10-28', 20.00, 32.10, 1),
    (2, '2026-10-28', 64.10, 26.20, 2),
    (3, '2026-10-28', 41.90, 33.40, 0);
