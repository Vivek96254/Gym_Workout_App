import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/hive_service.dart';
import 'services/exercise_service.dart';
import 'services/workout_service.dart';
import 'services/pr_service.dart';
import 'services/progression_service.dart';
import 'providers/workout_provider.dart';
import 'screens/home_screen.dart';
import 'screens/exercise_library_screen.dart';
import 'screens/history_screen.dart';
import 'screens/progress_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await HiveService.init();

  // Seed exercise database on first launch
  final exerciseService = ExerciseService();
  await exerciseService.seedExercises();

  // Load rest timer setting
  final restDuration =
      HiveService.getSettingsBox().get('restDuration', defaultValue: 90) as int;

  runApp(GymWorkoutApp(defaultRestDuration: restDuration));
}

class GymWorkoutApp extends StatelessWidget {
  final int defaultRestDuration;

  const GymWorkoutApp({super.key, required this.defaultRestDuration});

  @override
  Widget build(BuildContext context) {
    final workoutService = WorkoutService();
    final prService = PRService(workoutService);
    final progressionService = ProgressionService(workoutService);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<WorkoutService>.value(value: workoutService),
        Provider<PRService>.value(value: prService),
        Provider<ProgressionService>.value(value: progressionService),
        ChangeNotifierProvider<WorkoutProvider>(
          create: (_) => WorkoutProvider(
            workoutService: workoutService,
            prService: prService,
            progressionService: progressionService,
          )..setDefaultRestDuration(defaultRestDuration),
        ),
      ],
      child: MaterialApp(
        title: 'Iron Log',
        debugShowCheckedModeBanner: false,
        theme: _buildDarkTheme(),
        home: const MainNavigation(),
      ),
    );
  }

  /// Dark fitness-inspired Material 3 theme.
  ThemeData _buildDarkTheme() {
    const primaryColor = Color(0xFF4FC3F7);
    const surfaceColor = Color(0xFF121212);
    const cardColor = Color(0xFF1E1E1E);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.dark(
        primary: primaryColor,
        secondary: const Color(0xFF80CBC4),
        surface: surfaceColor,
        onSurface: Colors.white,
        error: const Color(0xFFEF5350),
        // Kill the M3 elevation-based blue tinting that causes flash on web
        surfaceTint: Colors.transparent,
      ),
      scaffoldBackgroundColor: surfaceColor,
      // Disable the default M3 ink sparkle which renders poorly on Chrome
      splashFactory: InkSplash.splashFactory,
      splashColor: Colors.white10,
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: surfaceColor,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor,
        indicatorColor: primaryColor.withAlpha(40),
        surfaceTintColor: Colors.transparent,
        // Constrain the nav bar tap ripple so it doesn't flash the whole screen
        overlayColor: WidgetStateProperty.all(Colors.white10),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: primaryColor,
          foregroundColor: Colors.black,
          textStyle: const TextStyle(fontWeight: FontWeight.bold),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: cardColor,
        selectedColor: primaryColor.withAlpha(40),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(fontWeight: FontWeight.w800),
        headlineMedium: TextStyle(fontWeight: FontWeight.w800),
        titleLarge: TextStyle(fontWeight: FontWeight.w700),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: cardColor,
        contentTextStyle: const TextStyle(color: Colors.white),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

/// Bottom navigation bar with 4 main tabs.
class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;

  final _screens = const [
    HomeScreen(),
    ExerciseLibraryScreen(),
    HistoryScreen(),
    ProgressScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() => _currentIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.fitness_center_outlined),
            selectedIcon: Icon(Icons.fitness_center),
            label: 'Exercises',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'History',
          ),
          NavigationDestination(
            icon: Icon(Icons.trending_up_outlined),
            selectedIcon: Icon(Icons.trending_up),
            label: 'Progress',
          ),
        ],
      ),
      floatingActionButton: _buildSettingsFab(context),
    );
  }

  Widget? _buildSettingsFab(BuildContext context) {
    if (_currentIndex != 0) return null;
    return FloatingActionButton.small(
      heroTag: 'settings',
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const SettingsScreen()),
      ),
      child: const Icon(Icons.settings),
    );
  }
}
