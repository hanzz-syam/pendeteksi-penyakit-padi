import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../core/image_ops.dart';
import '../glcm_svm_service.dart';
import '../image_loader.dart';
import '../mobilenet_service.dart';
import '../models/prediction.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/comparison_summary.dart';
import '../widgets/glcm_panel.dart';
import '../widgets/loading_card.dart';
import '../widgets/preview_card.dart';
import '../widgets/result_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.glcm, required this.cnn});

  final GlcmSvmService glcm;
  final MobileNetService cnn;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with AutomaticKeepAliveClientMixin {
  final _picker = ImagePicker();
  Uint8List? _imageBytes;
  String? _stage; // null = tidak sedang memproses
  ModelOutcome? _glcmResult;
  ModelOutcome? _cnnResult;
  bool _picking = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _recoverLostPhoto();
  }

  /// Android bisa menutup aplikasi saat kamera terbuka (RAM kecil).
  Future<void> _recoverLostPhoto() async {
    try {
      final lost = await _picker.retrieveLostData();
      final file = lost.file;
      if (file != null && mounted) await _analyze(file);
    } catch (_) {
      // Tidak ada data yang perlu dipulihkan.
    }
  }

  Future<void> _pick(ImageSource source) async {
    if (_picking || _stage != null) return;
    _picking = true;
    try {
      final file = await _picker.pickImage(source: source);
      if (file != null && mounted) await _analyze(file);
    } catch (e) {
      _showError('Tidak bisa mengambil gambar: $e');
    } finally {
      _picking = false;
    }
  }

  Future<void> _analyze(XFile file) async {
    setState(() {
      _imageBytes = null;
      _glcmResult = null;
      _cnnResult = null;
      _stage = 'Membaca citra…';
    });
    try {
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _imageBytes = bytes);
      final RgbImage image = await loadRgbImage(bytes);
      // Dijalankan bergantian agar waktu tiap model tidak saling mengganggu.
      _setStage('Mengekstrak tekstur GLCM + SVM…');
      final glcm = await widget.glcm.predict(image);
      _setStage('Menjalankan MobileNetV2…');
      final cnn = await widget.cnn.predict(image);
      if (!mounted) return;
      setState(() {
        _glcmResult = glcm;
        _cnnResult = cnn;
      });
    } catch (e) {
      _showError('Analisis gagal: $e');
    } finally {
      _setStage(null);
    }
  }

  void _setStage(String? stage) {
    if (mounted) setState(() => _stage = stage);
  }

  void _showError(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final glcm = _glcmResult;
    final cnn = _cnnResult;
    final demo = widget.glcm.status == ModelStatus.demo ||
        widget.cnn.status == ModelStatus.demo;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
      children: [
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            Pill('Mode perbandingan', icon: Icons.compare_rounded),
            Pill('Diproses di perangkat', icon: Icons.smartphone_rounded),
            Pill('Offline', icon: Icons.wifi_off_rounded),
          ],
        ),
        const SizedBox(height: 16),
        if (demo) ...[
          const SoftCard(
            color: AppColors.amberSoft,
            borderColor: Color(0xFFF0D9A8),
            padding: EdgeInsets.all(14),
            child: Row(
              children: [
                Icon(Icons.science_rounded, color: AppColors.amber),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Mode demo: file model belum lengkap di assets/. Hasil '
                    'bertanda SIMULASI bukan diagnosis.',
                    style: TextStyle(fontSize: 13),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
        ],
        PreviewCard(
          imageBytes: _imageBytes,
          busy: _stage != null,
          analyzed: glcm != null,
          onCamera: () => _pick(ImageSource.camera),
          onGallery: () => _pick(ImageSource.gallery),
        ),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 400),
          child: _stage != null
              ? Padding(
                  key: const ValueKey('loading'),
                  padding: const EdgeInsets.only(top: 16),
                  child: LoadingCard(stage: _stage!),
                )
              : glcm != null && cnn != null
                  ? _results(glcm, cnn)
                  : const SizedBox.shrink(),
        ),
      ],
    );
  }

  Widget _results(ModelOutcome glcm, ModelOutcome cnn) {
    final a = glcm.prediction;
    final b = cnn.prediction;
    final glcmCard = ResultCard(
      name: 'GLCM-SVM',
      subtitle: 'Fitur tekstur',
      icon: Icons.grid_on_rounded,
      accent: AppColors.glcm,
      soft: AppColors.glcmSoft,
      outcome: glcm,
    );
    final cnnCard = ResultCard(
      name: 'MobileNetV2',
      subtitle: 'Deep learning',
      icon: Icons.hub_rounded,
      accent: AppColors.cnn,
      soft: AppColors.cnnSoft,
      outcome: cnn,
    );

    return Column(
      key: const ValueKey('results'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionTitle('Hasil perbandingan'),
        LayoutBuilder(
          builder: (context, box) {
            // Layar sempit atau font besar: susun ke bawah.
            final stacked = box.maxWidth < 320 ||
                MediaQuery.textScalerOf(context).scale(10) > 13;
            if (stacked) {
              return Column(
                children: [glcmCard, const SizedBox(height: 12), cnnCard],
              );
            }
            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: glcmCard),
                  const SizedBox(width: 12),
                  Expanded(child: cnnCard),
                ],
              ),
            );
          },
        ),
        if (a != null && b != null) ...[
          const SectionTitle('Ringkasan komparasi'),
          ComparisonSummary(glcm: a, cnn: b),
        ],
        if (a != null) ...[
          const SectionTitle('Fitur tekstur GLCM (rata-rata sudut)'),
          GlcmPanel(features: a.glcmSummary),
        ],
      ],
    );
  }
}
