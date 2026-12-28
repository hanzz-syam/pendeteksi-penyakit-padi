# PadiScan

Implementasi Metode GLCM-SVM dan MobileNetV2 pada Aplikasi Android untuk
Klasifikasi Penyakit Daun Padi.

## Struktur

    pubspec.yaml
    lib/
      main.dart                 aplikasi, AppBar, navigasi
      config.dart               kelas dan normalisasi (SESUAIKAN)
      glcm_svm_service.dart     pipeline GLCM-SVM
      mobilenet_service.dart    pipeline TFLite
      image_loader.dart         decode foto + rotasi EXIF
      core/                     resize, grayscale, GLCM, SVM, demo
      models/prediction.dart
      pages/                    Analisis, Info & Evaluasi
      widgets/                  kartu-kartu tampilan
      theme/app_theme.dart
    assets/                     letakkan model di sini
    colab/export_model.py       ekspor SVM, TFLite, metrik
    tool/setup_android.dart     penyesuaian Android otomatis

## Persiapan (sekali saja)

Butuh: Flutter 3.41 atau lebih baru, Android Studio (untuk Android SDK),
serta ekstensi "Flutter" di VS Code. Pastikan `flutter doctor` bersih pada
bagian Android.

Buka folder ini di VS Code, lalu di Terminal:

    flutter create --platforms=android --org id.ac.penelitian --project-name klasifikasi_padi .
    dart run tool/setup_android.dart
    flutter pub get

`flutter create` hanya menambahkan folder android/; file yang sudah ada tidak
ditimpa. Bila `dart run` gagal, gunakan `dart tool/setup_android.dart`.

## Menjalankan

HP: aktifkan Opsi Pengembang dan USB Debugging, sambungkan kabel.
Emulator: buat lewat Android Studio > Device Manager.

    flutter devices
    flutter run              # mode debug
    flutter run --release    # WAJIB untuk mencatat waktu (ms) penelitian

Catat waktu proses di HP asli, bukan emulator. Minimal Android 8.0.

## Export APK

    flutter build apk --release

Hasil: build/app/outputs/flutter-apk/app-release.apk

APK lebih kecil per arsitektur:

    flutter build apk --release --split-per-abi

APK ini ditandatangani dengan kunci debug bawaan template: bisa dipasang
langsung, tetapi untuk Play Store perlu keystore sendiri.

## Memasang model asli

1. Di Colab, upload `colab/export_model.py` dan ikuti petunjuk di bagian atasnya.
2. Salin `mobilenetv2_padi.tflite`, `svm_params.json`, `evaluation.json` ke `assets/`.
3. Sesuaikan `lib/config.dart`:
   - `kClassNames`: urutan sama dengan `class_names` saat training CNN.
   - `kMobileNetNormalization`: -1..1, 0..1, atau none.
4. Hentikan aplikasi lalu `flutter run` lagi.

Parameter GLCM (ukuran, jarak, sudut, level) ikut tersimpan di
svm_params.json, jadi tidak perlu diubah di Dart.

## Penting agar hasil HP sama dengan Colab

- SVM harus dilatih dengan fitur dari `extract_features()` di skrip ekspor.
  Bila pipeline training Anda berbeda (misalnya crop, segmentasi, atau
  augmentasi warna sebelum GLCM), pipeline di aplikasi harus disamakan.
- Uji 5 sampai 10 gambar yang sama di Colab dan di HP, bandingkan labelnya.
  Decoder JPEG dan resize TensorFlow bisa membuat selisih kecil.
- Model hanya mengenal 4 kelas. Foto yang bukan daun padi tetap akan diberi
  salah satu label tersebut.
