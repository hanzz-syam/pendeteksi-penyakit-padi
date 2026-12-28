import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../config.dart';
import '../core/image_ops.dart';
import '../data/disease_info.dart';
import '../glcm_svm_service.dart';
import '../image_loader.dart';
import '../mobilenet_service.dart';
import '../models/prediction.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/comparison_summary.dart';
import '../widgets/glcm_panel.dart';
import '../widgets/liquid_glass.dart';
import '../widgets/loading_card.dart';
import '../widgets/preview_card.dart';
import '../widgets/result_card.dart';

class DetectionPage extends StatefulWidget {
  const DetectionPage({
    super.key,
    required this.glcm,
    required this.cnn,
    required this.appState,
    this.initialRecord,
  });

  final GlcmSvmService glcm;
  final MobileNetService cnn;
  final AppState appState;
  final DetectionRecord? initialRecord;

  @override
  State<DetectionPage> createState() => _DetectionPageState();
}

class _DetectionPageState extends State<DetectionPage> {
  final _picker = ImagePicker();
  Uint8List? _imageBytes;
  String? _stage;
  ModelOutcome? _glcmResult;
  ModelOutcome? _cnnResult;
  bool _picking = false;

  @override
  void initState() {
    super.initState();
    final rec = widget.initialRecord;
    if (rec != null) {
      _imageBytes = rec.imageBytes;
      _glcmResult = rec.glcmOutcome;
      _cnnResult = rec.cnnOutcome;
    } else {
      _recoverLostPhoto();
    }
  }

  Future<void> _recoverLostPhoto() async {
    try {
      final lost = await _picker.retrieveLostData();
      final file = lost.file;
      if (file != null && mounted) await _analyze(file);
    } catch (_) {}
  }

  Future<void> _pick(ImageSource source) async {
    if (_picking || _stage != null) return;
    _picking = true;
    try {
      final file = await _picker.pickImage(source: source);
      if (file != null && mounted) await _analyze(file);
    } catch (e) {
      _showSnack(widget.appState.tr(
        'Tidak bisa mengambil gambar: $e',
        'Could not pick image: $e',
      ));
    } finally {
      _picking = false;
    }
  }

  Future<void> _analyze(XFile file) async {
    setState(() {
      _imageBytes = null;
      _glcmResult = null;
      _cnnResult = null;
      _stage = widget.appState.tr('Membaca citra…', 'Reading image…');
    });
    try {
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      setState(() => _imageBytes = bytes);
      final RgbImage image = await loadRgbImage(bytes);
      _setStage(widget.appState.tr(
        'Mengekstrak tekstur GLCM + SVM…',
        'Extracting GLCM texture + SVM…',
      ));
      final glcm = await widget.glcm.predict(image);
      _setStage(widget.appState.tr(
        'Menjalankan MobileNetV2…',
        'Running MobileNetV2…',
      ));
      final cnn = await widget.cnn.predict(image);
      if (!mounted) return;
      setState(() {
        _glcmResult = glcm;
        _cnnResult = cnn;
      });
      final primary = _pickPrimaryPrediction(glcm, cnn);
      if (primary != null) {
        widget.appState.addHistory(
          DetectionRecord(
            id: DateTime.now().microsecondsSinceEpoch.toString(),
            timestamp: DateTime.now(),
            imageBytes: bytes,
            glcmOutcome: glcm,
            cnnOutcome: cnn,
            primaryLabel: primary.label,
            primaryConfidence: primary.confidence,
          ),
        );
      }
    } catch (e) {
      _showSnack(
          widget.appState.tr('Analisis gagal: $e', 'Analysis failed: $e'));
    } finally {
      _setStage(null);
    }
  }

  Prediction? _pickPrimaryPrediction(ModelOutcome glcm, ModelOutcome cnn) {
    final cnnPred = cnn.prediction;
    final glcmPred = glcm.prediction;
    if (cnnPred != null && !cnnPred.isDemo) return cnnPred;
    if (glcmPred != null && !glcmPred.isDemo) return glcmPred;
    return cnnPred ?? glcmPred;
  }

  void _resetDetection() {
    setState(() {
      _imageBytes = null;
      _glcmResult = null;
      _cnnResult = null;
      _stage = null;
    });
  }

  Future<void> _shareResult(DiseaseInfo info, Prediction primary) async {
    final pct = (primary.confidence * 100).toStringAsFixed(1);
    final solutions = (widget.appState.isEnglish
            ? info.solutionsEn
            : info.solutionsId)
        .map((s) => '- $s')
        .join('\n');
    final text =
        'PadiScan - ${widget.appState.tr('Hasil Deteksi', 'Detection Result')}\n'
        '${widget.appState.tr('Penyakit', 'Disease')}: ${info.title}\n'
        '${widget.appState.tr('Tingkat Kepercayaan', 'Confidence')}: $pct%\n'
        '${widget.appState.tr('Solusi', 'Solutions')}:\n$solutions';
    await Clipboard.setData(ClipboardData(text: text));
    _showSnack(widget.appState.tr(
      'Hasil deteksi disalin ke clipboard (siap dibagikan).',
      'Detection result copied to clipboard (ready to share).',
    ));
  }

  void _setStage(String? stage) {
    if (mounted) setState(() => _stage = stage);
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final glcm = _glcmResult;
    final cnn = _cnnResult;
    final demo = widget.glcm.status == ModelStatus.demo ||
        widget.cnn.status == ModelStatus.demo;
    final primary = (glcm != null && cnn != null)
        ? _pickPrimaryPrediction(glcm, cnn)
        : null;

    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final hasResult = glcm != null && cnn != null && primary != null;
        return LiquidBackground(
          child: Scaffold(
            body: SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 640),
                        child: GlassSurface(
                          borderRadius: 20,
                          blur: 24,
                          opacity: 0.64,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 6,
                          ),
                          child: Row(
                            children: [
                              GlassIconButton(
                                icon: Icons.arrow_back_rounded,
                                onPressed: () => Navigator.of(context).pop(),
                                size: 38,
                              ),
                              Expanded(
                                child: Text(
                                  hasResult
                                      ? widget.appState.tr(
                                          'Hasil Deteksi', 'Detection Result')
                                      : widget.appState.tr('Deteksi Penyakit',
                                          'Disease Detection'),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 16.5,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 38),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 600),
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(16, 10, 16, 32),
                          children: [
                            if (demo) ...[
                              SoftCard(
                                color: const Color(0xFFFFF4D8),
                                opacity: 0.68,
                                padding: const EdgeInsets.all(12),
                                child: Row(
                                  children: [
                                    const Icon(Icons.science_outlined,
                                        color: AppColors.amber, size: 20),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        widget.appState.tr(
                                          'Mode demo aktif pada model yang belum tersedia di perangkat.',
                                          'Demo mode active for models unavailable on this platform.',
                                        ),
                                        style: const TextStyle(
                                          fontSize: 12.5,
                                          color: AppColors.ink,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 12),
                            ],
                            PreviewCard(
                              imageBytes: _imageBytes,
                              busy: _stage != null,
                              analyzed: glcm != null,
                              onCamera: () => _pick(ImageSource.camera),
                              onGallery: () => _pick(ImageSource.gallery),
                            ),
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 320),
                              child: _stage != null
                                  ? Padding(
                                      key: const ValueKey('loading'),
                                      padding: const EdgeInsets.only(top: 16),
                                      child: LoadingCard(stage: _stage!),
                                    )
                                  : hasResult
                                      ? _buildResultSection(glcm, cnn, primary)
                                      : const SizedBox.shrink(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildResultSection(
      ModelOutcome glcm, ModelOutcome cnn, Prediction primary) {
    final info = DiseaseInfo.find(primary.label);
    final pct = (primary.confidence * 100).toStringAsFixed(1);
    final isEn = widget.appState.isEnglish;
    final solutions = isEn ? info.solutionsEn : info.solutionsId;
    final a = glcm.prediction;
    final b = cnn.prediction;

    return Column(
      key: const ValueKey('result-view'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 16),
        // Kartu Utama Hasil Deteksi bergaya Liquid Emerald Glass
        GlassSurface(
          borderRadius: 26,
          blur: 22,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFFDDF6E3).withValues(alpha: 0.78),
              const Color(0xFFC5EED2).withValues(alpha: 0.56),
            ],
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.84),
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(color: AppColors.glassBorder),
                    ),
                    child: const Icon(
                      Icons.eco_rounded,
                      size: 28,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          info.title,
                          style: const TextStyle(
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        Text(
                          isEn ? info.subtitleEn : info.subtitleId,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      const Color(0xFF4BE07A).withValues(alpha: 0.88),
                      const Color(0xFF1DB863).withValues(alpha: 0.88),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: Colors.white.withValues(alpha: 0.75),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      widget.appState
                          .tr('Tingkat Kepercayaan', 'Confidence Level'),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      '$pct%',
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
              if (primary.confidence < kLowConfidence) ...[
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.amberSoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: AppColors.amber.withValues(alpha: 0.32),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline_rounded,
                        size: 17,
                        color: AppColors.amber,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          widget.appState.tr(
                            'Keyakinan rendah. Foto 1 helai daun dari dekat dengan cahaya cukup.',
                            'Low confidence. Photo 1 leaf up close with good lighting.',
                          ),
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.ink,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 14),
        SoftCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.appState.tr('Deskripsi', 'Description'),
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                isEn ? info.descriptionEn : info.descriptionId,
                style: const TextStyle(height: 1.48, color: AppColors.muted),
              ),
              const SizedBox(height: 16),
              Text(
                widget.appState
                    .tr('Solusi & Pengobatan', 'Treatment Solutions'),
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.w800,
                  color: AppColors.ink,
                ),
              ),
              const SizedBox(height: 8),
              for (final s in solutions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.check_circle_rounded,
                        size: 18,
                        color: AppColors.primaryGreen,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s,
                          style: const TextStyle(
                            height: 1.38,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: GlassSecondaryButton(
                onPressed: _resetDetection,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.refresh_rounded, size: 19),
                    const SizedBox(width: 8),
                    Text(widget.appState.tr('Deteksi Ulang', 'Detect Again')),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: GlassPrimaryButton(
                onPressed: () => _shareResult(info, primary),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.share_rounded, size: 18),
                    const SizedBox(width: 8),
                    Text(widget.appState.tr('Bagikan', 'Share')),
                  ],
                ),
              ),
            ),
          ],
        ),
        if (widget.appState.showModelComparison) ...[
          SectionTitle(
              widget.appState.tr('Perbandingan Model AI', 'AI Model Comparison')),
          LayoutBuilder(
            builder: (context, box) {
              final glcmCard = ResultCard(
                name: 'GLCM-SVM',
                subtitle:
                    widget.appState.tr('Fitur tekstur', 'Texture features'),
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
              if (box.maxWidth < 320) {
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
            SectionTitle(widget.appState
                .tr('Ringkasan komparasi', 'Comparison summary')),
            ComparisonSummary(glcm: a, cnn: b),
          ],
          if (a != null) ...[
            SectionTitle(widget.appState.tr(
                'Fitur tekstur GLCM (rata-rata sudut)',
                'GLCM texture features (angle mean)')),
            GlcmPanel(features: a.glcmSummary),
          ],
        ],
      ],
    );
  }
}
