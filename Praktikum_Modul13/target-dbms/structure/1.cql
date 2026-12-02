@'
CREATE KEYSPACE IF NOT EXISTS smart_farming
WITH replication = {'class': 'SimpleStrategy', 'replication_factor': 1};

USE smart_farming;

CREATE TABLE pembacaan_kelembapan_by_lahan (
  id_lahan              int,
  waktu_baca            timestamp,
  id_sensor_kelembapan  int,
  nilai_kelembapan      decimal,
  PRIMARY KEY ((id_lahan), waktu_baca, id_sensor_kelembapan)
) WITH CLUSTERING ORDER BY (waktu_baca DESC, id_sensor_kelembapan ASC);

CREATE TABLE data_cuaca_by_lahan (
  id_lahan          int,
  waktu_baca        timestamp,
  id_sensor_cuaca   int,
  suhu              decimal,
  kelembapan_udara  decimal,
  curah_hujan       decimal,
  PRIMARY KEY ((id_lahan), waktu_baca, id_sensor_cuaca)
) WITH CLUSTERING ORDER BY (waktu_baca DESC, id_sensor_cuaca ASC);

CREATE TABLE pembacaan_hama_by_lahan (
  id_lahan         int,
  waktu_baca       timestamp,
  id_sensor_hama   int,
  tingkat_deteksi  text,
  PRIMARY KEY ((id_lahan), waktu_baca, id_sensor_hama)
) WITH CLUSTERING ORDER BY (waktu_baca DESC, id_sensor_hama ASC);
'@ | Set-Content target-dbms\structure\create_tables.cql -Encoding ascii