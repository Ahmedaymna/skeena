import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'theme/app_theme.dart';
import 'screens/home_screen.dart';

void main() {
  runApp(const SkeenaApp());
}

class SkeenaApp extends StatefulWidget {
  const SkeenaApp({super.key});

  static void toggleTheme(BuildContext context) {
    final state = context.findAncestorStateOfType<_SkeenaAppState>();
    state?._toggle();
  }

  @override
  State<SkeenaApp> createState() => _SkeenaAppState();
}

class _SkeenaAppState extends State<SkeenaApp> {
  bool _isDark = true;

  @override
  void initState() {
    super.initState();
    _loadPref();
  }

  Future<void> _loadPref() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _isDark = prefs.getBool('is_dark_mode') ?? true);
  }

  Future<void> _toggle() async {
    setState(() => _isDark = !_isDark);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('is_dark_mode', _isDark);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'سكينة',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      theme: _isDark ? AppTheme.dark() : AppTheme.light(),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child!,
      ),
      home: const HomeScreen(),
    );
  }
}
