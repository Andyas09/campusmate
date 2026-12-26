# CampusMate

Aplikasi asisten mahasiswa berbasis **Flutter** untuk mengelola jadwal kuliah, kalender akademik, tugas, catatan perkuliahan, dan notifikasi pengingat dalam satu aplikasi. Data disimpan secara lokal di perangkat (offline-first, tanpa server).

## Fitur

- **Beranda:** sapaan, statistik tugas, kuliah hari ini, dan 3 tugas paling mendesak.
- **Jadwal & Kalender Akademik:** tampilan mingguan (Senin–Sabtu) dan kalender interaktif; CRUD jadwal dan agenda akademik.
- **Tugas:** CRUD, status (Belum/Sedang Dikerjakan/Selesai), filter status dan mata kuliah, indikator deadline (< 24 jam dan terlewat).
- **Catatan:** CRUD, pencarian judul/isi, filter per mata kuliah, dan waktu pembaruan terakhir.
- **Notifikasi lokal:** pengingat tugas (H-1 dan 2 jam sebelum deadline) dan pengingat kelas (20 menit sebelumnya); otomatis dibatalkan saat tugas selesai atau dihapus.
- Mode terang dan gelap (Material 3).

## Teknologi

Flutter 3.44 / Dart 3.12, `provider`, `shared_preferences`, `flutter_local_notifications`, `timezone`, `table_calendar`, `intl`, `google_fonts`, `uuid`.

## Unduh Aplikasi (APK Android)

1. Buka halaman **Releases**: https://github.com/Andyas09/campusmate/releases
2. Pilih rilis terbaru, lalu unduh berkas **`app-release.apk`** pada bagian *Assets*.
3. Salin berkas ke ponsel Android (versi 8.0 atau lebih baru), lalu buka.
4. Jika diminta, izinkan **Instal dari sumber tidak dikenal** untuk aplikasi yang Anda pakai (peramban atau pengelola berkas).
5. Ketuk **Instal**, lalu buka CampusMate dan izinkan notifikasi.

> **Catatan:** APK belum dipublikasikan pada repositori ini. Jika halaman Releases masih kosong, bangun sendiri dengan langkah di bawah.

## Build Sendiri dari Kode Sumber

Prasyarat: [Flutter SDK](https://docs.flutter.dev/get-started/install), Android SDK dengan lisensi sudah diterima (`flutter doctor --android-licenses`).

```bash
git clone https://github.com/Andyas09/campusmate.git
cd campusmate
flutter pub get
flutter run                    # jalankan di emulator/perangkat
flutter build apk --release    # hasil: build/app/outputs/flutter-apk/app-release.apk
```

## Pengujian

```bash
flutter analyze
flutter test
```

## Struktur Proyek

```text
lib/
├── main.dart
├── core/        (theme, services: cache & notifikasi, utils)
├── models/      (schedule, task, note, academic_event)
├── providers/   (schedule, task, note)
└── screens/     (home, schedule, tasks, notes)
laporan/         (laporan Final Project)
```

## Lisensi

Proyek untuk keperluan akademik (Final Project Pemrograman Mobile).
