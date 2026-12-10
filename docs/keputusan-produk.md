# Keputusan produk — Pelatihan PMI Cilegon

Dikonfirmasi oleh pemilik proyek:

- Cakupan organisasi: khusus PMI Kota Cilegon.
- Pengelolaan data: diinput oleh admin.
- Nilai awal: bobot Pengetahuan 40%, Sikap 20%, Keterampilan 40%, batas kelulusan 75; aturan harus bisa diubah kapan saja.
- Keluaran yang diinginkan: Excel, PDF, dan sertifikat.
- File Drive: acuan format, bukan sumber untuk impor data otomatis.
- Lampiran gambar: gambar 1 dan 3 menjadi acuan aturan penggunaan logo; gambar 2, 4, 5, 6 menjadi acuan corporate identity.

## Prinsip visual yang diterapkan

- Warna utama merah PMI dengan latar putih dan permukaan netral, mengacu pada panduan lampiran.
- Aplikasi memakai tulisan PMI Cilegon dan simbol plus dekoratif sebagai identitas UI; bukan menggambar ulang atau mengubah berkas logo resmi.
- Enam gambar pedoman disimpan apa adanya di `public/identity/` sebagai referensi internal. Jangan gunakan gambar halaman panduan tersebut sebagai logo aplikasi.

## Status prototipe

Dashboard responsif, daftar dan form tambah pelatihan/peserta, login staf Supabase Auth, tujuh worksheet penilaian (Free Test, Daily Test, Post Test, KAP, Tabulasi Harian & Akhir, Penilaian Sikap, Transkrip Nilai) yang merujuk ke template Drive dengan CRUD baris/skor, rumus otomatis, bobot/ambang nilai per pelatihan, ekspor rekap CSV, cetak/simpan PDF dari browser, dan template sertifikat cetak sudah disediakan. Skema database awal berada di `supabase/schema.sql`. Dashboard dan daftar awal di mode tanpa Supabase memuat data contoh, bukan data PMI.

Konfigurasi Supabase belum terpasang pada aplikasi; autentikasi dan persistensi cloud memerlukan URL/key dan penerapan skema. Sertifikat masih template yang harus diverifikasi sebelum terbit. Edit/hapus data, impor data lama, laporan resmi, dan audit log lengkap belum tersedia.
