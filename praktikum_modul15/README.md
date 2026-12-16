# Praktikum Basis Data — Modul 15 (`praktikum_modul15`)
**Kelompok 9 Android** | Mata Kuliah: Praktik Basis Data
Repositori Git: https://github.com/mahijarado-player/Kelompok-9-Android.git

---

## Ringkasan Proses Bisnis
Sistem pemantauan lahan pertanian berbasis sensor IoT (**Smart Farming**) mencakup enam proses bisnis utama:
1. **P1 — Registrasi petani dan lahan** (`petani`, `lahan`)
2. **P2 — Pemasangan dan pemantauan sensor** (`sensor_kelembapan`, `sensor_cuaca`, `sensor_hama`)
3. **P3 — Pencatatan pembacaan kelembapan dan cuaca** (`pembacaan_kelembapan_by_lahan`, `data_cuaca_by_lahan`)
4. **P4 — Deteksi dan klasifikasi hama** (`hama`, `pembacaan_hama_by_lahan`)
5. **P5 — Notifikasi otomatis** (`notifikasi_kelembapan`, `notifikasi_cuaca`, `notifikasi_hama`)
6. **P6 — Rekap dan pelaporan per lahan** (`rekap_lahan`, view `v_export_*`)

Data master, notifikasi, dan rekap dikelola secara relasional pada **MySQL/MariaDB 10.4.32**, sedangkan data telemetri deret waktu disalin melalui view denormalisasi (`v_export_*`) ke **Apache Cassandra 5.0** pada keyspace `smart_farming`.

---

## Struktur Direktori

```text
praktikum_modul15/
├── design/
│   ├── erd_mysql_smart_farming.png
│   ├── schema_cassandra_smart_farming.png
│   └── rancangan_basis_data.md
├── docs/
│   └── lembar_kerja_modul_15.md
├── evidence/
├── mysql/
│   ├── 01_schema_smart_farming.sql
│   ├── 02_seed_data.sql
│   └── 03_export_untuk_migrasi.sql
├── target-db/
│   ├── 01_schema_cassandra.cql
│   ├── 02_migrasi_data.cql
│   ├── crud_cassandra.cql
│   └── data_migrasi/
│       ├── pembacaan_kelembapan_by_lahan.csv
│       ├── data_cuaca_by_lahan.csv
│       └── pembacaan_hama_by_lahan.csv
└── README.md
```

---

## Panduan Menjalankan

### 1. Basis Data Sumber (MySQL / MariaDB)
Jalankan DDL (beserta view `v_export_*`) dan data uji dari root folder `praktikum_modul15`:

```bash
mysql -u root -p < mysql/01_schema_smart_farming.sql
mysql -u root -p < mysql/02_seed_data.sql
```

Lihat hasil query denormalisasi dari view ekspor:

```bash
mysql -u root -p < mysql/03_export_untuk_migrasi.sql
```

> **Perhatian:** skrip skema MySQL dan Cassandra menghapus database/keyspace `smart_farming` lama sebelum membuatnya kembali.

### 2. DBMS Tujuan & Migrasi (Apache Cassandra)
Jalankan skrip pembuatan keyspace, tabel, dan pemuatan data migrasi:

```bash
cqlsh -f target-db/01_schema_cassandra.cql
cqlsh -f target-db/02_migrasi_data.cql
```

### 3. Pengujian CRUD di Apache Cassandra
Jalankan perintah pada `target-db/crud_cassandra.cql` melalui `cqlsh` (menggunakan sensor uji `99` agar tidak menimpa data migrasi):

```bash
cqlsh -f target-db/crud_cassandra.cql
```
