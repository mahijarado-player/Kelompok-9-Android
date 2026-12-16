# Rancangan Basis Data Berbasis Proses Bisnis — Smart Farming
**Kelompok 9 Android** | Mata Kuliah: Praktik Basis Data (RPL24108)

---

## 1. Enam Proses Bisnis Utama (P1 – P6)
Sistem pemantauan lahan pertanian berbasis sensor IoT (*Smart Farming*) untuk petani kecil mencakup enam proses bisnis inti:
1. **P1 — Registrasi petani dan lahan:** Pendaftaran data profil petani (`petani`) serta kepemilikan dan karakteristik lahan pertanian (`lahan`).
2. **P2 — Pemasangan dan pemantauan sensor:** Pencatatan inventaris dan status operasional perangkat sensor kelembapan (`sensor_kelembapan`), sensor cuaca (`sensor_cuaca`), dan sensor hama (`sensor_hama`) pada setiap lahan.
3. **P3 — Pencatatan pembacaan sensor kelembapan dan cuaca:** Perekaman data telemetri berkala (`pembacaan_kelembapan` dan `data_cuaca`) yang bersifat *append-heavy* dan selalu dibaca per lahan berdasarkan rentang waktu.
4. **P4 — Deteksi dan klasifikasi hama:** Pencatatan hasil deteksi jenis hama (`hama`) dan tingkat serangannya (`pembacaan_hama`) pada setiap lahan.
5. **P5 — Notifikasi otomatis:** Pengiriman peringatan dini (`notifikasi_kelembapan`, `notifikasi_cuaca`, `notifikasi_hama`) beserta pelacakan `status_baca` ketika pembacaan sensor melewati ambang batas.
6. **P6 — Rekap dan pelaporan per lahan:** Agregasi ringkasan kondisi kelembapan, suhu, dan jumlah notifikasi per lahan (`rekap_lahan`) serta penyediaan *view* ekspor (`v_export_*`).

---

## 2. Rancangan Basis Data Relasional (MySQL / MariaDB 10.4.32)
Diagram visual lengkap tersedia pada [`erd_mysql_smart_farming.png`](./erd_mysql_smart_farming.png).

```mermaid
erDiagram
    PETANI ||--o{ LAHAN : memiliki
    LAHAN ||--o{ SENSOR_KELEMBAPAN : dipasang
    LAHAN ||--o{ SENSOR_CUACA : dipasang
    LAHAN ||--o{ SENSOR_HAMA : dipasang
    LAHAN ||--o{ REKAP_LAHAN : dirangkum

    SENSOR_KELEMBAPAN ||--o{ PEMBACAAN_KELEMBAPAN : merekam
    SENSOR_CUACA ||--o{ DATA_CUACA : merekam
    SENSOR_HAMA ||--o{ PEMBACAAN_HAMA : merekam
    HAMA ||--o{ PEMBACAAN_HAMA : diklasifikasikan

    PEMBACAAN_KELEMBAPAN ||--o{ NOTIFIKASI_KELEMBAPAN : memicu
    DATA_CUACA ||--o{ NOTIFIKASI_CUACA : memicu
    PEMBACAAN_HAMA ||--o{ NOTIFIKASI_HAMA : memicu
```

---

## 3. Pemetaan ke DBMS Tujuan (Apache Cassandra 5.0)
Diagram visual tersedia pada [`schema_cassandra_smart_farming.png`](./schema_cassandra_smart_farming.png).

* **Tetap di MySQL/MariaDB (P1, P2, P5, P6):** Data master, notifikasi, dan rekap memerlukan integritas referensial (`FOREIGN KEY`), pembaruan status (`status`, `status_baca`), serta dukungan transaksi `COMMIT`/`ROLLBACK`.
* **Disalin ke Apache Cassandra (P3 & P4):** Untuk pembacaan riwayat; MySQL tetap menyimpan data sumber (dirujuk `FOREIGN KEY` notifikasi). Data deret waktu (*time-series*) diekstrak melalui *view* `v_export_kelembapan`, `v_export_cuaca`, dan `v_export_hama` dengan denormalisasi `id_lahan` sebagai *Partition Key*:

| Proses Bisnis | Sumber MySQL (View) | Tabel Tujuan Cassandra | Primary Key & Clustering Order |
| :--- | :--- | :--- | :--- |
| P3 — Pembacaan Kelembapan | `pembacaan_kelembapan` (`v_export_kelembapan`) | `pembacaan_kelembapan_by_lahan` | `PRIMARY KEY ((id_lahan), waktu_baca, id_sensor_kelembapan)` (`waktu_baca DESC`) |
| P3 — Data Cuaca | `data_cuaca` (`v_export_cuaca`) | `data_cuaca_by_lahan` | `PRIMARY KEY ((id_lahan), waktu_baca, id_sensor_cuaca)` (`waktu_baca DESC`) |
| P4 — Deteksi Hama | `hama`, `pembacaan_hama` (`v_export_hama`) | `pembacaan_hama_by_lahan` | `PRIMARY KEY ((id_lahan), waktu_baca, id_sensor_hama)` (`waktu_baca DESC`) |

Tabel `pembacaan_hama_by_lahan` juga menyimpan `id_hama` dan `nama_hama` (denormalisasi dari master `hama`) agar jenis hama terbaca tanpa `JOIN`.
