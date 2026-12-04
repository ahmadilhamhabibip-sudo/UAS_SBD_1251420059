# UAS Praktikum Sistem Basis Data - Oracle APEX (HR Schema)

Repositori ini berisi dokumentasi dan berkas pengerjaan Ujian Akhir Semester (UAS) mata kuliah Sistem Basis Data menggunakan **Oracle APEX SQL Workshop** dengan skema database Human Resources (`Employees/Departments`).

## Identitas Mahasiswa
- **Nama:** Ahmad Ilham Habibi Pohan
- **NIM:** 1251420059
- **Program Studi:** Teknik Informatika - Fakultas Sains dan Teknologi
- **Institusi:** UIN Syarif Hidayatullah Jakarta
- **Mata Kuliah:** Sistem Basis Data (Kelas C1)
- **Akun Oracle APEX:** `id_b633_sql_s05`

---

## Struktur Repositori
- [`Laporan_UAS_SBD_1251420059.docx`](Laporan_UAS_SBD_1251420059.docx) — Dokumen laporan lengkap beserta *screenshot* eksekusi skema dan hasil *output* seluruh soal di Oracle APEX.
- [`schema_hr.sql`](schema_hr.sql) — *Script* DDL dan DML untuk pembentukan 8 tabel inti skema HR (`REGIONS`, `COUNTRIES`, `LOCATIONS`, `DEPARTMENTS`, `JOBS`, `EMPLOYEES`, `JOB_GRADES`, dan `JOB_HISTORY`).
- [`queries_uas.sql`](queries_uas.sql) — Kumpulan *query* SQL jawaban untuk soal nomor 1 hingga nomor 5.

---

## 1. Pembuatan & Analisis Skema Database (`Employees/Departments`)

Tahap pertama dilakukan dengan mengekstrak dan mengeksekusi skema HR dari berkas `SQL_Schema.sql` melalui menu **SQL Workshop > SQL Scripts** di Oracle APEX.

### Analisis Struktur Script DDL & DML
1. **Seleksi Skema dari Dataset Gabungan:** Berkas awal memuat 4 skema berbeda (`WF_`, `F_`, `D_`, dan skema HR). Berdasarkan ERD pada soal, dipilih 8 tabel inti: `REGIONS`, `COUNTRIES`, `LOCATIONS`, `DEPARTMENTS`, `JOBS`, `EMPLOYEES`, `JOB_GRADES`, dan `JOB_HISTORY`.
2. **Urutan Eksekusi (*Referential Integrity*):** Tabel dibuat berurutan dari tabel induk ke tabel anak (`REGIONS` $\rightarrow$ `COUNTRIES` $\rightarrow$ `LOCATIONS` $\rightarrow$ `DEPARTMENTS` $\rightarrow$ `EMPLOYEES`) agar *Foreign Key* dapat mereferensikan *Primary Key* yang sudah tersedia.
3. **Penanganan *Circular Dependency* (`DEPT_MGR_FK`):** Ketergantungan melingkar antara `DEPARTMENTS` dan `EMPLOYEES` diatasi dengan mendefinisikan *constraint* `DEPT_MGR_FK` dalam status `DISABLE` saat pembuatan tabel, mengisi data ke kedua tabel terlebih dahulu, lalu mengaktifkannya kembali (`ENABLE`) di bagian akhir.
4. ***Self-Referencing Foreign Key* (`EMP_MANAGER_FK`):** Kolom `MANAGER_ID` pada `EMPLOYEES` mereferensikan `EMPLOYEE_ID` pada tabel yang sama untuk memodelkan struktur pelaporan atasan-bawahan dalam satu tabel.
5. **Tabel *Non-Equijoin* & *Disabled Constraint*:** `JOB_GRADES` tidak menggunakan *Foreign Key* langsung karena berelasi melalui rentang gaji (`LOWEST_SAL` hingga `HIGHEST_SAL`), sedangkan `JHIST_EMP_FK` pada `JOB_HISTORY` dibiarkan `DISABLE` karena memuat riwayat mantan karyawan yang sudah tidak aktif di `EMPLOYEES`.

---

## 2. Jawaban Query SQL & Logika Berpikir

### Soal 1: Nama Departemen & Total Biaya Gaji Bulanan (Bobot 10%)
```sql
SELECT d.department_name AS "Department Name",
       SUM(e.salary) AS "Monthly Cost"
FROM departments d
JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_name;
```
- **Logika Berpikir:** Menggabungkan tabel `departments` dan `employees` melalui `department_id` (`INNER JOIN`), menghitung total gaji menggunakan fungsi agregasi `SUM(e.salary)`, dan mengelompokkannya per departemen dengan `GROUP BY d.department_name`. Menghasilkan **7 baris** departemen.

### Soal 2: Filter Biaya Gaji 15.000 – 31.000 & Pengurutan (Bobot 10%)
```sql
SELECT d.department_name AS "Department Name",
       SUM(e.salary) AS "Monthly Cost"
FROM departments d
JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_name
HAVING SUM(e.salary) BETWEEN 15000 AND 31000
ORDER BY SUM(e.salary) ASC;
```
- **Logika Berpikir:** Menggunakan klausa `HAVING` untuk memfilter hasil fungsi agregasi `SUM(e.salary)` pada rentang inklusif `15000` hingga `31000`, kemudian mengurutkannya dari terkecil ke terbesar dengan `ORDER BY SUM(e.salary) ASC`. Menghasilkan **5 baris** departemen (Shipping hingga Sales).

### Soal 3: Nama Pekerjaan, Rentang Gaji Job, & Gaji Karyawan (Bobot 15%)
```sql
SELECT e.first_name || ' ' || e.last_name AS "Employee Name",
       j.job_title AS "Job Title",
       j.min_salary || '-' || j.max_salary AS "Salary Range",
       e.salary AS "Employee Salary"
FROM employees e
JOIN jobs j ON e.job_id = j.job_id;
```
- **Logika Berpikir:** Menggabungkan `employees` dan `jobs` melalui `job_id`, serta menggunakan operator konkatenasi Oracle (`||`) untuk menggabungkan `min_salary` dan `max_salary` dengan pemisah tanda hubung (`-`). Menghasilkan **20 baris** data karyawan.

### Soal 4: Departemen, ID Manajer, Nama Manajer, & Rata-rata Gaji (Bobot 25%)
```sql
SELECT d.department_name AS "Department Name",
       d.manager_id AS "Manager ID",
       m.last_name AS "Manager Last Name",
       ROUND(AVG(e.salary)) AS "Average Salary"
FROM departments d
JOIN employees m ON d.manager_id = m.employee_id
JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_name, d.manager_id, m.last_name;
```
- **Logika Berpikir:** Melakukan dua kali `JOIN` ke tabel `employees` dengan alias berbeda: alias `m` (`d.manager_id = m.employee_id`) untuk mengambil nama belakang manajer departemen, dan alias `e` (`d.department_id = e.department_id`) untuk menghitung rata-rata gaji seluruh anggota departemen menggunakan `AVG(e.salary)` yang dibulatkan dengan fungsi `ROUND`. Menghasilkan **7 baris** departemen.

### Soal 5: Struktur Hirarki Organisasi / *Tree-Walking Query* (Bobot 40%)
```sql
SELECT e.last_name AS "Employee Last Name",
       m.last_name AS "Manager Last Name",
       LEVEL AS "Position"
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.employee_id
START WITH e.employee_id = 100
CONNECT BY PRIOR e.employee_id = e.manager_id;
```
- **Logika Berpikir:** Menggunakan fitur *Hierarchical Query* Oracle dengan `START WITH e.employee_id = 100` sebagai akar (*root* pada `LEVEL = 1`), `CONNECT BY PRIOR e.employee_id = e.manager_id` untuk menelusuri bawahan secara *top-down*, serta `LEFT JOIN` agar karyawan puncak (King) tetap tampil meski `manager_id` bernilai `NULL`. Menghasilkan **20 baris** hierarki.

---

## 3. Dokumentasi Penggunaan Tools & Bantuan AI
- **Oracle APEX (SQL Workshop):** Digunakan untuk menjalankan *script* pembentukan skema (`SQL Scripts`) serta mengeksekusi dan memvalidasi kelima *query* (`SQL Commands`).
- **Asisten AI (Gemini):** Digunakan sebagai alat bantu konsultasi teknis untuk memverifikasi pemilahan objek skema HR dari file gabungan, mengonfirmasi sintaks *hierarchical query* Oracle (`START WITH ... CONNECT BY PRIOR`), serta menyusun dokumentasi laporan.
