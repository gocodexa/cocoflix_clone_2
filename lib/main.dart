import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../ads/ad_manager.dart';
import '../screens/app_start_gate.dart';
import '../screens/movie_home_screen.dart';
import 'package:provider/provider.dart';
import 'logic/profile_provider.dart';
import 'repository/api_repo.dart';
import 'repository/data_provider.dart';
import 'repository/reels_provider.dart';
import 'repository/launcher_helper.dart';

final GlobalKey<NavigatorState> appNavigatorKey = GlobalKey<NavigatorState>();
bool _navigatedToMovieHome = false;

void resetMovieHomeNavigationFlag() {
  _navigatedToMovieHome = false;
}

void navigateToMovieHomeDirectly() {
  if (_navigatedToMovieHome) return;
  final nav = appNavigatorKey.currentState;
  if (nav == null) return;
  _navigatedToMovieHome = true;
  nav.pushAndRemoveUntil(
    PageRouteBuilder<void>(
      transitionDuration: const Duration(milliseconds: 120),
      pageBuilder: (_, _, _) => const MovieHomeScreen(),
      transitionsBuilder: (_, animation, _, child) =>
          FadeTransition(opacity: animation, child: child),
    ),
    (route) => false,
  );
}

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  LauncherHelper.initialize();
  await MobileAds.instance.initialize();
  AdManager.instance.init();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  runApp(const MovieApp());
}

class MovieApp extends StatelessWidget {
  const MovieApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => HitvProvider(repository: HitvRepository()),
        ),
        ChangeNotifierProvider(
          create: (_) => MovieProfileProvider(),
        ),
        ChangeNotifierProvider<ReelsProvider>(
          lazy: false, // create at app start to check cache and load/fetch immediately
          create: (_) => ReelsProvider(),
        ),
      ],
      child: MaterialApp(
        navigatorKey: appNavigatorKey,
        title: 'Cocoflix Movie Hub',
        debugShowCheckedModeBanner: false,
        themeMode: ThemeMode.dark,
        theme: ThemeData.dark().copyWith(
          scaffoldBackgroundColor: const Color(0xFF111216),
          primaryColor: const Color(0xFF00D26A),
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF00D26A),
            secondary: Color(0xFFE50914),
            surface: Color(0xFF1A1C24),
          ),
          splashColor: const Color(0xFF00D26A).withOpacity(0.1),
          highlightColor: Colors.transparent,
        ),
        home: const EntryGateScreen(),
      ),
    );
  }
}
