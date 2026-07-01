import 'package:chef_lens/models/app_user.dart';
import 'package:chef_lens/models/auth_session.dart';
import 'package:chef_lens/screens/home_shell.dart';
import 'package:chef_lens/screens/login_screen.dart';
import 'package:chef_lens/screens/signup_screen.dart';
import 'package:chef_lens/theme/app_theme.dart';
import 'package:chef_lens/services/api_client.dart';
import 'package:chef_lens/services/session_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const ChefLensApp());
}

class ChefLensApp extends StatefulWidget {
  const ChefLensApp({super.key});

  @override
  State<ChefLensApp> createState() => _ChefLensAppState();
}

class _ChefLensAppState extends State<ChefLensApp> {
  static const _themeModeKey = 'theme_mode';

  final _api = ApiClient();
  final _sessionStore = SessionStore();

  AppUser? _user;
  bool _isBooting = true;
  bool _showSignup = false;
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _restoreTheme();
    _restoreSession();
  }

  Future<void> _restoreTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_themeModeKey);
    if (!mounted || value == null) return;
    setState(() {
      _themeMode = value == 'dark' ? ThemeMode.dark : ThemeMode.light;
    });
  }

  Future<void> _restoreSession() async {
    final session = await _sessionStore.load();
    if (session == null) {
      setState(() => _isBooting = false);
      return;
    }

    _api.accessToken = session.accessToken;
    try {
      final user = await _api.me();
      if (!mounted) return;
      setState(() {
        _user = user;
        _isBooting = false;
      });
    } catch (_) {
      await _sessionStore.clear();
      _api.accessToken = null;
      if (!mounted) return;
      setState(() => _isBooting = false);
    }
  }

  Future<String?> _login(String email, String password) async {
    try {
      final session = await _api.login(email: email, password: password);
      await _acceptSession(session);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not connect to the backend.';
    }
  }

  Future<String?> _signup(String name, String email, String password) async {
    try {
      final session = await _api.signup(
        name: name,
        email: email,
        password: password,
      );
      await _acceptSession(session);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Could not connect to the backend.';
    }
  }

  Future<void> _acceptSession(AuthSession session) async {
    _api.accessToken = session.accessToken;
    await _sessionStore.save(session);
    if (!mounted) return;
    setState(() {
      _user = session.user;
      _showSignup = false;
    });
  }

  Future<void> _logout() async {
    await _sessionStore.clear();
    _api.accessToken = null;
    setState(() {
      _user = null;
      _showSignup = false;
    });
  }

  Future<void> _toggleTheme() async {
    final nextMode = _themeMode == ThemeMode.dark
        ? ThemeMode.light
        : ThemeMode.dark;
    setState(() {
      _themeMode = nextMode;
    });
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _themeModeKey,
      nextMode == ThemeMode.dark ? 'dark' : 'light',
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = _themeMode == ThemeMode.dark;
    SystemChrome.setSystemUIOverlayStyle(
      SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDarkMode
            ? Brightness.light
            : Brightness.dark,
        statusBarBrightness: isDarkMode ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: isDarkMode
            ? AppPalette.dark.paper
            : AppPalette.light.paper,
        systemNavigationBarIconBrightness: isDarkMode
            ? Brightness.light
            : Brightness.dark,
      ),
    );

    return MaterialApp(
      title: 'ChefLens',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: _themeMode,
      home: _buildHome(),
    );
  }

  Widget _buildHome() {
    if (_isBooting) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final user = _user;
    if (user != null) {
      return HomeShell(
        api: _api,
        user: user,
        onLogout: _logout,
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      );
    }

    if (_showSignup) {
      return SignupScreen(
        onSignup: _signup,
        onShowLogin: () => setState(() => _showSignup = false),
        isDarkMode: _themeMode == ThemeMode.dark,
        onToggleTheme: _toggleTheme,
      );
    }

    return LoginScreen(
      onLogin: _login,
      onShowSignup: () => setState(() => _showSignup = true),
      isDarkMode: _themeMode == ThemeMode.dark,
      onToggleTheme: _toggleTheme,
    );
  }
}
