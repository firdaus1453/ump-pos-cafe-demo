# Checklist Serah Terima (Handover) Proyek Aplikasi Flutter

Dokumen ringkas ini digunakan oleh pemilik usaha (Project Owner) saat menerima hasil pengembangan aplikasi Flutter dari developer agar operasional dan pengembangan lanjutan tetap berada dalam kendali pemilik usaha.

## A. Kepemilikan Akun & Akses Utama (Wajib Atas Nama Pemilik Usaha)
- [ ] Email resmi perusahaan sebagai pemilik utama (Root Owner) seluruh layanan.
- [ ] GitHub Organization milik perusahaan (developer hanya sebagai Collaborator/Maintainer).
- [ ] Akun server / Cloud / VPS / cPanel untuk Web Dashboard Pusat & Database.
- [ ] Akun Registrar Domain & DNS (misal Cloudflare).
- [ ] Akun Google Play Console & Apple Developer Account.
- [ ] Akun layanan pihak ketiga (Firebase, Payment Gateway, WhatsApp API, dll.).

## B. Aset Kode Sumber & Konfigurasi
- [ ] Seluruh kode terbaru sudah di-push ke branch `main` pada GitHub perusahaan.
- [ ] Tidak ada file rahasia (`.env`, password database, API key, keystore) di dalam riwayat Git.
- [ ] File `.env.example` tersedia dan lengkap menjelaskan seluruh variabel konfigurasi.
- [ ] Versi Flutter & Dart SDK yang digunakan tercatat jelas di `pubspec.yaml` dan `README.md`.

## C. Kunci Rilis Aplikasi (Kritis untuk Update Play Store / App Store)
- [ ] File Android Keystore (`.jks` atau `.keystore`) diserahkan secara aman (offline/terenkripsi).
- [ ] File `android/key.properties` berisi `storePassword`, `keyPassword`, dan `keyAlias` tersimpan di Password Manager perusahaan.
- [ ] Sertifikat & Provisioning Profile Apple (atau akses App Store Connect Admin) diverifikasi aktif.

## D. Verifikasi Teknis di Laptop Baru (Clean Machine Test di Antigravity IDE)
- [ ] `git clone` dari repo perusahaan berhasil tanpa error.
- [ ] `flutter pub get` mengunduh seluruh package tanpa error versi.
- [ ] `flutter analyze` selesai dengan 0 error.
- [ ] `flutter test` seluruh test lulus.
- [ ] `flutter run` berhasil menjalankan aplikasi dan terhubung ke server staging/produksi.
- [ ] `flutter build apk --release` atau `flutter build appbundle --release` berhasil menghasilkan berkas rilis.
