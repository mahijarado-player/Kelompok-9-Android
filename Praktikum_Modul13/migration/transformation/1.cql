@'
# Catatan Transformasi MySQL ke Cassandra

| Sumber (MySQL) | Tujuan (Cassandra) | Transformasi |
| --- | --- | --- |
| pembacaan_kelembapan | pembacaan_kelembapan_by_lahan | Tambah id_lahan via JOIN ke sensor_kelembapan |
| data_cuaca | data_cuaca_by_lahan | Tambah id_lahan via JOIN ke sensor_cuaca |
| pembacaan_hama | pembacaan_hama_by_lahan | Tambah id_lahan via JOIN ke sensor_hama |

## Tipe data
- datetime -> timestamp
- decimal -> decimal
- varchar -> text
- int -> int

## Kunci
- Partition key: id_lahan
- Clustering key: waktu_baca DESC, lalu id_sensor_*
- Kolom PK auto-increment (id_pembacaan_*, id_data_cuaca) tidak dimigrasikan.

## Tidak dimigrasikan
petani, lahan, sensor_*, notifikasi_*, rekap_lahan, hama (tetap di MySQL).
'@ | Set-Content migration\transformation\catatan_transformasi.md -Encoding ascii