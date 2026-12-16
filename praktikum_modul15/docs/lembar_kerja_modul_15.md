# Lembar Kerja Praktikum — Modul 15
**Mata Kuliah:** Praktik Basis Data (RPL24108) — Pertemuan 15  
**Topik:** Perancangan Basis Data & Unjuk Kerja CRUD pada DBMS Tujuan Migrasi

---

## Identitas Mahasiswa & Anggota Kelompok
* **Nama Kelompok:** Kelompok 9 Android
* **Kelas:** 1A

| No | Nama | NIM | Kelas |
| :--- | :--- | :--- | :--- |
| 1 | Afrin Rachmad Setio | 264311004 | 1A |
| 2 | Bertha Sampoerna | 264311008 | 1A |
| 3 | Mahija Parama Urdha | 264311020 | 1A |

---

## Bagian A. Identitas Proyek Kelompok

| Komponen | Keterangan |
| :--- | :--- |
| **Nama kelompok** | Kelompok 9 Android |
| **Anggota kelompok (NIM & Nama)** | 1. Afrin Rachmad Setio (264311004)<br>2. Bertha Sampoerna (264311008)<br>3. Mahija Parama Urdha (264311020) |
| **Objek & proses bisnis organisasi** | Sistem pemantauan lahan pertanian berbasis sensor IoT (*Smart Farming*) untuk petani kecil.<br>**Proses bisnis:**<br>• **(P1)** Registrasi petani dan lahan<br>• **(P2)** Pemasangan dan pemantauan sensor<br>• **(P3)** Pencatatan pembacaan sensor kelembapan dan cuaca<br>• **(P4)** Deteksi hama<br>• **(P5)** Notifikasi otomatis<br>• **(P6)** Rekap dan pelaporan per lahan |
| **DBMS sumber** | MySQL/MariaDB 10.4.32 (Storage Engine: InnoDB) |
| **DBMS tujuan migrasi** | Apache Cassandra 5.0 (Wide-Column Storage, keyspace `smart_farming`) |
| **Tautan repositori Git** | https://github.com/mahijarado-player/Kelompok-9-Android.git |

---

## Bagian B. Pemetaan Proses Bisnis ke Struktur Database

| No. | Proses Bisnis Utama | Tabel di MySQL (Jika Tetap) | Struktur / Koleksi di DBMS Tujuan |
| :--- | :--- | :--- | :--- |
| 1 | **P1** — Registrasi petani dan lahan | `petani`, `lahan` | Tetap di MySQL (butuh `FOREIGN KEY`) |
| 2 | **P2** — Pemasangan dan pemantauan sensor | `sensor_kelembapan`, `sensor_cuaca`, `sensor_hama` | Tetap di MySQL (status sensor sering berubah) |
| 3 | **P3** — Pencatatan pembacaan kelembapan | `pembacaan_kelembapan` (sumber migrasi melalui view `v_export_kelembapan`) | `pembacaan_kelembapan_by_lahan`<br>`PRIMARY KEY ((id_lahan), waktu_baca, id_sensor_kelembapan)`<br>`CLUSTERING ORDER BY (waktu_baca DESC)` |
| 4 | **P3** — Pencatatan data cuaca | `data_cuaca` (sumber migrasi melalui view `v_export_cuaca`) | `data_cuaca_by_lahan`<br>`PRIMARY KEY ((id_lahan), waktu_baca, id_sensor_cuaca)`<br>`CLUSTERING ORDER BY (waktu_baca DESC)` |
| 5 | **P4** — Deteksi dan klasifikasi hama | `hama`, `pembacaan_hama` (sumber migrasi melalui view `v_export_hama`) | `pembacaan_hama_by_lahan`<br>`PRIMARY KEY ((id_lahan), waktu_baca, id_sensor_hama)`<br>`CLUSTERING ORDER BY (waktu_baca DESC)` |
| 6 | **P5** — Notifikasi otomatis | `notifikasi_kelembapan`, `notifikasi_cuaca`, `notifikasi_hama` | Tetap di MySQL (butuh FK dan `COMMIT`/`ROLLBACK`) |
| 7 | **P6** — Rekap dan pelaporan per lahan | `rekap_lahan`, view `v_export_*` | Tetap di MySQL (hasil dihitung dari Cassandra lalu disimpan) |

> **Dasar pemetaan:** Proses yang datanya hanya bertambah (*append-heavy*) dan selalu dibaca per lahan menurut waktu (**P3** dan **P4**) disalin ke Apache Cassandra (MySQL tetap menyimpan data sumber); proses yang membutuhkan relasi ketat serta pembaruan status (**P1, P2, P5, P6**) tetap dipertahankan di MySQL/MariaDB.

Diagram rancangan lengkap tersedia pada:
* `design/erd_mysql_smart_farming.png`
* `design/schema_cassandra_smart_farming.png`
* `design/rancangan_basis_data.md`

---

## Bagian C. Bukti Unjuk Kerja CRUD pada DBMS Tujuan

**DBMS tujuan:** Apache Cassandra 5.0, keyspace `smart_farming` (`target-db/crud_cassandra.cql`).  
Data uji menggunakan **`id_sensor_* = 99`** dan **`waktu_baca = '2026-12-16 08:00:00+0700'`** agar tidak menimpa data hasil migrasi.

### 1. Tabel Utama: `pembacaan_kelembapan_by_lahan`

| Operasi | Perintah yang Dijalankan | Hasil / Kondisi Data Setelah Eksekusi |
| :--- | :--- | :--- |
| **SELECT** | `SELECT * FROM pembacaan_kelembapan_by_lahan WHERE id_lahan = 1 AND waktu_baca >= '2020-01-01' LIMIT 5;` | Menampilkan maksimal 5 baris data riwayat kelembapan pada partisi `id_lahan = 1` sejak `'2020-01-01'`, otomatis terurut berdasarkan clustering key `waktu_baca` secara menurun (`DESC` / terbaru di atas, 3 baris hasil migrasi tampil). |
| **INSERT** | `INSERT INTO pembacaan_kelembapan_by_lahan (id_lahan, waktu_baca, id_sensor_kelembapan, nilai_kelembapan) VALUES (1, '2026-12-16 08:00:00+0700', 99, 45.5);`<br>`SELECT * FROM pembacaan_kelembapan_by_lahan WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_kelembapan = 99;` | Menambahkan 1 baris data uji baru dengan `id_sensor_kelembapan = 99` dan `nilai_kelembapan = 45.5` pada partisi `id_lahan = 1`. Hasil `SELECT` verifikasi menampilkan tepat 1 baris data baru tersebut tanpa menimpa data hasil migrasi. |
| **UPDATE** | `UPDATE pembacaan_kelembapan_by_lahan SET nilai_kelembapan = 62.0 WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_kelembapan = 99 IF EXISTS;`<br>`SELECT * FROM pembacaan_kelembapan_by_lahan WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_kelembapan = 99;` | Nilai `nilai_kelembapan` pada baris uji (`id_lahan = 1`, `id_sensor_kelembapan = 99`, `waktu_baca = '2026-12-16 08:00:00+0700'`) berubah dari `45.5` menjadi `62.0` dengan status `[applied] = True`. Baris data migrasi lainnya tidak berubah karena seluruh kolom primary key diisi lengkap. |
| **DELETE** | `DELETE FROM pembacaan_kelembapan_by_lahan WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_kelembapan = 99;`<br>`SELECT * FROM pembacaan_kelembapan_by_lahan WHERE id_lahan = 1 AND waktu_baca = '2026-12-16 08:00:00+0700' AND id_sensor_kelembapan = 99;` | Baris data uji (`id_sensor_kelembapan = 99`) berhasil dihapus sehingga `SELECT` verifikasi mengembalikan `(0 rows)`, sementara data riwayat kelembapan hasil migrasi pada lahan 1 tetap utuh. |

### 2. Tabel Tambahan dalam Skrip `crud_cassandra.cql`
Skrip `target-db/crud_cassandra.cql` juga memuat pengujian CRUD lengkap (dengan pola yang sama menggunakan sensor uji `99`) untuk dua tabel lainnya:
* **`data_cuaca_by_lahan`:** `SELECT` filter `id_lahan = 1`, `INSERT` `(curah_hujan = 0.0, kelembapan_udara = 70.0, suhu = 30.5)`, `UPDATE ... IF EXISTS` menjadi `(12.5, 85.0, 26.0)` (`[applied] = True`), dan `DELETE` hingga verifikasi `(0 rows)`.
* **`pembacaan_hama_by_lahan`:** `SELECT` filter `id_lahan = 2`, `INSERT` `(id_hama = 1, nama_hama = 'Kutu Kebul (Bemisia tabaci)', tingkat_deteksi = 'Rendah')`, `UPDATE ... IF EXISTS` menjadi `'Tinggi'` (`[applied] = True`), dan `DELETE` hingga verifikasi `(0 rows)`.

---

## Bagian D. Jawaban Pre-Test, Post-Test & Kesimpulan

### 1. Pre-Test
1. **Mengapa perancangan struktur basis data harus berangkat dari pemahaman proses bisnis organisasi?**  
   Karena basis data adalah alat untuk menjalankan proses bisnis, bukan tujuan akhir. Proses bisnis menentukan entitas apa yang harus disimpan (`petani`, `lahan`, `sensor`, `pembacaan`), atribut apa yang relevan, relasi apa yang harus dijaga, serta pola aksesnya—seberapa sering data dibaca, kolom apa yang dipakai untuk menyaring, dan seberapa besar volumenya. Tanpa pemahaman itu, tabel bisa terbentuk tetapi tidak sesuai kebutuhan: relasi salah, kolom tidak terpakai, data redundan, atau query utama menjadi lambat karena tidak ada indeks maupun *partition key* yang tepat.
2. **Bagaimana cara memastikan struktur data pada DBMS tujuan tetap selaras dengan kebutuhan data organisasi?**  
   (1) Membuat pemetaan eksplisit setiap proses bisnis ke tabel atau koleksi pada DBMS tujuan; (2) menurunkan struktur dari query yang benar-benar dipakai aplikasi (pada proyek ini seluruh query selalu menyertakan `id_lahan`, sehingga `id_lahan` dijadikan *partition key*); (3) menguji dengan operasi CRUD nyata dan membandingkan hasilnya dengan MySQL; (4) melakukan rekonsiliasi jumlah baris setelah migrasi; dan (5) meninjau ulang pemetaan setiap kali proses bisnis berubah.
3. **Operasi dasar apa saja yang wajib dibuktikan saat unjuk kerja pada DBMS tujuan migrasi?**  
   Empat operasi dasar CRUD: `SELECT` untuk membaca dan menyaring data, `INSERT` untuk menambah data baru sesuai skema, `UPDATE` untuk mengubah nilai data yang sudah ada secara tepat sasaran, dan `DELETE` untuk menghapus data uji secara terkontrol, masing-masing diikuti verifikasi `SELECT`.

### 2. Post-Test
1. **Keterkaitan proses bisnis organisasi dengan struktur database yang dibuat:**  
   Keenam proses inti *Smart Farming* memiliki wadah data yang jelas: registrasi menjadi `petani` dan `lahan` (FK `id_petani`), pemasangan sensor menjadi tiga tabel `sensor_*`, pencatatan telemetri menjadi `pembacaan_kelembapan`, `data_cuaca`, dan `pembacaan_hama`, notifikasi menjadi tiga tabel `notifikasi_*` dengan `status_baca`, dan rekap menjadi `rekap_lahan`. Karena pencatatan sensor bersifat *append-heavy* dan selalu dibaca per lahan menurut waktu, bagian itu disalin ke Cassandra (`*_by_lahan`) dengan *partition key* `id_lahan` untuk pembacaan riwayat, sementara MySQL tetap menyimpan data sumber.
2. **Perbedaan cara menjalankan `SELECT`, `INSERT`, `UPDATE`, dan `DELETE` antara MySQL/MariaDB dan Apache Cassandra:**
   * **`SELECT`:** MySQL bebas melakukan `JOIN` dan menyaring kolom mana pun dengan `ORDER BY` saat query; Cassandra tidak mendukung `JOIN`, filter wajib menyertakan *partition key* (`id_lahan`), urutan sudah ditentukan *clustering key* (`waktu_baca DESC`), dan filter kolom non-kunci ditolak tanpa `ALLOW FILTERING`.
   * **`INSERT`:** MySQL gagal bila *primary key* duplikat (`ERROR 1062`); Cassandra bersifat *upsert* (menimpa baris dengan *primary key* yang sama tanpa error) dan mewajibkan seluruh kolom *primary key* terisi.
   * **`UPDATE`:** MySQL fleksibel pada klausa `WHERE` dan mendukung `ROLLBACK`; Cassandra mewajibkan seluruh komponen *primary key* pada `WHERE`, bersifat *upsert* bila baris belum ada (sehingga perlu `IF EXISTS`), melarang pengubahan kolom *primary key*, dan tidak memiliki `ROLLBACK`.
   * **`DELETE`:** MySQL menghapus secara transaksional dengan `WHERE` fleksibel; Cassandra wajib memakai *primary key*, menghasilkan *tombstone* (dibersihkan setelah `gc_grace_seconds`), dan tanpa `ROLLBACK`.
3. **Kendala saat implementasi ke DBMS tujuan dan solusinya:**
   * *Tidak ada `JOIN`* → Denormalisasi `id_lahan` sebagai *partition key*, serta `id_hama` dan `nama_hama` pada data hama.
   * *Filter tanpa partition key ditolak* → Seluruh query aplikasi menyertakan `id_lahan`.
   * *`UPDATE` membutuhkan primary key lengkap & bersifat upsert* → Menyertakan `id_lahan`, `waktu_baca`, dan `id_sensor_*` lengkap, memakai klausa `IF EXISTS`, serta selalu melakukan `SELECT` verifikasi.
   * *Tidak ada transaksi lintas tabel* → Data master, notifikasi, dan rekap tetap di MySQL (`COMMIT`/`ROLLBACK`).
   * *Konsistensi format waktu* → Memakai tipe `TIMESTAMP` dengan zona waktu eksplisit (`+0700`) dan filter rentang yang konsisten.

### 3. Kesimpulan
Rancangan basis data *Smart Farming* diturunkan langsung dari enam proses bisnis utama (**P1–P6**) sehingga setiap tabel memiliki pemilik proses yang jelas. Implementasinya dibagi ke dua DBMS sesuai karakter data: **MySQL/MariaDB** untuk data master, notifikasi, dan rekap yang menuntut integritas relasional serta transaksi ACID; **Apache Cassandra 5.0** untuk riwayat pembacaan sensor yang bervolume besar, hanya bertambah, dan selalu dibaca per lahan menurut waktu. Unjuk kerja CRUD pada Cassandra membuktikan bahwa struktur hasil migrasi dapat dioperasikan secara penuh dan konsisten.
