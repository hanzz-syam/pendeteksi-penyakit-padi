import 'package:flutter/material.dart';

import '../data/disease_info.dart';
import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/liquid_glass.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({
    super.key,
    required this.appState,
    required this.onOpenRecord,
    required this.onStartDetection,
  });

  final AppState appState;
  final void Function(DetectionRecord record) onOpenRecord;
  final VoidCallback onStartDetection;

  String _formatTime(DateTime dt) {
    String two(int v) => v.toString().padLeft(2, '0');
    return '${two(dt.day)}/${two(dt.month)}/${dt.year} · ${two(dt.hour)}:${two(dt.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final isWide = MediaQuery.sizeOf(context).width >= 860;
        final query = appState.searchQuery.toLowerCase();
        final allItems = appState.history;
        final items = query.isEmpty
            ? allItems
            : allItems.where((rec) {
                final info = DiseaseInfo.find(rec.primaryLabel);
                return info.title.toLowerCase().contains(query) ||
                    info.subtitleId.toLowerCase().contains(query) ||
                    info.subtitleEn.toLowerCase().contains(query);
              }).toList();

        if (allItems.isEmpty) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: EdgeInsets.fromLTRB(24, 24, 24, isWide ? 28 : 112),
                child: SoftCard(
                  padding: const EdgeInsets.all(28),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 68,
                        height: 68,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.softSage.withValues(alpha: 0.85),
                          border: Border.all(
                            color: AppColors.glassBorder,
                            width: 1.2,
                          ),
                        ),
                        child: const Icon(
                          Icons.history_rounded,
                          size: 32,
                          color: AppColors.deepForest,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        appState.tr(
                          'Belum ada riwayat deteksi',
                          'No detection history yet',
                        ),
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        appState.tr(
                          'Hasil pemeriksaan daun padi yang Anda lakukan akan tersimpan otomatis di sini.',
                          'Your rice leaf inspection results will be saved here automatically.',
                        ),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.muted,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 20),
                      GlassPrimaryButton(
                        onPressed: onStartDetection,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.photo_camera_rounded),
                            const SizedBox(width: 8),
                            Text(appState.tr(
                              'Deteksi Sekarang',
                              'Detect Now',
                            )),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isWide ? 860 : 640),
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 10, 16, isWide ? 28 : 112),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Pill(
                      '${items.length} ${appState.tr('pemeriksaan tersimpan', 'saved checks')}',
                      icon: Icons.inventory_2_outlined,
                    ),
                    TextButton.icon(
                      onPressed: appState.clearHistory,
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      label: Text(appState.tr('Hapus semua', 'Clear all')),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                if (items.isEmpty)
                  SoftCard(
                    child: Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 18),
                        child: Text(
                          appState.tr(
                            'Tidak ada riwayat yang cocok dengan "$query".',
                            'No history matches "$query".',
                          ),
                          style: const TextStyle(color: AppColors.muted),
                        ),
                      ),
                    ),
                  )
                else
                  for (final rec in items) ...[
                    _HistoryTile(
                      record: rec,
                      timeText: _formatTime(rec.timestamp),
                      onTap: () => onOpenRecord(rec),
                      onDelete: () => appState.removeHistory(rec.id),
                    ),
                    const SizedBox(height: 12),
                  ],
              ],
            ),
          ),
        );
      },
    );
  }
} 

class _HistoryTile extends StatelessWidget {
  const _HistoryTile({
    required this.record,
    required this.timeText,
    required this.onTap,
    required this.onDelete,
  });

  final DetectionRecord record;
  final String timeText;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final info = DiseaseInfo.find(record.primaryLabel);
    final pct = (record.primaryConfidence * 100).toStringAsFixed(1);

    return SoftCard(
      padding: const EdgeInsets.all(10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          hoverColor: AppColors.softSage.withValues(alpha: 0.35),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: Row(
              children: [
                Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(15),
                    border: Border.all(
                      color: AppColors.glassBorder,
                      width: 1.2,
                    ),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.memory(
                      record.imageBytes,
                      width: 68,
                      height: 68,
                      fit: BoxFit.cover,
                    ),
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
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        timeText,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.muted,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Pill(
                        '$pct%',
                        icon: Icons.verified_rounded,
                        color: AppColors.deepForest,
                        background: AppColors.softSage,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onDelete,
                  icon:
                      const Icon(Icons.close_rounded, color: AppColors.muted),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
