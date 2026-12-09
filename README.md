# MATHLETICS

MATHLETICS adalah aplikasi Flutter untuk latihan dan assessment matematika dasar. Aplikasi menggunakan PHP Native REST API dan MySQL melalui komunikasi JSON lewat HTTPS.

## Arsitektur MVVM

- **Model** merepresentasikan data yang digunakan aplikasi, seperti profil aplikasi, sekolah, registrasi siswa, dan akun siswa.
- **Repository** mengambil atau mengirim data ke API, serta membaca dan menghapus sesi lokal.
- **ViewModel** mengelola state dan aksi layar, serta mewarisi `ChangeNotifier`.
- **View** menampilkan UI dan meneruskan aksi ke ViewModel. `ChangeNotifierProvider` menyediakan ViewModel dan `Consumer` memperbarui UI saat state berubah.

Struktur kode utama:

```text
lib/
├── model/
├── repository/
├── view/
└── viewmodel/
```

## Fitur yang sudah tersedia

- Splash screen dengan pengambilan profil aplikasi dari API.
- Login siswa dan penyimpanan `student_email` menggunakan `get_storage`.
- Dashboard sederhana dan logout yang menghapus sesi.
- Registrasi siswa dengan pilihan sekolah dari API.
- Latihan soal kontekstual dengan pengecekan jawaban dan pemuatan soal baru dari API.

## Menjalankan aplikasi

Pastikan Flutter SDK sudah terpasang dan perangkat/emulator tersedia.

```bash
flutter pub get
flutter run
```

Aplikasi memerlukan koneksi internet untuk mengakses API Mathletics. File `pubspec.lock` sebaiknya disertakan bersama proyek agar versi dependency tercatat.

## Status Repository dan CRUD

Repository yang tersedia saat ini menangani pengambilan profil dan daftar sekolah, verifikasi login, registrasi siswa, serta penyimpanan sesi. Endpoint untuk operasi ubah dan hapus data belum diberikan, sehingga CRUD backend untuk entitas lain belum dapat diselesaikan tanpa kontrak API tersebut.

## AFL 3 Unit dan Widget Testing

Ada dua unit test yang diuji pada latihan soal kontekstual. Unit test pertama memeriksa method matchesAnswer() pada PracticeContextualQuestion, yang mengubah input siswa menjadi angka dan membandingkannya dengan jawaban benar. Test ini mencakup jawaban benar, input dengan spasi, jawaban salah, input kosong, dan input bukan angka. Unit test kedua memeriksa method fromApiResponse() untuk memastikan respons API berhasil dipetakan ke narasi dan jawaban, serta respons gagal ditangani dengan benar.

Widget test memeriksa kartu input jawaban: teks input rata tengah, tombol Cek Jawaban dan Ganti Soal tersedia, callback tombol berjalan saat ditekan, serta tombol pengecekan nonaktif jika soal belum dimuat.

Jalankan seluruh unit test dan widget test dengan perintah: flutter test
## Refleksi

Melalui tugas ini, saya belajar bahwa MVVM membantu memisahkan tampilan, state, dan komunikasi data. Model membuat bentuk data API lebih jelas, Repository menjadi tempat pemanggilan API dan penyimpanan sesi, sedangkan ViewModel mengatur proses seperti memuat data, login, registrasi, dan logout. Saya juga memahami bahwa `ChangeNotifierProvider` menyediakan ViewModel dan `Consumer` memperbarui tampilan ketika state berubah. Tantangan terbesar adalah menyelaraskan nama field dan format request Flutter dengan API PHP, terutama saat endpoint PHP membaca data dari request. Saya belajar memeriksa respons JSON, menangani kondisi gagal, serta menjaga agar navigasi hanya berjalan setelah operasi berhasil. Pekerjaan berikutnya adalah melengkapi fitur latihan dan assessment, lalu menambah operasi CRUD setelah endpoint backend tersedia.
