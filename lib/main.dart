import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'constants.dart';
import 'providers/auth_provider.dart';
import 'providers/boards_provider.dart';
import 'screens/auth_screen.dart';
import 'screens/boards_screen.dart';
import 'services/api_service.dart';
import 'services/auth_service.dart';
import 'services/storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
  ));

  final storage = StorageService();
  final authService = AuthService(storage);
  final apiService = ApiService(authService);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
            create: (_) => AuthProvider(authService)..checkExistingAuth()),
        ChangeNotifierProvider(create: (_) => BoardsProvider(apiService)),
      ],
      child: const MonoPoseApp(),
    ),
  );
}

class MonoPoseApp extends StatelessWidget {
  const MonoPoseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MonoPose',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(AppConstants.chromeBlack),
        colorScheme: const ColorScheme.dark(
          surface: Color(AppConstants.chromeBlack),
          primary: Color(AppConstants.filmWhite),
        ),
      ),
      home: const _Root(),
    );
  }
}

class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    if (auth.isAuthenticated) {
      return const BoardsScreen();
    }
    return const AuthScreen();
  }
}
