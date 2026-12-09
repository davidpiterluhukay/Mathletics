# MATHLETICS

MATHLETICS adalah aplikasi untuk membantu siswa berlatih matematika dasar dan mengikuti assessment. Aplikasi dibuat dengan Flutter dan Dart. Data diambil dari API PHP dan database MySQL.

## Cara Kerja MVVM

Proyek ini memakai pola MVVM agar kode lebih mudah dibaca dan diubah.

- Model berisi bentuk data dan aturan sederhana, misalnya data soal.
- Repository mengambil atau mengirim data melalui API, serta mengelola sesi siswa.
- ViewModel mengatur data, proses, dan status halaman.
- View menampilkan halaman dan meneruskan tindakan pengguna ke ViewModel.

Struktur folder utama:

    lib/
    ├── model/
    ├── repository/
    ├── view/
    └── viewmodel/

## Fitur yang Sudah Dibuat

- Splash screen.
- Registrasi dan login siswa.
- Sesi login yang menyimpan email siswa.
- Dashboard dengan profil siswa.
- Daftar materi latihan dari API.
- Latihan soal kontekstual, termasuk pengecekan jawaban dan tombol untuk meminta soal baru.

## Menjalankan Aplikasi

Pastikan Flutter sudah terpasang dan perangkat atau emulator sudah tersedia. Dari folder proyek, jalankan:

`flutter pub get`

`flutter run`

Aplikasi membutuhkan koneksi internet untuk mengambil data dari API Mathletics.

## Test AFL 3

Ada dua unit test pada latihan soal kontekstual:

- practice_answer_validation_test.dart memeriksa jawaban benar, salah, kosong, dengan spasi, dan input yang bukan angka.
- practice_api_response_test.dart memeriksa apakah respons API berhasil dibaca dan respons gagal ditangani.

Widget test pada practice_answer_card_test.dart memeriksa kolom jawaban, posisi teks, tombol, dan tindakan tombol.

Untuk menjalankan semua test, gunakan:

`flutter test`

## Status Repository

Repository digunakan untuk menghubungkan aplikasi dengan API dan mengelola sesi login. Saat ini repository mencakup profil siswa, sekolah, login, registrasi, dan soal latihan. Operasi CRUD lain belum dibuat karena endpoint API yang diperlukan belum tersedia.

## Refleksi

Di proyek ini, saya belajar membagi kode dengan MVVM. Model menyimpan bentuk data dan aturan sederhana. Repository mengambil data dari API. ViewModel mengatur status dan tindakan. View menampilkan data kepada pengguna. Saat menghubungkan Flutter dengan API PHP, saya sempat kesulitan mencocokkan nama field dan membaca respons JSON. Saya mengatasinya dengan memeriksa respons API dan membuat model yang sesuai. Pada AFL 3, saya menulis unit test untuk pengecekan jawaban dan pembacaan respons API. Saya juga membuat widget test untuk kartu jawaban. Test membantu saya menemukan kesalahan lebih awal dan memastikan perubahan tidak merusak bagian yang sudah benar. Saya belum membuat integration test, sehingga hubungan API dan seluruh halaman masih perlu diuji bersama.