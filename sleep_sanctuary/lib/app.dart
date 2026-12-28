import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'providers/auth_provider.dart';
import 'providers/diary_provider.dart';
import 'providers/notification_provider.dart';
import 'providers/routine_provider.dart';
import 'providers/sound_provider.dart';
import 'providers/tips_provider.dart';
import 'screens/analysis/sleep_analysis_screen.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/diary/sleep_diary_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/routine/routine_screen.dart';
import 'screens/sounds/sleep_sounds_screen.dart';
import 'theme/app_theme.dart';
import 'widgets/moon_stars_illustration.dart';
import 'widgets/starfield_background.dart';

class SleepSanctuaryApp extends StatelessWidget {
  const SleepSanctuaryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..restoreSession()),
        ChangeNotifierProvider(create: (_) => RoutineProvider()),
        ChangeNotifierProvider(create: (_) => DiaryProvider()),
        ChangeNotifierProvider(create: (_) => SoundProvider()),
        ChangeNotifierProvider(create: (_) => NotificationProvider()),
        ChangeNotifierProvider(create: (_) => TipsProvider()),
      ],
      child: MaterialApp(
        title: 'SleepSanctuary',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const _AppRootGate(),
      ),
    );
  }
}

class _AppRootGate extends StatefulWidget {
  const _AppRootGate();

  @override
  State<_AppRootGate> createState() => _AppRootGateState();
}

class _AppRootGateState extends State<_AppRootGate> {
  bool _dataLoaded = false;

  Future<void> _loadUserData() async {
    if (_dataLoaded) return;
    _dataLoaded = true;
    final routine = context.read<RoutineProvider>();
    final diary = context.read<DiaryProvider>();
    final tips = context.read<TipsProvider>();
    final notifications = context.read<NotificationProvider>();

    await Future.wait([
      routine.load(),
      diary.loadEntries(),
      tips.loadBookmarks(),
    ]);
    await notifications.load(
      bedtimeHour: routine.bedtimeHour,
      bedtimeMinute: routine.bedtimeMinute,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    if (!auth.isInitialized) {
      return const Scaffold(
        body: StarfieldBackground(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                MoonStarsIllustration(size: 112),
                SizedBox(height: 16),
                Text(
                  'SleepSanctuary',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w700,
                    color: AppColors.paleLavender,
                  ),
                ),
                SizedBox(height: 18),
                SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(strokeWidth: 2.2),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (!auth.isAuthenticated) {
      _dataLoaded = false;
      return AuthScreen(
        onAuthenticated: () {
          // Gate rebuilds automatically via AuthProvider.notifyListeners()
        },
      );
    }

    if (!_dataLoaded) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _loadUserData();
      });
    }

    return const MainNavigationShell();
  }
}

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;

  void _setTab(int index) {
    if (_currentIndex == index) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onNavigateTab: _setTab),
      const RoutineScreen(),
      const SleepSoundsScreen(),
      const SleepDiaryScreen(),
      const SleepAnalysisScreen(),
    ];

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: pages,
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Color(0xFF0C1229),
          border: Border(
            top: BorderSide(color: AppColors.borderSubtle, width: 0.8),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _setTab,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.self_improvement_outlined),
              activeIcon: Icon(Icons.self_improvement_rounded),
              label: 'Routine',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.spa_outlined),
              activeIcon: Icon(Icons.spa_rounded),
              label: 'Sounds',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.menu_book_outlined),
              activeIcon: Icon(Icons.menu_book_rounded),
              label: 'Diary',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.insights_outlined),
              activeIcon: Icon(Icons.insights_rounded),
              label: 'Analysis',
            ),
          ],
        ),
      ),
    );
  }
}
