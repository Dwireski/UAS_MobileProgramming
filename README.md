# Dapur Dunia (Versi 2.0.0)

Aplikasi katalog resep makanan dunia dan utilitas dapur berbasis Flutter yang mengambil data secara dinamis dari [TheMealDB API](https://www.themealdb.com/api.php).

Proyek ini dikembangkan untuk Ujian Akhir Semester (UAS) mata kuliah Pemrograman Mobile, Praktikum Mobile Programming Kelas G, sebagai lanjutan dari proyek UTS.

## Deskripsi Singkat

Dapur Dunia membantu pengguna menemukan ide masakan dari berbagai negara, menyimpan resep favorit, menyiapkan daftar bahan belanja, memutar video tutorial resep, hingga mengatur timer memasak dan pengingat harian. Seluruh data resep berasal dari API publik TheMealDB tanpa API key sehingga selalu menampilkan data terbaru dari server.

## Fitur Utama

- **Navigasi 4 tab utama**: Beranda, Jelajah, Favorit, dan Belanja dengan badge status langsung.
- **Beranda & pencarian**: filter kategori masakan, pencarian resep berdasarkan nama, saran menu sesuai waktu makan, banner timer aktif, dan resep acak.
- **Jelajah**: menelusuri resep berdasarkan negara asal atau bahan utama (dilengkapi saran otomatis bahan).
- **Detail resep**: foto hidangan dengan transisi `Hero`, daftar bahan beserta takaran, pop-up pilihan bahan ke daftar belanja, checklist langkah memasak interaktif, serta pemutar video tutorial YouTube di dalam aplikasi (`Tap-to-Play`) maupun tautan eksternal.
- **Favorit**: menyimpan resep favorit secara permanen di perangkat dengan filter kategori.
- **Daftar Belanja**: menambah bahan dari resep atau input manual, ceklis item, progres persentase belanja, geser untuk hapus, dan pembersihan item yang sudah dibeli.
- **Timer Masak**: berjalan di latar belakang, dilengkapi preset durasi, penyesuaian waktu, dan notifikasi saat waktu habis.
- **Pengaturan**: pilihan tema terang/gelap/sistem dan pengingat masak harian terjadwal.

## Teknologi dan Package

| Teknologi / Package | Kegunaan |
|---|---|
| Flutter dan Dart (Material 3) | Kerangka kerja dan bahasa pemrograman aplikasi |
| [`http`](https://pub.dev/packages/http) | Permintaan HTTP GET ke TheMealDB API |
| [`shared_preferences`](https://pub.dev/packages/shared_preferences) | Penyimpanan lokal permanen untuk favorit, belanja, tema, dan pengingat |
| [`flutter_local_notifications`](https://pub.dev/packages/flutter_local_notifications) & [`timezone`](https://pub.dev/packages/timezone) | Notifikasi lokal terjadwal untuk timer masak dan pengingat harian |
| [`google_fonts`](https://pub.dev/packages/google_fonts) | Tipografi `Newsreader` dan `Plus Jakarta Sans` |
| [`youtube_player_iframe`](https://pub.dev/packages/youtube_player_iframe) & [`url_launcher`](https://pub.dev/packages/url_launcher) | Pemutaran video tutorial resep di dalam aplikasi dan cadangan buka di YouTube |
| `flutter_lints` & `flutter_test` (dev) | Analisis kode statis dan pengujian unit/widget |
| TheMealDB API | Sumber data resep, kategori, negara, dan bahan |

## Struktur Folder

```text
lib/
├── main.dart                              # Titik masuk aplikasi
├── models/
│   ├── meal.dart                          # Model Meal dan Ingredient
│   ├── meal_category.dart                 # Model MealCategory
│   └── shopping_item.dart                 # Model ShoppingItem
├── services/
│   ├── meal_api_service.dart              # Permintaan HTTP ke TheMealDB API
│   └── notification_service.dart          # Penjadwalan notifikasi lokal
├── state/
│   ├── app_state.dart                     # State global (favorit, belanja, tema, pengingat)
│   └── cooking_timer_controller.dart      # Pengendali timer masak
├── theme/
│   └── app_theme.dart                     # Palet dan tipografi terang/gelap
├── utils/
│   ├── format.dart                        # Pemformatan waktu dan durasi
│   └── meal_time.dart                     # Saran menu berdasarkan jam makan
├── screens/
│   ├── welcome_screen.dart                # Layar sambutan awal
│   ├── main_shell.dart                    # Kerangka navigasi bawah 4 tab
│   ├── home_screen.dart                   # Beranda, pencarian, kategori, resep pilihan
│   ├── explore_screen.dart                # Jelajah berdasarkan negara & bahan
│   ├── detail_screen.dart                 # Detail resep & pop-up seleksi bahan
│   ├── favorites_screen.dart              # Daftar resep favorit
│   ├── shopping_list_screen.dart          # Daftar belanja
│   ├── timer_screen.dart                  # Timer masak
│   ├── settings_screen.dart               # Pengaturan tema & pengingat
│   └── about_screen.dart                  # Informasi aplikasi & riwayat versi
└── widgets/
    ├── editorial_header.dart              # AppBar utama aplikasi
    ├── error_view.dart                    # Tampilan status error
    ├── loading_view.dart                  # Tampilan status memuat data
    ├── meal_card.dart                     # Kartu resep
    ├── meal_grid.dart                     # Grid responsif kartu resep
    ├── meal_image.dart                    # Gambar jaringan dengan shimmer & fallback
    ├── motion_widgets.dart                # Pembantu transisi, Hero, pegas, & counter
    ├── recipe_video_card.dart             # Kartu pemutar video tutorial YouTube
    └── timer_banner.dart                  # Banner status timer di Beranda
test/
├── app_state_test.dart
├── cooking_timer_controller_test.dart
├── format_test.dart
├── meal_api_service_explore_test.dart
├── meal_api_service_test.dart
├── meal_model_test.dart
├── meal_time_test.dart
├── motion_interaction_test.dart
└── recipe_video_card_test.dart
```

## Endpoint API yang Digunakan

Base URL: `https://www.themealdb.com/api/json/v1/1`

| Endpoint | Fungsi |
|---|---|
| `/categories.php` | Daftar kategori resep |
| `/list.php?a=list` | Daftar negara asal masakan |
| `/list.php?i=list` | Daftar nama bahan untuk saran pencarian |
| `/filter.php?c={kategori}` | Daftar resep pada satu kategori |
| `/filter.php?a={negara}` | Daftar resep berdasarkan negara |
| `/filter.php?i={bahan}` | Daftar resep berdasarkan bahan utama |
| `/search.php?s={kata kunci}` | Pencarian resep berdasarkan nama |
| `/lookup.php?i={id}` | Detail lengkap satu resep |
| `/random.php` | Satu resep acak |

## Langkah Menjalankan Aplikasi

1. Pastikan [Flutter SDK](https://docs.flutter.dev/get-started/install) sudah terpasang, lalu periksa dengan `flutter doctor`.
2. Clone repositori ini:
   ```bash
   git clone https://github.com/Dwireski/UAS_MobileProgramming.git
   cd UAS_MobileProgramming
   ```
3. Unduh dependensi:
   ```bash
   flutter pub get
   ```
4. Jalankan analisis dan pengujian:
   ```bash
   flutter analyze
   flutter test
   ```
5. Hubungkan perangkat Android atau jalankan emulator, lalu jalankan aplikasi:
   ```bash
   flutter run
   ```

Aplikasi memerlukan koneksi internet karena seluruh data resep diambil dari API. Notifikasi terjadwal dikonfigurasi untuk Android (izin dan receiver di `AndroidManifest.xml`, serta core library desugaring di `build.gradle.kts`).

## Pengembang

- Nama: Dwi Ahmad Reski
- NIM: 240605110245
- Program Studi Teknik Informatika

## Riwayat Pengembangan

- **Versi 1.0.0 (UTS)**: Beranda, filter kategori, pencarian resep, resep acak, detail resep, dan penanganan kondisi loading/error/empty dengan `FutureBuilder`.
- **Versi 2.0.0 (UAS)**: Navigasi bawah 4 tab, halaman Jelajah (negara & bahan), penyimpanan Favorit & Daftar Belanja lokal, Timer Masak latar belakang dengan notifikasi, pemutar video tutorial hybrid, tema terang/gelap, pengingat masak harian, dan layar Tentang.
