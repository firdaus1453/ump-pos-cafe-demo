# UMP POS - Mode F&B Cafe (Demo Pembelajaran & Handover Flutter)

Repositori ini merupakan proyek demo aplikasi Flutter **Point of Sale (POS) Mode F&B Cafe** berbasis arsitektur **Offline-First**. Proyek ini dirancang khusus sebagai objek studi kasus nyata agar pemilik usaha / pemegang modal dapat memahami struktur proyek Flutter, daftar package penting, manajemen konfigurasi rahasia (`.env`), alur penyimpanan data lokal vs server pusat, serta prosedur serah terima (handover) proyek menggunakan **Antigravity IDE**.

## 1. Struktur Folder Proyek

```text
ump_pos_cafe_demo/
├── .env.example                    # Template konfigurasi server & outlet (aman masuk GitHub)
├── .gitignore                      # Daftar file rahasia/build yang dilarang masuk GitHub
├── pubspec.yaml                    # Manifest proyek & daftar package (dependensi) Flutter
├── HANDOVER_CHECKLIST.md           # Daftar periksa standar serah terima proyek
├── android/                        # Konfigurasi build khusus Android (APK / AAB / Keystore)
├── ios/                            # Konfigurasi build khusus iOS / iPadOS (IPA / Signing)
├── windows/                        # Konfigurasi build khusus PC Windows (Kasir / Gudang)
├── web/                            # Konfigurasi build Web (pratinjau cepat di browser)
├── lib/                            # Seluruh kode sumber utama (bahasa Dart)
│   ├── main.dart                   # Titik masuk (entry point) aplikasi
│   ├── config/
│   │   └── app_config.dart         # Pembacaan konfigurasi environment & URL API pusat
│   ├── data/
│   │   └── seed_menu_data.dart     # Data master menu & meja lokal (mode Offline-First)
│   ├── models/
│   │   ├── menu_item.dart          # Struktur data menu, varian, dan topping
│   │   └── order_models.dart       # Struktur data keranjang, Open Bill, dan transaksi
│   ├── providers/
│   │   └── pos_provider.dart       # State Management (logika bisnis POS & antrean sinkron)
│   ├── services/
│   │   ├── local_storage_service.dart # Penyimpanan lokal perangkat (Offline-First)
│   │   └── api_sync_service.dart   # Pengiriman data HTTP REST API ke Backend Laravel / Go
│   ├── screens/
│   │   └── pos_home_screen.dart    # Halaman utama Kasir, Meja, dan Riwayat Sinkronisasi
│   ├── widgets/
│   │   ├── variant_dialog.dart     # Dialog pilihan suhu, ukuran, dan topping menu
│   │   ├── payment_dialog.dart     # Dialog pembayaran Tunai / QRIS / Kartu Debit
│   │   └── receipt_preview_dialog.dart # Pratinjau Tiket Dapur/Bar & Struk Thermal 58mm
│   └── utils/
│       └── currency_formatter.dart # Utilitas format Rupiah (IDR) dan waktu
└── test/                           # Pengujian otomatis untuk verifikasi kualitas kode
    ├── pos_provider_test.dart      # Pengujian logika Open Bill, pembayaran, & sinkronisasi
    └── widget_test.dart            # Pengujian tampilan layar utama aplikasi
```

## 2. Daftar Package Penting pada `pubspec.yaml`

| Package | Kategori | Fungsi di Dalam Proyek |
| --- | --- | --- |
| `provider` | State Management | Menghubungkan data & logika bisnis ke tampilan layar UI secara terstruktur. |
| `shared_preferences` | Penyimpanan Lokal | Menyimpan data Open Bill & antrean transaksi lokal (Offline-First). |
| `http` | Koneksi Backend API | Mengirim data transaksi JSON ke Web Dashboard Pusat (Laravel / Go). |
| `flutter_dotenv` | Konfigurasi Environment | Membaca pengaturan server (`API_BASE_URL`, kode cabang) tanpa hardcode. |
| `intl` | Lokalisasi & Format | Memformat angka ke mata uang Rupiah (Rp) dan format tanggal Indonesia. |
| `flutter_lints` | Kualitas Kode (Dev) | Memeriksa standar penulisan kode saat menjalankan `flutter analyze`. |

## 3. Cara Menjalankan Proyek di Antigravity IDE (Verifikasi Handover)

1. Unduh repositori dari GitHub:
   ```bash
   git clone https://github.com/firdaus1453/ump-pos-cafe-demo.git
   cd ump-pos-cafe-demo
   ```
2. Buka folder proyek di **Antigravity IDE** (`File > Open Folder...`).
3. Buka terminal terintegrasi di Antigravity IDE dan jalankan verifikasi perangkat:
   ```bash
   flutter doctor
   ```
4. Unduh seluruh package yang terdaftar di `pubspec.yaml`:
   ```bash
   flutter pub get
   ```
5. Periksa kebersihan kode dan jalankan pengujian otomatis:
   ```bash
   flutter analyze
   flutter test
   ```
6. Jalankan aplikasi demo di Chrome (atau perangkat Android / Desktop yang terhubung):
   ```bash
   flutter run -d chrome
   ```
7. Untuk membangun berkas instalasi Android (APK):
   ```bash
   flutter build apk --release
   ```

## 4. Catatan Keamanan Aset

File rahasia seperti `.env`, `android/key.properties`, `*.jks`, dan kredensial Firebase **tidak boleh diunggah ke GitHub**. Seluruh file tersebut sudah dikecualikan di `.gitignore` dan wajib disimpan oleh pemilik usaha di penyimpanan aman terpisah (Password Manager / brankas cloud milik perusahaan).
