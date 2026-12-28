import 'package:flutter/material.dart';

import '../state/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import '../widgets/liquid_glass.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.appState});

  final AppState appState;

  Future<void> _editProfile(BuildContext context) async {
    final nameCtrl = TextEditingController(text: appState.profileName);
    final locCtrl = TextEditingController(text: appState.farmLocation);

    final saved = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(appState.tr('Ubah Profil', 'Edit Profile')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: InputDecoration(
                labelText: appState.tr('Nama Pengguna', 'User Name'),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: locCtrl,
              decoration: InputDecoration(
                labelText: appState.tr('Lokasi / Lahan', 'Farm / Location'),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(appState.tr('Batal', 'Cancel')),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(96, 42)),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(appState.tr('Simpan', 'Save')),
          ),
        ],
      ),
    );

    if (saved == true) {
      appState.updateProfile(name: nameCtrl.text, location: locCtrl.text);
    }
    nameCtrl.dispose();
    locCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final isWide = MediaQuery.sizeOf(context).width >= 860;
        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isWide ? 860 : 640),
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, 4, 16, isWide ? 28 : 112),
              children: [
                SectionTitle(appState.tr('Profil Pengguna', 'User Profile')),
                SoftCard(
                  child: Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: AppColors.softSage.withValues(alpha: 0.85),
                          border: Border.all(
                            color: AppColors.glassBorder,
                            width: 1.2,
                          ),
                        ),
                        child: const Icon(
                          Icons.person_rounded,
                          size: 30,
                          color: AppColors.deepForest,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              appState.profileName,
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              appState.farmLocation,
                              style: const TextStyle(color: AppColors.muted),
                            ),
                          ],
                        ),
                      ),
                      GlassIconButton(
                        icon: Icons.edit_rounded,
                        tooltip: appState.tr('Ubah Profil', 'Edit Profile'),
                        onPressed: () => _editProfile(context),
                      ),
                    ],
                  ),
                ),
                SectionTitle(
                    appState.tr('Preferensi Aplikasi', 'App Preferences')),
                SoftCard(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.translate_rounded,
                            color: AppColors.primaryGreen),
                        title: Text(
                          appState.tr('Bahasa', 'Language'),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                        ),
                        subtitle: Text(
                          appState.isEnglish
                              ? 'English'
                              : 'Bahasa Indonesia',
                          style: const TextStyle(color: AppColors.muted),
                        ),
                        trailing: SegmentedButton<bool>(
                          segments: const [
                            ButtonSegment(value: false, label: Text('ID')),
                            ButtonSegment(value: true, label: Text('EN')),
                          ],
                          selected: {appState.isEnglish},
                          onSelectionChanged: (s) =>
                              appState.setLanguage(s.first),
                        ),
                      ),
                      Divider(
                        height: 1,
                        color: AppColors.primaryGreen.withValues(alpha: 0.10),
                      ),
                      SwitchListTile(
                        secondary: const Icon(Icons.history_rounded,
                            color: AppColors.primaryGreen),
                        title: Text(
                          appState.tr(
                            'Simpan riwayat otomatis',
                            'Auto-save detection history',
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                        ),
                        value: appState.autoSaveHistory,
                        onChanged: appState.setAutoSaveHistory,
                      ),
                      Divider(
                        height: 1,
                        color: AppColors.primaryGreen.withValues(alpha: 0.10),
                      ),
                      SwitchListTile(
                        secondary: const Icon(Icons.compare_rounded,
                            color: AppColors.primaryGreen),
                        title: Text(
                          appState.tr(
                            'Tampilkan perbandingan GLCM-SVM & MobileNetV2',
                            'Show GLCM-SVM & MobileNetV2 comparison',
                          ),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink,
                          ),
                        ),
                        value: appState.showModelComparison,
                        onChanged: appState.setShowModelComparison,
                      ),
                    ],
                  ),
                ),
                SectionTitle(appState.tr('Data', 'Data')),
                SoftCard(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: const Icon(
                      Icons.delete_sweep_rounded,
                      color: Color(0xFFB33E36),
                    ),
                    title: Text(
                      appState.tr(
                        'Hapus semua riwayat deteksi',
                        'Clear all detection history',
                      ),
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.ink,
                      ),
                    ),
                    subtitle: Text(
                      '${appState.history.length} ${appState.tr('item tersimpan', 'saved items')}',
                      style: const TextStyle(color: AppColors.muted),
                    ),
                    onTap: appState.history.isEmpty
                        ? null
                        : () {
                            appState.clearHistory();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(appState.tr(
                                  'Riwayat deteksi dibersihkan.',
                                  'Detection history cleared.',
                                )),
                              ),
                            );
                          },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
