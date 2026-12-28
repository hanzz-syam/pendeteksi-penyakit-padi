import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../config.dart';
import '../data/disease_info.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class InfoPage extends StatefulWidget {
  const InfoPage({super.key, required this.appState});

  final AppState appState;

  @override
  State<InfoPage> createState() => _InfoPageState();
}

class _InfoPageState extends State<InfoPage> {
  late final Future<Map<String, dynamic>> _evaluation = _load();

  Future<Map<String, dynamic>> _load() async {
    try {
      return jsonDecode(await rootBundle.loadString(kEvaluationAsset))
          as Map<String, dynamic>;
    } catch (_) {
      return const {};
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.appState,
      builder: (context, _) {
        final isWide = MediaQuery.sizeOf(context).width >= 860;
        final isEn = widget.appState.isEnglish;
        final query = widget.appState.searchQuery.toLowerCase();
        final diseases = query.isEmpty
            ? DiseaseInfo.catalog
            : DiseaseInfo.catalog.where((item) {
                return item.title.toLowerCase().contains(query) ||
                    item.subtitleId.toLowerCase().contains(query) ||
                    item.subtitleEn.toLowerCase().contains(query) ||
                    item.descriptionId.toLowerCase().contains(query) ||
                    item.descriptionEn.toLowerCase().contains(query);
              }).toList();

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isWide ? 860 : 640),
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 4, 16, isWide ? 28 : 112),
              children: [
                SectionTitle(widget.appState
                    .tr('Informasi Penyakit Daun Padi', 'Rice Leaf Diseases')),
                if (diseases.isEmpty)
                  SoftCard(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Text(
                          widget.appState.tr(
                            'Tidak ada penyakit yang cocok dengan "$query".',
                            'No diseases match "$query".',
                          ),
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ),
                    ),
                  )
                else
                  for (final item in diseases) ...[
                    SoftCard(
                      padding: EdgeInsets.zero,
                      child: Material(
                        type: MaterialType.transparency,
                        child: ExpansionTile(
                          shape: const Border(),
                          collapsedShape: const Border(),
                          leading: Container(
                            width: 42,
                            height: 42,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.softSage.withValues(alpha: 0.85),
                              border: Border.all(
                                color: AppColors.glassBorder,
                                width: 1,
                              ),
                            ),
                            child: const Icon(
                              Icons.eco_rounded,
                              color: AppColors.primaryGreen,
                              size: 21,
                            ),
                          ),
                          title: Text(
                            item.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: AppColors.ink,
                            ),
                          ),
                          subtitle: Text(
                            isEn ? item.subtitleEn : item.subtitleId,
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.muted,
                            ),
                          ),
                          childrenPadding:
                              const EdgeInsets.fromLTRB(18, 0, 18, 18),
                          expandedCrossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Pill(widget.appState.tr(
                                'Penyebab & Gejala', 'Cause & Symptoms')),
                            const SizedBox(height: 8),
                            Text(
                              isEn ? item.descriptionEn : item.descriptionId,
                              style: const TextStyle(
                                color: AppColors.muted,
                                height: 1.45,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Pill(widget.appState.tr('Rekomendasi Pengobatan',
                                'Treatment Solutions')),
                            const SizedBox(height: 8),
                            for (final s in (isEn
                                ? item.solutionsEn
                                : item.solutionsId))
                              Padding(
                                padding: const EdgeInsets.only(bottom: 6),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.check_circle_rounded,
                                      size: 16,
                                      color: AppColors.primaryGreen,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        s,
                                        style: const TextStyle(
                                            color: AppColors.ink),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                SectionTitle(
                    widget.appState.tr('Evaluasi model', 'Model Evaluation')),
                FutureBuilder(
                  future: _evaluation,
                  builder: (context, snapshot) => _EvaluationTable(
                    data: snapshot.data ?? const {},
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  widget.appState.tr(
                    'Informasi bersifat umum. Konsultasikan dengan penyuluh pertanian sebelum mengambil tindakan.',
                    'Information is general. Consult local agricultural officers before taking action.',
                  ),
                  style: const TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _EvaluationTable extends StatelessWidget {
  const _EvaluationTable({required this.data});

  final Map<String, dynamic> data;

  num? _value(String model, String key) =>
      (data[model] as Map<String, dynamic>?)?[key] as num?;

  String _percent(num? v) =>
      v == null ? '—' : '${(v * 100).toStringAsFixed(2)}%';

  String _size(num? kb) => kb == null
      ? '—'
      : kb >= 1024
          ? '${(kb / 1024).toStringAsFixed(2)} MB'
          : '${kb.toStringAsFixed(1)} KB';

  @override
  Widget build(BuildContext context) {
    const metrics = [
      ('Akurasi', 'accuracy'),
      ('Precision', 'precision'),
      ('Recall', 'recall'),
      ('F1-Score', 'f1'),
      ('Ukuran model', 'size_kb'),
    ];
    final empty = _value('glcm_svm', 'accuracy') == null &&
        _value('mobilenetv2', 'accuracy') == null;

    Widget cell(
      String text, {
      bool head = false,
      Color? color,
      bool left = false,
    }) =>
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 13),
          child: Text(
            text,
            textAlign: left ? TextAlign.left : TextAlign.right,
            style: TextStyle(
              fontSize: head ? 12.5 : 13.5,
              color: color ?? AppColors.ink,
              fontWeight: head ? FontWeight.w800 : FontWeight.w600,
            ),
          ),
        );

    return SoftCard(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Table(
              columnWidths: const {
                0: FlexColumnWidth(1.15),
                1: FlexColumnWidth(),
                2: FlexColumnWidth(),
              },
              defaultVerticalAlignment: TableCellVerticalAlignment.middle,
              border: TableBorder(
                horizontalInside: BorderSide(
                  color: AppColors.primaryGreen.withValues(alpha: 0.10),
                ),
              ),
              children: [
                TableRow(
                  decoration: BoxDecoration(
                    color: AppColors.softSage.withValues(alpha: 0.55),
                  ),
                  children: [
                    cell('Metrik', head: true, left: true),
                    cell('GLCM-SVM', head: true, color: AppColors.glcm),
                    cell('MobileNetV2', head: true, color: AppColors.deepForest),
                  ],
                ),
                for (final (label, key) in metrics)
                  TableRow(children: [
                    cell(label, left: true, color: AppColors.muted),
                    for (final model in const ['glcm_svm', 'mobilenetv2'])
                      cell(key == 'size_kb'
                          ? _size(_value(model, key))
                          : _percent(_value(model, key))),
                  ]),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              empty
                  ? 'Belum diisi. Timpa assets/evaluation.json dengan hasil '
                      'ekspor dari Colab.'
                  : 'Rata-rata ${data['average'] ?? '-'} pada '
                      '${data['test_samples'] ?? '-'} data uji.',
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
