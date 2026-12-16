-- ============================================================================
-- DDL DBMS Tujuan: Apache Cassandra 5.0 (Wide-Column Storage)
-- Keyspace: smart_farming
-- ============================================================================

-- PERHATIAN: menghapus keyspace lama agar skema selalu dibuat ulang dari nol.
DROP KEYSPACE IF EXISTS smart_farming;

CREATE KEYSPACE smart_farming
WITH replication = {
    'class': 'SimpleStrategy',
    'replication_factor': 1
};

USE smart_farming;

-- 1. Tabel Pembacaan Kelembapan (P3)
CREATE TABLE IF NOT EXISTS pembacaan_kelembapan_by_lahan (
    id_lahan INT,
    waktu_baca TIMESTAMP,
    id_sensor_kelembapan INT,
    nilai_kelembapan DOUBLE,
    PRIMARY KEY ((id_lahan), waktu_baca, id_sensor_kelembapan)
) WITH CLUSTERING ORDER BY (waktu_baca DESC, id_sensor_kelembapan ASC);

-- 2. Tabel Data Cuaca (P3)
CREATE TABLE IF NOT EXISTS data_cuaca_by_lahan (
    id_lahan INT,
    waktu_baca TIMESTAMP,
    id_sensor_cuaca INT,
    curah_hujan DOUBLE,
    kelembapan_udara DOUBLE,
    suhu DOUBLE,
    PRIMARY KEY ((id_lahan), waktu_baca, id_sensor_cuaca)
) WITH CLUSTERING ORDER BY (waktu_baca DESC, id_sensor_cuaca ASC);

-- 3. Tabel Pembacaan Hama (P4)
CREATE TABLE IF NOT EXISTS pembacaan_hama_by_lahan (
    id_lahan INT,
    waktu_baca TIMESTAMP,
    id_sensor_hama INT,
    id_hama INT,
    nama_hama TEXT,
    tingkat_deteksi TEXT,
    PRIMARY KEY ((id_lahan), waktu_baca, id_sensor_hama)
) WITH CLUSTERING ORDER BY (waktu_baca DESC, id_sensor_hama ASC);
