# Analisis Optimisasi Query, Transaksi, dan Trade-Off DBMS
Kelompok 9 — Proyek Smart Farming (SDGs 2 Zero Hunger) — Praktik Basis Data RPL24108, Pertemuan 14

## A. Identitas Kelompok
| Komponen | Keterangan |
|---|---|
| Nama kelompok | Kelompok 9, Kelas 1-A TRPL |
| Anggota | Afrin Rachmad Setio (264311004), Bertha Sampoerna (264311008), Mahija Parama Urdha (264311020) |
| Nama proyek | Smart Farming |
| DBMS utama | MariaDB 10.11 (InnoDB) |
| DBMS tambahan | Apache Cassandra |
| Bagian proyek yang diuji | Pembacaan sensor kelembapan tanah (`pembacaan_kelembapan`) dan data lahan |

## B. Analisis Query
| Komponen | Keterangan |
|---|---|
| Kebutuhan query | Rekap rata-rata kelembapan tanah per lahan beserta nama petani untuk satu bulan (dasar tabel `rekap_lahan` dan notifikasi). |
| Query awal | Lihat `03-query-before.sql` (JOIN 4 tabel + WHERE rentang waktu + GROUP BY + AVG/COUNT). |
| Hasil EXPLAIN | Isi dari screenshot `evidence/explain-before/`: `type` = ..., `key` = ..., `rows` = ..., `Extra` = ... |
| Permasalahan | Tanpa indeks sekunder, tabel `pembacaan_kelembapan` (200.000 baris uji) dibaca penuh untuk menyaring waktu dan menghubungkan sensor. Tabel ini terus bertambah karena sensor menulis data terus-menerus. |
| Strategi optimisasi | Indeks komposit `idx_pk_waktu (id_sensor_kelembapan, waktu_baca)`, rentang waktu setengah terbuka (`>=` dan `<`), urutan JOIN dari tabel kecil (`sensor_kelembapan` -> `lahan` -> `petani`) ke tabel besar. |

## C. Perbandingan Optimisasi
| Indikator | Sebelum | Sesudah |
|---|---|---|
| Query | `03-query-before.sql` | `07-query-after.sql` |
| Access type | (isi, mis. `ALL`) | (isi, mis. `ref`/`range`) |
| Indeks digunakan | NULL | `idx_pk_waktu` |
| Estimasi rows | (isi) | (isi) |
| Extra | (isi) | (isi) |
| Waktu aktual (`ANALYZE`) | (isi) ms | (isi) ms |

**Kesimpulan (sesuaikan dengan angka hasilmu):**
Indeks komposit `idx_pk_waktu` membuat database tidak perlu membaca seluruh tabel pembacaan sensor. Perbaikan didukung oleh estimasi `rows` (EXPLAIN) dan oleh waktu aktual dari `ANALYZE`, bukan oleh estimasi `rows` saja, karena `rows` hanyalah perkiraan optimizer. Hasil dipengaruhi ukuran data, statistik tabel, cache, dan kondisi perangkat, sehingga pengukuran diulang beberapa kali. Biayanya: indeks memakai ruang penyimpanan (lihat `index_mb`) dan menambah pekerjaan setiap ada INSERT dari sensor, jadi indeks hanya dibuat untuk pola query yang benar-benar dipakai.

## D. Pengujian Transaksi
| Skenario | Operasi | Perintah | Kondisi Akhir |
|---|---|---|---|
| Transaksi berhasil | UPDATE + COMMIT | `UPDATE lahan SET luas_m2 = 5500 WHERE id_lahan = 1;` lalu `COMMIT;` | `luas_m2` lahan 1 = 5500 dan tetap tersimpan |
| Transaksi dibatalkan | UPDATE + ROLLBACK | `UPDATE lahan SET luas_m2 = 0 ...;` lalu `ROLLBACK;` | `luas_m2` kembali 5500 |
| Beberapa operasi | 2 UPDATE (`lahan`, `rekap_lahan`) + COMMIT | pindah lahan 2 ke petani 2 | kedua tabel konsisten (petani 2 / Rahayu Lestari) |
| Transaksi dengan kesalahan | 2 UPDATE + INSERT duplikat PK (ERROR 1062) + ROLLBACK | lihat skenario 4 | seluruh perubahan dibatalkan; data kembali ke kondisi sebelum transaksi |

Catatan: saat satu pernyataan error, MariaDB hanya membatalkan pernyataan itu, bukan seluruh transaksi. Karena itu aplikasi harus mengeluarkan `ROLLBACK` secara eksplisit agar data tidak setengah berubah. Semua pengujian dilakukan di salinan `smart_farming_uji` pada tabel InnoDB.

## E. Analisis DBMS Tambahan (Apache Cassandra)
| Aspek | Hasil Analisis |
|---|---|
| Workload yang ditangani | Data sensor yang terus bertambah: `pembacaan_kelembapan`, `data_cuaca`, `pembacaan_hama`. Pola aksesnya: tulis terus-menerus, baca per sensor dalam rentang waktu (diekspor lewat view `v_export_*`). |
| Keunggulan dibanding MariaDB | Penulisan sangat cepat untuk data runtun waktu bervolume besar; mudah diskalakan ke banyak node; model partisi per sensor dengan pengurutan waktu cocok untuk pola baca ini; tidak ada single point of failure. |
| Keterbatasan | Tidak ada JOIN dan foreign key; query harus mengikuti desain partition key; agregasi dan filter bebas terbatas; transaksi lintas tabel tidak seperti ACID di InnoDB; integritas referensial harus dijaga aplikasi. |
| Data yang tetap di MariaDB | `petani`, `lahan`, `sensor_*`, `hama`, `notifikasi_*`, `rekap_lahan` (data master, relasional, perlu FK dan transaksi). |
| Alasan pembagian data | Tabel `notifikasi_*` memiliki foreign key ke tabel pembacaan sensor, sedangkan Cassandra tidak menegakkan FK. Maka MariaDB tetap menjadi sumber kebenaran untuk data master, notifikasi, dan data pembacaan terbaru, sedangkan Cassandra menjadi penyimpan arsip dan data historis volume tinggi yang dibaca per sensor dan waktu. Hasil perhitungan rekap (`rekap_lahan`) tetap dihitung dan disimpan di MariaDB. |

## F. Jawaban Post-Test
1. **Fungsi EXPLAIN:** menampilkan rencana eksekusi dari optimizer (jenis akses, indeks yang dipilih, estimasi baris, informasi tambahan) sehingga bagian query yang tidak efisien dapat ditemukan dan hasil sebelum-sesudah optimisasi dapat dibandingkan.
2. **Mengapa indeks mempercepat pencarian:** indeks (struktur B-Tree) mengurutkan nilai kolom sehingga database langsung menuju baris yang cocok, tanpa memeriksa seluruh baris tabel.
3. **Apakah indeks selalu meningkatkan performa?** Tidak. Indeks memakai ruang penyimpanan, memperlambat INSERT/UPDATE/DELETE karena indeks ikut diperbarui, dan kurang berguna pada tabel kecil atau kolom yang nilainya hampir seragam.
4. **COMMIT vs ROLLBACK:** COMMIT menyimpan perubahan transaksi secara permanen; ROLLBACK membatalkan perubahan yang belum di-commit sehingga data kembali ke kondisi sebelum transaksi.
5. **Mengapa transaksi menjaga konsistensi:** sekelompok operasi diperlakukan sebagai satu kesatuan (atomicity), berhasil semua atau dibatalkan semua, sehingga data tidak tertinggal dalam kondisi setengah berubah (contoh: `lahan` berubah tetapi `rekap_lahan` belum).
6. **Mengapa lebih dari satu DBMS:** tiap DBMS unggul pada workload yang berbeda. Data master relasional bertransaksi cocok di MariaDB, sedangkan data sensor volume besar berbasis waktu cocok di Cassandra (polyglot persistence).
