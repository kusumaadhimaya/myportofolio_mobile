<div align="center">

# Kusuma Putra Abdillah Adhimaya

**NPM:** 2506656936<br>
**Class:** PBP D

[![CI](https://github.com/kusumaadhimaya/myportofolio_mobile/actions/workflows/main.yaml/badge.svg?branch=main)](https://github.com/kusumaadhimaya/myportofolio_mobile/actions/workflows/main.yaml)

</div>

---

## Table of Contents

- [Setup](#setup)
- [Tugas 7](#tugas-7)
- [Tugas 8](#tugas-8)
- [Tugas 9](#tugas-9)
- [AI Disclosure](#ai-disclosure)
  - [AI Disclosure Tugas 7](#tugas-7-ai-disclosure)
  - [AI Disclosure Tugas 8](#tugas-8-ai-disclosure)
  - [AI Disclosure Tugas 9](#tugas-9-ai-disclosure)

---

## Setup

1. Clone repositori Flutter dan [Django backend](https://github.com/kusumaadhimaya/myportofolio):

   ```bash
   git clone https://github.com/kusumaadhimaya/myportofolio_mobile.git
   git clone https://github.com/kusumaadhimaya/myportofolio.git
   ```

2. Di terminal pertama, jalankan backend Django:

   ```bash
   cd myportofolio
   python manage.py runserver
   ```

3. Di terminal kedua, masuk ke repositori Flutter, pasang dependensi, dan buat kode JSON:

   ```bash
   cd myportofolio_mobile
   flutter pub get
   dart run build_runner build --delete-conflicting-outputs
   ```

4. Dari terminal kedua, jalankan aplikasi terhadap backend lokal. Untuk Android emulator, alamat default API adalah `http://10.0.2.2:8000`:

   ```bash
   flutter run
   ```

   Untuk Chrome, gunakan `localhost`:

   ```bash
   flutter run -d chrome --dart-define=API_BASE_URL=http://localhost:8000
   ```

5. Untuk backend yang sudah di-deploy, gunakan base URL API berikut saat menjalankan aplikasi atau membuat APK:

   - Repositori backend: [myportofolio](https://github.com/kusumaadhimaya/myportofolio)
   - Base URL API: `https://kusuma-putra-myportofolio.pws.cs.ui.ac.id`
   - API Experience: [https://kusuma-putra-myportofolio.pws.cs.ui.ac.id/api/v1/experiences/](https://kusuma-putra-myportofolio.pws.cs.ui.ac.id/api/v1/experiences/)

   ```bash
   flutter run --dart-define=API_BASE_URL=https://kusuma-putra-myportofolio.pws.cs.ui.ac.id
   flutter build apk --release --dart-define=API_BASE_URL=https://kusuma-putra-myportofolio.pws.cs.ui.ac.id
   ```

---

## Tugas 7

1. Widget tree adalah susunan widget yang membentuk tampilan aplikasi Flutter. Widget dapat memiliki widget lain sebagai child. Widget parent mengatur posisi, ukuran, atau perilaku child-nya. Contohnya, `Scaffold` menjadi parent untuk `AppBar` dan `body`, sedangkan `Column` menyusun beberapa child secara vertikal.

2. Widget yang saya gunakan dalam proyek ini antara lain:
   - `MaterialApp` mengatur aplikasi, termasuk tema dan halaman awal.
   - `Scaffold` menyediakan struktur dasar halaman seperti app bar dan body.
   - `AppBar` menampilkan judul halaman di bagian atas.
   - `Padding` memberi jarak di sekeliling widget.
   - `Column` menyusun widget secara vertikal, sedangkan `Row` menyusunnya secara horizontal.
   - `Center` menempatkan child di tengah ruang yang tersedia.
   - `SizedBox` memberi jarak dengan ukuran tertentu.
   - `GridView.count` menampilkan tombol aksi dalam bentuk kisi.
   - `Card` dan `Container` membungkus konten dengan tampilan dan ukuran tertentu.
   - `Text` menampilkan tulisan dan `Icon` menampilkan ikon.
   - `Material` memberi latar dan bentuk pada kartu aksi. `InkWell` membuat kartu dapat ditekan dan menampilkan efek sentuh.
   - `SnackBar` menampilkan pesan sementara setelah tombol ditekan.
   - `MyApp`, `MyHomePage`, `InfoCard`, dan `ItemCard` adalah widget yang saya buat untuk menyusun aplikasi, halaman utama, kartu informasi profil, dan kartu aksi.

3. `MaterialApp` mengatur bagian dasar aplikasi Flutter, seperti tema, navigasi, dan halaman awal. Widget ini umum digunakan sebagai root karena menyediakan konfigurasi Material Design untuk widget-widget di bawahnya. Dalam proyek ini, `MaterialApp` mengatur tema aplikasi dan menampilkan `MyHomePage` sebagai halaman awal.

4. `StatelessWidget` digunakan ketika tampilan widget tidak menyimpan state yang berubah selama widget berjalan. `StatefulWidget` digunakan ketika tampilan perlu diperbarui karena perubahan state, misalnya nilai penghitung yang berubah setelah tombol ditekan. Halaman utama proyek ini menggunakan `StatelessWidget` karena informasi profil dan daftar tombolnya tidak berubah selama halaman digunakan. Jika nanti halaman perlu mengelola data yang berubah, seperti form atau status login, `StatefulWidget` dapat digunakan.

5. `BuildContext` adalah referensi ke posisi sebuah widget di dalam widget tree. Flutter menggunakannya untuk menemukan informasi dan layanan yang tersedia dari widget-widget di atasnya. Di proyek ini, `Theme.of(context)` mengambil warna dari tema aplikasi, sedangkan `ScaffoldMessenger.of(context)` menemukan messenger untuk menampilkan `SnackBar`.

6. Hot reload menerapkan perubahan kode ke aplikasi yang sedang berjalan tanpa menghapus state saat ini. Hot restart menjalankan ulang aplikasi dari awal dan menghapus state yang tersimpan. Hot reload cocok untuk perubahan UI atau logika kecil. Hot restart diperlukan ketika perubahan tidak dapat diterapkan oleh hot reload, misalnya perubahan pada inisialisasi global atau state awal aplikasi.

**AI Disclosure:** [Lihat bagian AI Disclosure](#ai-disclosure)

---

## Tugas 8

1. `Navigator.push()` membuka halaman baru dan membuat halaman sebelumnya tetap ada, jadi pengguna bisa kembali dengan tombol Back. `Navigator.pushReplacement()` mengganti halaman saat ini, sedangkan `Navigator.pop()` menutup halaman paling atas. Kartu Add Experience memakai `push()` supaya pengguna bisa kembali ke halaman utama. Opsi Home di drawer memakai `pushReplacement()` untuk membuka halaman utama.

2. `Scaffold` menjadi kerangka halaman, `AppBar` menampilkan judul, dan `Drawer` menyediakan menu navigasi. Drawer yang sama dipakai di halaman utama, form proyek, dan form Experience agar navigasinya konsisten. Warna indigo pada AppBar form juga digunakan sebagai warna utama tema aplikasi.

3. Form memakai `SingleChildScrollView` supaya semua input dan tombol Save tetap bisa dijangkau saat layar sempit atau papan ketik muncul. `Padding` dan `SizedBox` memberi jarak antarfield, sedangkan `Column` menyusunnya dari atas ke bawah.

4. `GlobalKey<FormState>` digunakan untuk mengakses form. Setiap `validator` memeriksa nilai input, lalu `validate()` menjalankan semua validator saat Save ditekan. Contohnya, judul yang hanya berisi spasi ditolak, URL thumbnail harus memakai HTTP atau HTTPS, dan tanggal selesai tidak boleh sebelum tanggal mulai. Papan ketik atau date picker hanya membantu memasukkan data; validasi tetap diperlukan untuk menolak nilai yang salah.

**AI Disclosure:** [Lihat bagian AI Disclosure](#ai-disclosure)

---

## Tugas 9

### Assignment 9

1. `@JsonSerializable(fieldRename: FieldRename.snake)` mengubah nama field Dart seperti `startedAt` menjadi `started_at`, sesuai format yang dipakai serializer Django. `@JsonKey(includeToJson: false)` mencegah ID buatan server ikut terkirim saat membuat data. Dengan model ini, saya mengurangi risiko salah nama kunci atau mengirim ID yang seharusnya dibuat oleh server.

2. Jika `Future` dibuat di dalam `build()`, setiap rebuild dapat mengirim GET baru. Dengan menginisialisasinya di `initState()`, permintaan awal hanya dibuat sekali. `ApiException` juga menyimpan status HTTP, sehingga aplikasi dapat membedakan respons gagal dari daftar yang memang kosong dan menampilkan pesan atau tombol Retry yang sesuai.

3. `SessionAuthentication` menggunakan sesi dan cookie browser, serta biasanya memerlukan CSRF untuk request yang mengubah data. `TokenAuthentication` menggunakan token pada header `Authorization`, sehingga cocok untuk aplikasi mobile. Keduanya tetap aktif agar halaman web memakai sesi dan aplikasi Flutter dapat memakai token.

4. Job `build` dari `very_good_workflows` memeriksa format kode, menjalankan static analysis, serta menjalankan pengujian dan pemeriksaan coverage. Job `build_apk` berjalan setelah `build` berhasil, membuat APK release, lalu mengunggahnya sebagai artefak `app-release-apk`. File `*.g.dart` diabaikan di Git karena dihasilkan dari model; CI menjalankan `build_runner` untuk membuatnya sebelum analisis dan build.

**AI Disclosure:** [Lihat bagian AI Disclosure](#ai-disclosure)

---

## AI Disclosure

- [AI Disclosure Tugas 7](#tugas-7-ai-disclosure)
- [AI Disclosure Tugas 8](#tugas-8-ai-disclosure)
- [AI Disclosure Tugas 9](#tugas-9-ai-disclosure)

### Tugas 7 AI Disclosure

While working on Tugas 7, I used ChatGPT 6 Luna to support me in understanding the assignment requirements and guide me through implementation when I needed help. I always review its suggestions before trusting them.

#### Prompting Strategy

I shared the assignment PDF with the AI to help me understand what I had to do and list the requirements. When I needed help, I asked follow-up questions and the AI guided me through the next steps.

### Tugas 8 AI Disclosure

While working on Tugas 8, I used ChatGPT 6 Luna to support me in understanding the assignment requirements and guide me through implementing the Experience form, navigation, and validation. I always review its suggestions before trusting them.

#### Prompting Strategy

I shared the assignment PDF, relevant Flutter files, and the Django `Experience` model with the AI to help me plan the form and check that its fields matched the model. When I needed help, I asked follow-up questions and used `flutter test` and `flutter analyze` to check the changes.

### Tugas 9 AI Disclosure

While working on Tugas 9, I used ChatGPT 6 Luna to understand the assignment requirements and guide me through implementing the Experience API integration in the Flutter app. I always review its suggestions before trusting them.

#### Prompting Strategy

I shared the assignment PDF, relevant Flutter files, and the Django Experience model and serializer with the AI. I asked it to guide me through implementing the model, API client, list and detail screens, and authenticated form submission. I also asked it to analyze my work for errors, missing requirements, or changes outside the assignment scope. When errors came up, I asked it to help me find and fix them. I used `dart analyze` and GitHub Actions to check the changes.
