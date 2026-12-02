# Praktikum Basis Data - Modul 13: Polyglot Persistence

Kelompok 9 - Proyek Smart Farming (SDGs 2: Zero Hunger)

- DBMS sumber: MySQL
- DBMS tujuan: Apache Cassandra 5.0.9 (Wide-Column Storage), berjalan di Docker
- Nama anggota: Afrin Rachmad Setio 
- Nim: 264311004
- Nama anggota: Bertha Sampoerna
- Nim: 264311008
- Nama anggota: Mahija Parama Urdha
- Nim: 264311020

## Data yang dimigrasikan
Riwayat pembacaan sensor: kelembapan (5 baris), cuaca (3 baris), hama (2 baris).
Data master dan notifikasi tetap di MySQL.

## Struktur
- mysql/ : skema dan data sumber
- migration/ : ekstraksi, transformasi, dan loading
- target-dbms/ : struktur tabel, CRUD, dan query workload Cassandra
- evidence/ : screenshot bukti

## Cara menjalankan
1. Jalankan container: docker start Cassandra-db
2. Buat struktur: target-dbms/structure/create_tables.cql
3. Muat data: migration/loading/load_data.cql
4. Uji: target-dbms/crud/crud.cql dan target-dbms/workload-query/workload.cql
'@ | Set-Content README.md -Encoding ascii