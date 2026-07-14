import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'controllers/auth_controller.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Initializes Hive's local storage location for this platform and opens
  // the way for CourseLocalDataSource to read/write its cache box.
  await Hive.initFlutter();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final AuthController _authController = AuthController();
  late Future<bool> _autoLoginFuture;

  @override
  void initState() {
    super.initState();
    // Check for a persisted "Remember Me" session on startup.
    _autoLoginFuture = _authController.tryAutoLogin();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Auth App',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
        ),
      ),
      home: FutureBuilder<bool>(
        future: _autoLoginFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          final isLoggedIn = snapshot.data ?? false;
          if (isLoggedIn && _authController.currentUser != null) {
            return DashboardScreen(
              authController: _authController,
              user: _authController.currentUser!,
            );
          }
          return LoginScreen(authController: _authController);
        },
      ),
    );
  }
}
