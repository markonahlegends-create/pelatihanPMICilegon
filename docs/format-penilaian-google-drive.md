# Pemetaan format penilaian Google Drive ke aplikasi

Bahan diperiksa dari folder `DIKLAT UNIVAL 2026/TRANSKIP NILAI`, termasuk `SOAL FRE TEST PESERTA PELATIHAN.docx`, `Rekap KAP.xlsx`, `Standar Minimum Kelulusan (SMK) Pelatihan.xlsx`, `Tabulasi Perhitungan Evaluasi Harian.xlsx`, `Tabulasi Perhitungan Evaluasi Akhir.xlsx`, `Template Perhitungan skala sikap.xlsx`, `TRANSKIP NILAI KSR UNIVAL70 JPL.xlsx`, dan `Jadwal Diklat.xlsx`.

| Menu worksheet | Format sumber | Cara input/ringkasan di aplikasi |
|---|---|---|
| Free Test | Soal benar/salah, 22 butir; transkrip menamai nilai awal `PRE TEST` | Input jumlah jawaban benar 0–22 per peserta; nilai persen dihitung `benar / 22 × 100` dan dipakai sebagai pre-test. |
| Daily Test | Lembar `DAILY TES A1...` dan 19 unit kompetensi/topik di transkrip/jadwal | Skor 0–100 per peserta per materi A1–A19; nilai menjadi komponen Pengetahuan pada transkrip. |
| Post Test | Kolom `POST TEST` pada transkrip | Input jumlah benar dari 22; nilai persen dihitung dengan rumus yang sama. Perlu konfirmasi jika post-test memakai jumlah butir berbeda. |
| KAP | `Rekap KAP.xlsx`: Pengetahuan, Sikap, Keterampilan pada lima hari | Input skor 0–100 untuk tiap dimensi pada Hari 1–5; ringkasan rata-rata digunakan dalam transkrip. |
| Tabulasi Harian & Akhir | Butir evaluasi peserta harian dan evaluasi akhir, skala 4–1 | Input rating 1–4 per peserta per butir. Sel kosong tidak menghasilkan pembagian nol; ringkasan tabulasi agregat menjadi keluaran lanjutan. |
| Penilaian Sikap | `Template Perhitungan skala sikap.xlsx`: disiplin, kesopanan, motivasi, kerja sama, kreativitas per hari | Input nilai tiap indikator 0–20 untuk lima hari; total per hari maksimal 100. |
| Transkrip Nilai | `TRANSKIP NILAI KSR UNIVAL70 JPL.xlsx` | Menggabungkan pre/post, 19 tes materi, simulasi, KAP/penilaian sikap, bobot P/S/K, nilai akhir dan status. Bobot 40/20/40 dan SMK 75 dapat diubah dari aturan pelatihan. |

## Catatan interpretasi

- Template menggunakan istilah `FRE TEST`; pada aplikasi ditampilkan sebagai **Free Test / pre-test** karena transkrip menyimpan hasilnya pada kolom PRE TEST.
- Dokumen sumber berisi contoh lama, metadata pelatihan KSR Dasar Unit UNIVAL, dan beberapa formula yang menghasilkan `#DIV/0!`, `#REF!`, atau nilai nol saat data kosong. Semua itu diperlakukan sebagai acuan tata letak saja, bukan data pelatihan PMI Cilegon.
- Nilai harian yang ditampilkan pada worksheet adalah skor materi berskala 0–100. Jika sistem operasional harus menyimpan jawaban/komponen mentah tiap butir soal (bukan skor akhir per materi), jumlah soal dan rubrik penilaiannya harus dikonfirmasi serta dimasukkan ke bank soal.
- Evaluasi harian/akhir (rating skala 1–4) berbeda dari nilai akademik; keduanya disimpan sebagai jenis input terpisah.
