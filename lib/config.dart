/// SEMUA PENGATURAN YANG HARUS DICOCOKKAN DENGAN COLAB.
library;

/// Urutan kelas output MobileNetV2. HARUS sama persis dengan
/// `train_ds.class_names` / `class_indices` di Colab.
/// Keras mengurutkan nama folder secara alfabetis, jadi ini urutan default.
/// (Urutan kelas SVM dibaca otomatis dari svm_params.json.)
const List<String> kClassNames = [
  'Bacterialblight',
  'Blast',
  'Brownspot',
  'Tungro',
];

enum PixelNormalization {
  /// x / 127.5 - 1  (tf.keras.applications.mobilenet_v2.preprocess_input)
  minusOneToOne,

  /// x / 255  (rescale=1./255)
  zeroToOne,

  /// 0..255 apa adanya (layer preprocessing sudah ada DI DALAM model)
  none,
}

const PixelNormalization kMobileNetNormalization =
    PixelNormalization.none;

/// Jumlah thread CPU untuk TFLite.
const int kTfliteThreads = 4;

/// Di bawah nilai ini aplikasi menampilkan peringatan keyakinan rendah.
const double kLowConfidence = 0.60;

const String kModelAsset = 'assets/mobilenetv2_padi.tflite';
const String kSvmAsset = 'assets/svm_params.json';
const String kEvaluationAsset = 'assets/evaluation.json';

/// Aset logo & foto latar padi di folder assets/.
const String kLogoAsset = 'assets/logo_padi.webp';
const String kHeroBgAsset = 'assets/gambar.webp';
