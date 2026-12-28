class DiseaseInfo {
  const DiseaseInfo({
    required this.key,
    required this.title,
    required this.subtitleId,
    required this.subtitleEn,
    required this.descriptionId,
    required this.descriptionEn,
    required this.solutionsId,
    required this.solutionsEn,
  });

  final String key;
  final String title;
  final String subtitleId;
  final String subtitleEn;
  final String descriptionId;
  final String descriptionEn;
  final List<String> solutionsId;
  final List<String> solutionsEn;

  static const List<DiseaseInfo> catalog = [
    DiseaseInfo(
      key: 'blast',
      title: 'Blast',
      subtitleId: 'Penyakit Blas · Pyricularia oryzae',
      subtitleEn: 'Rice Blast · Pyricularia oryzae',
      descriptionId:
          'Penyakit blas disebabkan oleh jamur Magnaporthe oryzae (Pyricularia oryzae) yang menyerang daun, batang, dan malai padi. Gejalanya berupa bercak berbentuk belah ketupat dengan pusat abu-abu keputihan dan tepi cokelat kemerahan.',
      descriptionEn:
          'Rice blast is caused by the fungus Magnaporthe oryzae, affecting leaves, stems, and panicles. Symptoms include diamond-shaped lesions with grayish-white centers and reddish-brown margins.',
      solutionsId: [
        'Gunakan varietas padi yang tahan penyakit blas',
        'Hindari pemupukan nitrogen berlebihan dan atur jarak tanam',
        'Gunakan fungisida berbahan aktif trisiklazol atau azoksistrobin sesuai anjuran',
      ],
      solutionsEn: [
        'Plant blast-resistant rice varieties',
        'Avoid excessive nitrogen fertilization and maintain proper spacing',
        'Apply recommended fungicides (e.g., tricyclazole or azoxystrobin) as directed',
      ],
    ),
    DiseaseInfo(
      key: 'bacterialblight',
      title: 'Bacterial Leaf Blight',
      subtitleId: 'Hawar Daun Bakteri · Xanthomonas oryzae',
      subtitleEn: 'Bacterial Leaf Blight · Xanthomonas oryzae',
      descriptionId:
          'Disebabkan oleh bakteri Xanthomonas oryzae pv. oryzae. Gejala awal berupa garis kebasahan di tepi atau ujung daun yang meluas, berubah kuning pucat, lalu mengering berwarna keabu-abuan.',
      descriptionEn:
          'Caused by Xanthomonas oryzae pv. oryzae bacteria. Early symptoms appear as water-soaked stripes along leaf margins or tips that turn pale yellow and dry out to grayish-white.',
      solutionsId: [
        'Gunakan benih sehat dan varietas tahan hawar daun bakteri',
        'Atur pengairan berselang (intermittent) dan hindari genangan terus-menerus',
        'Kurangi pupuk nitrogen berlebih dan tambahkan kalium secukupnya',
      ],
      solutionsEn: [
        'Use certified healthy seeds and resistant varieties',
        'Practice intermittent irrigation and avoid continuous deep flooding',
        'Reduce excess nitrogen and balance with potassium fertilizer',
      ],
    ),
    DiseaseInfo(
      key: 'brownspot',
      title: 'Brown Spot',
      subtitleId: 'Bercak Cokelat · Bipolaris oryzae',
      subtitleEn: 'Brown Spot · Bipolaris oryzae',
      descriptionId:
          'Disebabkan oleh jamur Bipolaris oryzae. Ditandai bercak bulat hingga oval berwarna cokelat tua pada daun, sering kali memiliki pusat lebih terang dan lingkaran kuning (halo) di tepinya.',
      descriptionEn:
          'Caused by the fungus Bipolaris oryzae. Characterized by circular to oval dark-brown spots on leaves, often with lighter centers and a yellow halo.',
      solutionsId: [
        'Lakukan pemupukan berimbang terutama unsur kalium (K) dan fosfor',
        'Gunakan benih bersih yang telah diberi perlakuan fungisida',
        'Perbaiki drainase dan sanitasi gulma di sekitar sawah',
      ],
      solutionsEn: [
        'Apply balanced fertilization, especially potassium (K) and phosphorus',
        'Use clean, fungicide-treated seeds before planting',
        'Improve field drainage and clear surrounding weeds',
      ],
    ),
    DiseaseInfo(
      key: 'tungro',
      title: 'Tungro',
      subtitleId: 'Penyakit Tungro · Virus RTBV & RTSV',
      subtitleEn: 'Rice Tungro · RTBV & RTSV Virus',
      descriptionId:
          'Penyakit virus yang ditularkan oleh wereng hijau (Nephotettix virescens). Daun berubah warna menjadi kuning hingga oranye dari ujung ke pangkal, pertumbuhan tanaman kerdil, dan anakan berkurang.',
      descriptionEn:
          'A viral disease transmitted by green leafhoppers (Nephotettix virescens). Leaves turn yellow to orange from tip to base, accompanied by stunted growth and reduced tillering.',
      solutionsId: [
        'Kendalikan vektor wereng hijau secara terpadu sejak awal tanam',
        'Cabut dan musnahkan tanaman yang terinfeksi berat agar tidak menular',
        'Lakukan tanam serempak dan gunakan varietas tahan tungro',
      ],
      solutionsEn: [
        'Control green leafhopper vectors early with integrated pest management',
        'Rogue and destroy severely infected plants to prevent spread',
        'Practice synchronous planting and use tungro-resistant varieties',
      ],
    ),
    DiseaseInfo(
      key: 'leafsmut',
      title: 'Leaf Smut',
      subtitleId: 'Gosong Daun · Entyloma oryzae',
      subtitleEn: 'Leaf Smut · Entyloma oryzae',
      descriptionId:
          'Disebabkan oleh jamur Entyloma oryzae. Muncul bintik-bintik hitam kecil bersudut yang sedikit menonjol dan tersebar di kedua sisi permukaan daun.',
      descriptionEn:
          'Caused by the fungus Entyloma oryzae. Appears as small, angular, slightly raised black spots scattered across both sides of the leaf.',
      solutionsId: [
        'Bersihkan sisa jerami dan tanaman terinfeksi setelah panen',
        'Hindari pemberian pupuk nitrogen yang terlalu tinggi',
        'Jaga sirkulasi udara dengan jarak tanam yang sesuai',
      ],
      solutionsEn: [
        'Remove infected crop residue and straw after harvest',
        'Avoid overly high nitrogen application',
        'Maintain good airflow with proper plant spacing',
      ],
    ),
    DiseaseInfo(
      key: 'healthy',
      title: 'Healthy',
      subtitleId: 'Daun Sehat · Tidak Terdeteksi Penyakit',
      subtitleEn: 'Healthy Leaf · No Disease Detected',
      descriptionId:
          'Daun padi tampak hijau merata, segar, dan tidak menunjukkan bercak, garis hawar, maupun perubahan warna kuning/oranye akibat infeksi patogen.',
      descriptionEn:
          'The rice leaf appears uniformly green and healthy without lesions, blight stripes, or viral discoloration.',
      solutionsId: [
        'Pertahankan pemantauan rutin kondisi daun setiap minggu',
        'Lanjutkan pemupukan berimbang dan pengairan sesuai fase tanam',
        'Jaga kebersihan pematang sawah dari gulma inang hama',
      ],
      solutionsEn: [
        'Continue weekly leaf health monitoring',
        'Maintain balanced fertilization and stage-appropriate irrigation',
        'Keep bunds clean from weeds that harbor pests',
      ],
    ),
  ];

  static DiseaseInfo find(String label) {
    final norm = label.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    for (final item in catalog) {
      if (item.key == norm ||
          item.title.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '') == norm) {
        return item;
      }
    }
    return DiseaseInfo(
      key: norm,
      title: label,
      subtitleId: 'Hasil klasifikasi daun padi',
      subtitleEn: 'Rice leaf classification result',
      descriptionId:
          'Terdeteksi kelas "$label". Periksa kondisi daun secara langsung untuk memastikan gejala di lapangan.',
      descriptionEn:
          'Detected class "$label". Inspect the leaf directly in the field to confirm symptoms.',
      solutionsId: const [
        'Lakukan pengamatan lanjutan pada rumpun padi di sekitarnya',
        'Konsultasikan dengan penyuluh pertanian setempat bila gejala meluas',
      ],
      solutionsEn: const [
        'Monitor neighboring rice plants for similar symptoms',
        'Consult local agricultural extension officers if symptoms spread',
      ],
    );
  }
}
