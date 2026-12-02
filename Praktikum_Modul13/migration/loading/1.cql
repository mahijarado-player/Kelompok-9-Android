@'
# Langkah Loading ke Cassandra (Docker, container Cassandra-db)

1. Salin folder CSV ke container (PowerShell):

    docker cp migration\extraction Cassandra-db:/tmp/export
    docker exec Cassandra-db ls -R /tmp/export

2. Masuk ke cqlsh:

    docker exec -it Cassandra-db cqlsh

3. Jalankan perintah di load_data.cql satu per satu.
'@ | Set-Content migration\loading\load_data.md -Encoding ascii

@'
USE smart_farming;

COPY pembacaan_kelembapan_by_lahan (id_lahan, waktu_baca, id_sensor_kelembapan, nilai_kelembapan) FROM '/tmp/export/v_export_kelembapan.csv' WITH HEADER = TRUE AND DATETIMEFORMAT = '%Y-%m-%d %H:%M:%S';

COPY data_cuaca_by_lahan (id_lahan, waktu_baca, id_sensor_cuaca, suhu, kelembapan_udara, curah_hujan) FROM '/tmp/export/v_export_cuaca.csv' WITH HEADER = TRUE AND DATETIMEFORMAT = '%Y-%m-%d %H:%M:%S';

COPY pembacaan_hama_by_lahan (id_lahan, waktu_baca, id_sensor_hama, tingkat_deteksi) FROM '/tmp/export/v_export_hama.csv' WITH HEADER = TRUE AND DATETIMEFORMAT = '%Y-%m-%d %H:%M:%S';

-- Validasi (hasil: 5, 3, 2)
SELECT COUNT(*) FROM pembacaan_kelembapan_by_lahan;
SELECT COUNT(*) FROM data_cuaca_by_lahan;
SELECT COUNT(*) FROM pembacaan_hama_by_lahan;
'@ | Set-Content migration\loading\load_data.cql -Encoding ascii