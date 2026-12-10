# Review Analisis Dokumen — Pelatihan PMI Cilegon

**Status:** bahan analisis awal untuk ditinjau sebelum desain dan implementasi aplikasi.

## Cakupan yang diperiksa

Folder Drive **PELATIHAN PMI CILEGON APP / DATA** memuat 11 berkas: 5 dokumen Word dan 6 lembar kerja Excel. Teks berhasil diekstrak dari seluruh berkas. Catatan: isi *Tabulasi Perhitungan Evaluasi Harian.xlsx* terlalu panjang untuk satu respons dan hasil ekstraksi terpotong; struktur umum dan bagian awal/rekap terbaca, tetapi detail semua hari belum dapat diverifikasi.

## Ringkasan kebutuhan yang terlihat

Berkas menggambarkan alur administrasi dan evaluasi pelatihan PMI, bukan sekadar satu formulir. Aplikasi idealnya mengelola data dari persiapan sampai tindak lanjut:

1. **Data pelatihan** — nama/jenis pelatihan, dasar dan tujuan, tanggal, lokasi, penyelenggara, status, serta periode.
2. **Peserta** — biodata, jenis kelamin, tempat/tanggal lahir, kontak, pendidikan, unit/PMI asal, posisi, riwayat pelatihan dan penugasan, motivasi, serta kesediaan mengikuti pelatihan/komitmen pascapelatihan.
3. **Fasilitator/pelatih dan panitia** — identitas, organisasi asal, materi yang dibawakan, dan peran.
4. **Jadwal dan sesi** — hari/tanggal, topik, fasilitator, metode, proses, observasi, serta kehadiran.
5. **Penilaian peserta** — nilai pre-test dan post-test, tes materi harian, aspek pengetahuan–keterampilan–sikap (KAP/PKS), skor per hari/aspek, nilai akhir, dan status kelulusan.
6. **Evaluasi pelatihan** — evaluasi harian dan akhir terhadap pengalaman peserta, materi, fasilitas, waktu, panitia, dan pelatih; skala 1–4, komentar, saran, dan kritik.
7. **Evaluasi perilaku pascapelatihan** — tindak lanjut 6–12 bulan, survei/wawancara alumni serta bila sesuai atasan/rekan kerja, penerapan hasil belajar dan hambatan.
8. **Laporan dan keluaran** — laporan pelatih/panitia dengan latar belakang, dasar pelaksanaan, peserta, fasilitator, proses per sesi, evaluasi, perbaikan, pengembangan, rekomendasi, penutup; rekap nilai dan evaluasi yang dapat dicetak/diunduh.

## Temuan penting dari template

- Template biodata peserta dan fasilitator masih berupa formulir kosong; field sebaiknya dapat dikonfigurasi agar menyesuaikan jenis pelatihan.
- Template rekap nilai memakai bobot **Pengetahuan 40%, Sikap 20%, Keterampilan 40%** dan menunjukkan standar minimum kelulusan **75**. Sebaiknya bobot dan ambang kelulusan dapat diatur per pelatihan, bukan ditanam permanen.
- Template KAP memuat nilai berulang menurut hari dan aspek. Aplikasi sebaiknya menyimpan nilai mentah per peserta/periode/aspek, lalu menghitung rekap secara otomatis.
- Evaluasi menggunakan skala 4–1, dengan klasifikasi pada beberapa template: 3,1–4 sangat baik; 2,1–3 baik; 1,1–2 cukup; 0–1 buruk. Definisi/rentang perlu disepakati karena batas desimal dan skala berbeda bisa membingungkan.
- Laporan contoh menekankan partisipasi, proses pelatihan, hambatan penyelenggaraan, serta tindak lanjut; tidak cukup hanya menghasilkan daftar hadir dan nilai.

## Risiko kualitas data yang ditemukan

Contoh spreadsheet memuat rumus `#DIV/0!` saat data kosong, nilai `3775` pada rekap aspek sikap (kemungkinan salah input/rumus), persentase negatif `-100` pada template ketika post-test kosong, serta baris peserta tanpa identitas/nilai. Ini menunjukkan aplikasi perlu:

- mencegah pembagian dengan nol dan menampilkan “belum ada data” alih-alih angka/rusak;
- memvalidasi rentang nilai (misalnya 0–100) dan menandai nilai anomali untuk konfirmasi;
- tidak menghitung kenaikan/penurunan pre–post sebelum kedua nilai tersedia;
- menyimpan pembuat dan waktu perubahan, serta menyediakan koreksi dengan jejak audit;
- membedakan nilai kosong, tidak hadir, belum dinilai, dan nilai nol.

Angka-angka dari berkas adalah contoh/template, bukan data operasional yang diasumsikan sah untuk dimigrasikan.

## Rancangan modul aplikasi yang disarankan

### Portal admin/pengelola
- Dashboard ringkas: pelatihan aktif/selesai, jumlah peserta, status kelengkapan, dan ringkasan evaluasi.
- Manajemen pelatihan, peserta, fasilitator, panitia, sesi, kehadiran, penilaian, evaluasi, dokumen, serta laporan.
- Impor/ekspor Excel dengan pemetaan kolom dan pratinjau validasi sebelum data disimpan.
- Laporan per pelatihan dan rekap lintas pelatihan, dengan ekspor PDF/Excel.

### Portal peserta/fasilitator
- Peserta melengkapi biodata, melihat jadwal, mengisi evaluasi, serta melihat hasil yang memang diizinkan.
- Fasilitator mengisi kehadiran/observasi, nilai, dan laporan sesi.
- Admin mengatur akses dan persetujuan publikasi nilai.

### Peran awal
- **Admin sistem:** konfigurasi dan akun.
- **Pengelola pelatihan:** membuat pelatihan, mengelola semua data dan laporan.
- **Fasilitator:** mengelola sesi/penilaian/laporan yang ditugaskan.
- **Peserta:** biodata, jadwal, evaluasi, dan hasil terbatas.
- **Pimpinan/pembaca:** akses laporan agregat saja.

## Privasi dan keamanan

Data biodata mencakup informasi pribadi (kontak, tanggal lahir, alamat, organisasi). Terapkan akses berbasis peran, kumpulkan hanya data yang diperlukan, hindari menampilkan kontak/alamat pada laporan umum, gunakan pencatatan perubahan, kebijakan retensi dan pencadangan, serta persetujuan/tujuan penggunaan data. Jangan mempublikasikan contoh data individu tanpa izin.

## Hal yang perlu dikonfirmasi sebelum pembangunan

1. Apakah aplikasi hanya untuk PMI Kota Cilegon atau juga PMI kabupaten/kota/provinsi lain?
2. Apakah peserta akan memiliki akun dan mengisi biodata/evaluasi sendiri, atau semua entri dilakukan admin?
3. Apakah sistem perlu mendukung pelatihan luring, daring, dan hybrid serta unggah berkas/foto/sertifikat?
4. Apakah bobot nilai 40/20/40 dan ambang 75 berlaku umum, atau dapat berbeda per pelatihan?
5. Bentuk keluaran prioritas: laporan Word/PDF, Excel, sertifikat, atau seluruhnya? Apakah perlu mengikuti format resmi PMI tertentu?
6. Apakah data lama perlu diimpor? Jika ya, mohon tandai berkas dan tahun yang menjadi sumber resmi; template dan contoh lama sebaiknya tidak otomatis dianggap data aktual.
7. Siapa yang berwenang melihat nilai individual dan data biodata, serta berapa lama data disimpan?

## Usulan tahapan MVP

1. Master pelatihan, akun/peran, peserta, fasilitator, panitia, dan jadwal.
2. Kehadiran, nilai pre/post dan nilai akhir yang dapat dikonfigurasi, serta validasi.
3. Evaluasi harian/akhir dengan komentar dan rekap otomatis.
4. Laporan ringkas dan ekspor Excel/PDF.
5. Evaluasi perilaku pascapelatihan dan analitik lanjutan pada tahap berikutnya.

## Catatan implementasi

Repositori proyek yang tersedia di workspace berbeda dari berkas Drive. Analisis ini adalah bahan kebutuhan produk dan belum melakukan perubahan aplikasi atau menyalin data Drive ke repositori. Sebelum implementasi, sebaiknya disetujui dulu cakupan, peran, rumus penilaian, dan format laporan.
