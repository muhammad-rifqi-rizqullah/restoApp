# 🍽️ RestoApp (Restaurant App)

RestoApp adalah aplikasi mobile berbasis Flutter yang memungkinkan pengguna untuk menjelajahi berbagai restoran, mencari restoran berdasarkan nama atau menu, melihat detail lengkap dan ulasan, serta menyimpan restoran favorit secara offline menggunakan SQLite. Aplikasi ini juga dilengkapi dengan fitur pengingat harian dan pengaturan tema.

## ✨ Fitur Utama
- **Daftar Restoran**: Menampilkan katalog restoran yang tersedia secara menarik.
- **Pencarian Restoran**: Mencari restoran berdasarkan nama atau menu dengan cepat dan responsif.
- **Detail & Ulasan**: Melihat deskripsi restoran, menu makanan & minuman, serta ulasan dari pelanggan.
- **Manajemen Favorit**: Menyimpan restoran ke daftar favorit secara luring (offline) menggunakan SQLite.
- **Notifikasi Harian**: Pengaturan pengingat (alarm) harian untuk memberikan rekomendasi restoran.
- **Tema Fleksibel**: Dukungan penuh untuk pergantian *Dark Mode* dan *Light Mode*.
- **State Management Responsif**: Menggunakan `Provider` untuk mengelola *state* yang efisien dan mulus.

## 🚀 Teknologi yang Digunakan
- **Framework Utama**: [Flutter](https://flutter.dev/)
- **Bahasa Pemrograman**: Dart
- **State Management**: Provider
- **Penyimpanan Lokal**: SQLite (via `database_helper.dart`)
- **Networking/API**: Komunikasi HTTP ke endpoint Restaurant API
- **Background Service & Notifikasi**: Layanan latar belakang dan notifikasi lokal (via `background_service.dart` dan `notification_helper.dart`)

## 📋 Prasyarat Instalasi
Sebelum menjalankan proyek ini, pastikan lingkungan pengembangan Anda telah memenuhi syarat berikut:
1. **Flutter SDK** (Versi stabil terbaru disarankan)
2. **Dart SDK** (Biasanya sudah termasuk dalam instalasi Flutter)
3. IDE (Integrated Development Environment) seperti [Android Studio](https://developer.android.com/studio) atau [Visual Studio Code](https://code.visualstudio.com/) dengan ekstensi Flutter & Dart terpasang.
4. Emulator Android/iOS atau perangkat fisik yang terhubung untuk keperluan *debugging*.

## 📂 Susunan Project
Proyek ini berpusat pada direktori `lib/` dengan arsitektur berbasis fitur dan utilitas:
```
```text?code_stdout&code_event_index=2
File README.md generated successfully.

```text
lib/
├── data/           # Layer data (Integrasi API & SQLite / Database Helper)
├── models/         # Model kelas data (Parsing JSON menjadi Object)
├── provider/       # State management menggunakan Provider untuk mengatur logika bisnis
├── screens/        # Antarmuka UI tiap halaman (Home, Detail, Favorit, Pencarian, Pengaturan)
├── theme/          # Konfigurasi desain visual & tema aplikasi (App Theme)
├── utils/          # Kelas utilitas (Background service, Notifikasi lokal)
├── widgets/        # Komponen UI yang dapat digunakan kembali (seperti Restaurant Card)
└── main.dart       # Titik awal masuk aplikasi (Entry point)
```

## 💻 Contoh Penggunaan / Instalasi
Ikuti langkah-langkah di bawah ini untuk menjalankan aplikasi di perangkat lokal Anda:

1. **Clone repositori ini**
   ```bash
   git clone [https://github.com/muhammad-rifqi-rizqullah/restoapp.git](https://github.com/muhammad-rifqi-rizqullah/restoapp.git)
   cd restoapp
   ```

2. **Unduh seluruh dependensi**
   ```bash
   flutter pub get
   ```

3. **Jalankan aplikasi**
   Pastikan emulator sudah berjalan atau perangkat fisik telah terhubung, lalu ketik perintah:
   ```bash
   flutter run
   ```

## 🤝 Kontribusi
Kontribusi Anda sangat diterima untuk mengembangkan proyek ini lebih jauh! Anda dapat berkontribusi dengan cara:
1. Lakukan **Fork** pada repositori ini.
2. Buat *branch* fitur Anda (`git checkout -b fitur-keren-anda`).
3. Lakukan *commit* pada perubahan Anda (`git commit -m 'Menambahkan fitur keren'`).
4. *Push* ke *branch* asal (`git push origin fitur-keren-anda`).
5. Buat sebuah **Pull Request** baru.
