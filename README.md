# UAS Praktikum Basis Data - Oracle APEX (HR Schema)

- **Nama:** AHMAD ILHAM HABIBI POHAN
- **NIM:** 1251420059
- **Akun APEX:** `id_b633_sql_s05`

---

## 1. Pembuatan Skema Database (`Employees/Departments`)

### Analisis & Penjelasan Script DDL/DML
1. **Seleksi Skema:** File `SQL_Schema.sql` awal memuat 4 dataset berbeda (`WF_`, `F_`, `D_`, dan skema HR). Berdasarkan ERD pada soal, dipilih 8 tabel inti: `REGIONS`, `COUNTRIES`, `LOCATIONS`, `DEPARTMENTS`, `JOBS`, `EMPLOYEES`, `JOB_GRADES`, dan `JOB_HISTORY`.
2. **Urutan Eksekusi (Referential Integrity):** Tabel dibuat berurutan dari induk ke anak (`REGIONS` -> `COUNTRIES` -> `LOCATIONS` -> `DEPARTMENTS` -> `EMPLOYEES`) agar *Foreign Key* dapat mereferensikan *Primary Key* yang sudah terbentuk.
3. **Penanganan Circular Dependency (`DEPT_MGR_FK`):** Ketergantungan melingkar antara `DEPARTMENTS` dan `EMPLOYEES` diatasi dengan membuat *constraint* `DEPT_MGR_FK` dalam status `DISABLE`, mengisi data kedua tabel terlebih dahulu, lalu mengaktifkannya kembali (`ENABLE`) di akhir.
4. **Self-Referencing Foreign Key (`EMP_MANAGER_FK`):** Kolom `MANAGER_ID` pada `EMPLOYEES` mereferensikan `EMPLOYEE_ID` di tabel yang sama untuk membentuk struktur hierarki organisasi.
5. **Non-Equijoin & Disabled FK:** `JOB_GRADES` tidak menggunakan FK langsung karena berbasis rentang gaji, sedangkan `JHIST_EMP_FK` pada `JOB_HISTORY` dibiarkan `DISABLE` karena memuat riwayat mantan karyawan.

### Bukti Eksekusi Script & Object Browser

## 2. Jawaban Query SQL & Logika Berpikir

### Soal 1: Nama Departemen & Total Biaya Gaji Bulanan (10%)
```sql
SELECT d.department_name AS "Department Name",
       SUM(e.salary) AS "Monthly Cost"
FROM departments d
JOIN employees e ON d.department_id = e.department_id
GROUP BY d.department_name;
