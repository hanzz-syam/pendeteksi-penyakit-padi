import 'package:curved_navigation_bar_pro/curved_navigation_bar_pro.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'glcm_svm_service.dart';
import 'mobilenet_service.dart';
import 'models/prediction.dart';
import 'pages/detection_page.dart';
import 'pages/history_page.dart';
import 'pages/info_page.dart';
import 'pages/menu_home_page.dart';
import 'pages/settings_page.dart';
import 'pages/welcome_page.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';
import 'widgets/liquid_glass.dart';
import 'widgets/rice_logo.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const PadiApp());
}

class PadiApp extends StatefulWidget {
  const PadiApp({super.key});

  @override
  State<PadiApp> createState() => _PadiAppState();
}

class _PadiAppState extends State<PadiApp> {
  final _glcm = GlcmSvmService();
  final _cnn = MobileNetService();
  final _appState = AppState();
  late final Future<void> _loading = Future.wait([_glcm.load(), _cnn.load()]);

  @override
  void dispose() {
    _cnn.dispose();
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PadiScan',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      home: _AppRoot(
        glcm: _glcm,
        cnn: _cnn,
        appState: _appState,
        loading: _loading,
      ),
    );
  }
}

class _AppRoot extends StatefulWidget {
  const _AppRoot({
    required this.glcm,
    required this.cnn,
    required this.appState,
    required this.loading,
  });

  final GlcmSvmService glcm;
  final MobileNetService cnn;
  final AppState appState;
  final Future<void> loading;

  @override
  State<_AppRoot> createState() => _AppRootState();
}

class _AppRootState extends State<_AppRoot> {
  bool _enteredMenu = false;
  int _tab = 0;

  void _openDetection(BuildContext context, {DetectionRecord? record}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => DetectionPage(
          glcm: widget.glcm,
          cnn: widget.cnn,
          appState: widget.appState,
          initialRecord: record,
        ),
      ),
    );
  }

  void _enterMenuAtTab(int tab) {
    setState(() {
      _enteredMenu = true;
      _tab = tab;
    });
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: widget.loading,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const LiquidBackground(
            child: Scaffold(
              body: Center(child: CircularProgressIndicator()),
            ),
          );
        }
        if (!_enteredMenu) {
          return WelcomePage(
            appState: widget.appState,
            onStartDetection: () => _openDetection(context),
            onOpenMenu: () => _enterMenuAtTab(0),
            onOpenInfo: () => _enterMenuAtTab(2),
            onOpenSettings: () => _enterMenuAtTab(3),
          );
        }
        return _MainShell(
          glcm: widget.glcm,
          cnn: widget.cnn,
          appState: widget.appState,
          tab: _tab,
          onTabChanged: (i) => setState(() => _tab = i),
          onBackToWelcome: () => setState(() => _enteredMenu = false),
          onOpenDetection: ({record}) =>
              _openDetection(context, record: record),
        );
      },
    );
  }
}

class _MainShell extends StatefulWidget {
  const _MainShell({
    required this.glcm,
    required this.cnn,
    required this.appState,
    required this.tab,
    required this.onTabChanged,
    required this.onBackToWelcome,
    required this.onOpenDetection,
  });

  final GlcmSvmService glcm;
  final MobileNetService cnn;
  final AppState appState;
  final int tab;
  final ValueChanged<int> onTabChanged;
  final VoidCallback onBackToWelcome;
  final void Function({DetectionRecord? record}) onOpenDetection;

  @override
  State<_MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<_MainShell> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showStatusDialog(BuildContext context) {
    final appState = widget.appState;
    String statusText(ModelStatus s) => switch (s) {
          ModelStatus.ready =>
            appState.tr('Siap (Model Asli)', 'Ready (Real Model)'),
          ModelStatus.demo => appState.tr('Mode Demo', 'Demo Mode'),
          ModelStatus.error => appState.tr('Gagal Dimuat', 'Load Failed'),
        };

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(appState.tr('Status Model AI', 'AI Model Status')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StatusRow(
              label: 'GLCM-SVM',
              value: statusText(widget.glcm.status),
              ready: widget.glcm.status == ModelStatus.ready,
            ),
            const SizedBox(height: 10),
            _StatusRow(
              label: 'MobileNetV2',
              value: statusText(widget.cnn.status),
              ready: widget.cnn.status == ModelStatus.ready,
            ),
          ],
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              minimumSize: const Size(88, 42),
            ),
            onPressed: () => Navigator.pop(ctx),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _onSearchSubmitted(String query) {
    widget.appState.setSearchQuery(query);
    if (query.trim().isNotEmpty && widget.tab == 0) {
      widget.onTabChanged(2);
    }
  }

  @override
  Widget build(BuildContext context) {
    final appState = widget.appState;
    return ListenableBuilder(
      listenable: appState,
      builder: (context, _) {
        final titles = [
          appState.tr('Menu Utama', 'Main Menu'),
          appState.tr('Riwayat Deteksi', 'Detection History'),
          appState.tr('Informasi Penyakit', 'Disease Info'),
          appState.tr('Pengaturan', 'Settings'),
        ];

        final navItems = [
          GlassNavItem(
            icon: Icons.home_outlined,
            selectedIcon: Icons.home_rounded,
            label: appState.tr('Beranda', 'Home'),
          ),
          GlassNavItem(
            icon: Icons.history_outlined,
            selectedIcon: Icons.history_rounded,
            label: appState.tr('Riwayat', 'History'),
            badge:
                appState.history.isEmpty ? null : '${appState.history.length}',
          ),
          GlassNavItem(
            icon: Icons.menu_book_outlined,
            selectedIcon: Icons.menu_book_rounded,
            label: appState.tr('Informasi', 'Info'),
          ),
          GlassNavItem(
            icon: Icons.settings_outlined,
            selectedIcon: Icons.settings_rounded,
            label: appState.tr('Pengaturan', 'Settings'),
          ),
        ];

        final pages = IndexedStack(
          index: widget.tab,
          children: [
            MenuHomePage(
              appState: appState,
              glcmStatus: widget.glcm.status,
              cnnStatus: widget.cnn.status,
              onOpenDetection: () => widget.onOpenDetection(),
              onSelectTab: widget.onTabChanged,
            ),
            HistoryPage(
              appState: appState,
              onOpenRecord: (rec) => widget.onOpenDetection(record: rec),
              onStartDetection: () => widget.onOpenDetection(),
            ),
            InfoPage(appState: appState),
            SettingsPage(appState: appState),
          ],
        );

        final isWide = MediaQuery.sizeOf(context).width >= 860;

        if (isWide) {
          return LiquidBackground(
            child: Scaffold(
              body: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Sidebar kaca putih mengambang
                      GlassSidebar(
                        header: Row(
                          children: [
                            const RiceLogo(size: 42),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'PadiScan',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.ink,
                                    ),
                                  ),
                                  Text(
                                    appState.tr(
                                      'Klasifikasi Padi',
                                      'Rice Classifier',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 11.5,
                                      color: AppColors.muted,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        action: GlassPrimaryButton(
                          height: 46,
                          borderRadius: 14,
                          onPressed: () => widget.onOpenDetection(),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.photo_camera_rounded, size: 18),
                              const SizedBox(width: 8),
                              Text(appState.tr('Deteksi Baru', 'New Scan')),
                            ],
                          ),
                        ),
                        items: navItems,
                        selectedIndex: widget.tab,
                        onSelected: widget.onTabChanged,
                        footer: Material(
                          color: Colors.transparent,
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            hoverColor:
                                AppColors.softSage.withValues(alpha: 0.45),
                            onTap: widget.onBackToWelcome,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 10,
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.arrow_back_rounded,
                                    size: 18,
                                    color: AppColors.deepForest,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      appState.tr(
                                        'Halaman Awal',
                                        'Welcome Screen',
                                      ),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 13.5,
                                        color: AppColors.deepForest,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Konten utama dengan floating glass navbar di atas
                      Expanded(
                        child: Column(
                          children: [
                            _DesktopNavbar(
                              title: titles[widget.tab],
                              profileName: appState.profileName,
                              searchController: _searchController,
                              searchHint: appState.tr(
                                'Cari penyakit atau riwayat…',
                                'Search diseases or history…',
                              ),
                              onSearchChanged: appState.setSearchQuery,
                              onSearchSubmitted: _onSearchSubmitted,
                              onStatusTap: () => _showStatusDialog(context),
                              onProfileTap: () => widget.onTabChanged(3),
                            ),
                            const SizedBox(height: 12),
                            Expanded(child: pages),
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

        // Layout mobile: floating glass top navbar + floating bottom nav
        return LiquidBackground(
          child: Scaffold(
            extendBody: true,
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 10, 16, 4),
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
                            icon: Icons.menu_rounded,
                            tooltip:
                                appState.tr('Halaman Awal', 'Welcome Screen'),
                            onPressed: widget.onBackToWelcome,
                            size: 38,
                          ),
                          Expanded(
                            child: Text(
                              titles[widget.tab],
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.ink,
                              ),
                            ),
                          ),
                          GlassIconButton(
                            icon: Icons.notifications_none_rounded,
                            tooltip:
                                appState.tr('Status Model', 'Model Status'),
                            onPressed: () => _showStatusDialog(context),
                            size: 38,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(child: pages),
                ],
              ),
            ),
            bottomNavigationBar: CurvedNavigationBarPro(
              items: [
                for (final item in navItems)
                  CurvedNavigationItemPro(
                    inactiveIcon: item.icon,
                    activeIcon: item.selectedIcon,
                    label: item.label,
                    badgeText: item.badge,
                    badgeColor: AppColors.emerald,
                    badgeTextColor: Colors.white,
                  ),
              ],
              currentIndex: widget.tab,
              onTap: widget.onTabChanged,
              // Animasi navigation bar
              animationDuration: const Duration(milliseconds: 500),
              animationCurve: Curves.easeInOutCubic,
              // Tampilan
              backgroundColor: Colors.white,
              activeColor: AppColors.emerald,
              fabColor: AppColors.emerald,
              activeIconColor: Colors.white,
              inactiveColor: AppColors.muted,
              // Ukuran
              barHeight: 85,
              fabRadius: 28,
              elevation: 12,
            ),
          ),
        );
      },
    );
  }
}

class _DesktopNavbar extends StatelessWidget {
  const _DesktopNavbar({
    required this.title,
    required this.profileName,
    required this.searchController,
    required this.searchHint,
    required this.onSearchChanged,
    required this.onSearchSubmitted,
    required this.onStatusTap,
    required this.onProfileTap,
  });

  final String title;
  final String profileName;
  final TextEditingController searchController;
  final String searchHint;
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<String> onSearchSubmitted;
  final VoidCallback onStatusTap;
  final VoidCallback onProfileTap;

  @override
  Widget build(BuildContext context) {
    return GlassSurface(
      borderRadius: 20,
      blur: 24,
      opacity: 0.64,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: AppColors.ink,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 340),
                child: SizedBox(
                  height: 40,
                  child: TextField(
                    controller: searchController,
                    onChanged: onSearchChanged,
                    onSubmitted: onSearchSubmitted,
                    style: const TextStyle(fontSize: 13.5, color: AppColors.ink),
                    decoration: InputDecoration(
                      hintText: searchHint,
                      prefixIcon: const Icon(
                        Icons.search_rounded,
                        size: 19,
                        color: AppColors.primaryGreen,
                      ),
                      suffixIcon: ValueListenableBuilder<TextEditingValue>(
                        valueListenable: searchController,
                        builder: (_, value, _) {
                          if (value.text.isEmpty) {
                            return const SizedBox.shrink();
                          }
                          return IconButton(
                            padding: EdgeInsets.zero,
                            icon: const Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: AppColors.muted,
                            ),
                            onPressed: () {
                              searchController.clear();
                              onSearchChanged('');
                            },
                          );
                        },
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      fillColor: Colors.white.withValues(alpha: 0.60),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            const BorderSide(color: AppColors.softGreenBorder),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide:
                            const BorderSide(color: AppColors.softGreenBorder),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          GlassIconButton(
            icon: Icons.notifications_none_rounded,
            tooltip: 'Status Model',
            onPressed: onStatusTap,
          ),
          const SizedBox(width: 10),
          Material(
            color: Colors.white.withValues(alpha: 0.56),
            borderRadius: BorderRadius.circular(999),
            child: InkWell(
              borderRadius: BorderRadius.circular(999),
              hoverColor: AppColors.softSage.withValues(alpha: 0.45),
              onTap: onProfileTap,
              child: Container(
                padding: const EdgeInsets.fromLTRB(6, 5, 12, 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: AppColors.softGreenBorder),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 15,
                      backgroundColor: AppColors.softSage,
                      child: const Icon(
                        Icons.person_rounded,
                        size: 18,
                        color: AppColors.deepForest,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      profileName,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.ink,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({
    required this.label,
    required this.value,
    required this.ready,
  });

  final String label;
  final String value;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          ready ? Icons.check_circle_rounded : Icons.info_outline_rounded,
          size: 18,
          color: ready ? AppColors.primaryGreen : AppColors.amber,
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            color: AppColors.ink,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(color: AppColors.muted),
          ),
        ),
      ],
    );
  }
}
