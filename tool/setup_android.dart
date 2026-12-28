// Menyesuaikan folder android/ hasil `flutter create`.
// Jalankan sekali dari root proyek:  dart run tool/setup_android.dart
// (atau: dart tool/setup_android.dart)
import 'dart:io';

void main() {
  var gradle = File('android/app/build.gradle.kts');
  if (!gradle.existsSync()) gradle = File('android/app/build.gradle');
  if (!gradle.existsSync()) {
    stderr.writeln('Folder android/ belum ada. Jalankan flutter create dulu.');
    exit(1);
  }

  // 1) tflite_flutter mensyaratkan minSdk 26 (Android 8.0).
  var text = gradle.readAsStringSync();
  final minSdk = RegExp(r'(minSdk(?:Version)?)(\s*=\s*|\s+)[\w.]+');
  if (!minSdk.hasMatch(text)) {
    stderr.writeln('Baris minSdk tidak ditemukan; ubah manual menjadi 26.');
    exit(1);
  }
  text = text.replaceFirstMapped(minSdk, (m) => '${m[1]}${m[2]}26');
  gradle.writeAsStringSync(text);
  stdout.writeln('minSdk = 26');

  // 2) Aturan R8 agar build release tidak gagal pada kelas GPU delegate.
  final rules = File('android/app/proguard-rules.pro');
  const keep = '-keep class org.tensorflow.lite.** { *; }\n'
      '-dontwarn org.tensorflow.lite.**\n';
  final current = rules.existsSync() ? rules.readAsStringSync() : '';
  if (!current.contains('org.tensorflow.lite')) {
    rules.writeAsStringSync('$current$keep');
  }
  stdout.writeln('proguard-rules.pro diperbarui');

  // 3) Nama aplikasi di launcher.
  final manifest = File('android/app/src/main/AndroidManifest.xml');
  manifest.writeAsStringSync(manifest.readAsStringSync().replaceFirst(
      RegExp(r'android:label="[^"]*"'), 'android:label="PadiScan"'));
  stdout.writeln('Nama aplikasi = PadiScan');
}
