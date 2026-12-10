# Pelatihan PMI Cilegon

Aplikasi web manajemen pelatihan PMI Kota Cilegon. Frontend React/Vite; backend Supabase (Postgres + Auth + RLS). UI berjalan dalam mode demo lokal secara default; aktifkan Supabase untuk membaca/menulis data pelatihan.

## Jalankan

```bash
npm install
npm run dev
```

## Aktifkan backend Supabase

1. Buat proyek Supabase khusus PMI Kota Cilegon.
2. Jalankan `supabase/schema.sql` melalui SQL Editor.
3. Salin `.env.example` ke `.env.local`, lalu isi URL proyek dan anon/publishable key.
4. Buat user staf melalui Supabase Auth. Buat profil admin pertama dari SQL Editor dengan UUID user Auth: `insert into public.profiles(id, full_name, role) values ('UUID-USER-AUTH', 'Admin PMI Cilegon', 'admin');`
5. Login/Auth UI belum dibuat pada prototipe ini. Jangan gunakan data nyata atau membuka aplikasi ke publik sebelum halaman login, pengelolaan sesi, dan kontrol akses aplikasi siap diuji.

Kebijakan database membatasi baca ke pengguna terautentikasi dan tulis ke admin/pengelola. Saat peluncuran, tambahkan alur login, pembatasan akses tingkat fasilitator, audit log, backup, serta kebijakan retensi data pribadi.

## Fitur prototipe saat ini

- Dashboard responsif, navigasi modul, daftar dan pencarian pelatihan.
- Form tambah pelatihan dan peserta; saat Supabase terkonfigurasi data disimpan ke tabel terkait.
- Login staf melalui Supabase Auth bila env aktif; tanpa konfigurasi backend, aplikasi berjalan dalam mode demo lokal.
- Mode demo memakai data contoh lokal (bukan data operasional PMI).
- Rancangan skema backend untuk peserta, personel, sesi, absensi, aturan nilai yang dapat diubah per pelatihan, evaluasi, dan laporan.
- Evaluasi & Nilai dibagi menjadi tujuh worksheet mengikuti template Drive: Free Test, Daily Test, Post Test, KAP, Tabulasi Harian & Akhir, Penilaian Sikap, dan Transkrip Nilai. Input mencakup skor pre/post dari 22 butir, skor 19 topik tes harian, KAP per dimensi/hari, rating evaluasi 1–4, dan indikator sikap harian. Baris peserta dapat ditambah/dihapus dari Transkrip, skor diedit di worksheet, serta rata-rata/nilai akhir dihitung otomatis.
- Bobot/ambang lulus dapat disesuaikan per pelatihan; rekap pelatihan dapat diunduh CSV (Excel) atau dicetak/disimpan sebagai PDF melalui browser.
- Laporan menyediakan template sertifikat untuk pratinjau/cetak. Ini belum memverifikasi kehadiran atau kelulusan; nomor, tanggal, dan tanda tangan tetap harus disahkan sebelum penggunaan resmi.
- CRUD ubah/hapus, impor data lama, ekspor XLSX/PDF dengan tata letak resmi, dan pencatatan audit penuh masih perlu dibangun.

## Lampiran identitas visual

Lampiran pengguna disimpan di `public/identity/` sebagai referensi ketentuan logo dan corporate identity. Pastikan setiap pemakaian logo PMI mengikuti panduan: logo di atas latar putih, proporsi/warna tidak diubah, dan hindari penggunaan pada latar atau komposisi yang dilarang.
