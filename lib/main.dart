import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'models/bookmark.dart';
import 'models/recent_item.dart';
import 'providers/providers.dart';
import 'screens/home_screen.dart';
import 'utils/constants.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive adapters
  Hive.registerAdapter(BookmarkAdapter());
  Hive.registerAdapter(RecentItemAdapter());

  // Open Hive boxes
  await Hive.openBox<Bookmark>(AppConstants.bookmarksBoxName);
  await Hive.openBox<RecentItem>(AppConstants.recentBoxName);

  // Global fullscreen - swipe from bottom to reveal system UI
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(const TrainingDrillsApp());
}

class TrainingDrillsApp extends StatelessWidget {
  const TrainingDrillsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LibraryProvider()..loadLibrary()),
        ChangeNotifierProvider(
          create: (_) => FavoritesProvider()..loadFavorites(),
        ),
        ChangeNotifierProvider(create: (_) => BookmarksProvider()),
        ChangeNotifierProvider(create: (_) => RecentProvider()),
        ChangeNotifierProvider(create: (_) => SidebarProvider()),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.light(
            primary: AppColors.primary,
            secondary: AppColors.secondary,
            surface: AppColors.surface,
            error: AppColors.error,
            onPrimary: Colors.white,
            onSecondary: Colors.white,
            onSurface: AppColors.textPrimary,
          ),
          scaffoldBackgroundColor: AppColors.background,
          useMaterial3: true,
          // AppBar - minimal white
          appBarTheme: const AppBarTheme(
            centerTitle: false,
            elevation: 0,
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.textPrimary,
            surfaceTintColor: Colors.transparent,
            iconTheme: IconThemeData(color: AppColors.secondary),
          ),
          // Cards - rounded, bordered, no shadow
          cardTheme: CardThemeData(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
              side: const BorderSide(color: AppColors.border),
            ),
            color: AppColors.surface,
          ),
          // Dividers
          dividerTheme: const DividerThemeData(
            color: AppColors.borderLight,
            thickness: 1,
          ),
          // Icons
          iconTheme: const IconThemeData(color: AppColors.secondary, size: 22),
          // List tiles
          listTileTheme: ListTileThemeData(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
          ),
        ),
        home: const HomeScreen(),
      ),
    );
  }
}
