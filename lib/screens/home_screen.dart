import 'dart:async';
import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../widgets/glass_card.dart';
import '../services/prayer_service.dart';
import 'prayer_times_screen.dart';
import 'athkar_screen.dart';
import 'duas_screen.dart';
import 'tasbih_screen.dart';
import 'asma_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Timer? _timer;
  MapEntry<String, DateTime>? _next;
  Duration _remaining = Duration.zero;

  final _dailyWird = 'وَذَكِّرْ فَإِنَّ الذِّكْرَىٰ تَنفَعُ الْمُؤْمِنِينَ — اللهم اجعلنا من الذاكرين الشاكرين.';

  @override
  void initState() {
    super.initState();
    _computeNext();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void _computeNext() {
    // إحداثيات افتراضية: القاهرة، مصر (يمكن تحديثها بموقع المستخدم الفعلي في PrayerTimesScreen)
    final times = PrayerService.calculate(
      date: DateTime.now(),
      latitude: 30.0444,
      longitude: 31.2357,
      timezoneOffsetHours: 2,
      method: CalcMethod.egyptian,
    );
    setState(() {
      _next = PrayerService.nextPrayer(times, DateTime.now());
    });
  }

  void _tick() {
    if (_next == null) return;
    final diff = _next!.value.difference(DateTime.now());
    if (diff.isNegative) {
      _computeNext();
    } else {
      setState(() => _remaining = diff);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  String _fmt(Duration d) {
    final h = d.inHours.toString().padLeft(2, '0');
    final m = (d.inMinutes % 60).toString().padLeft(2, '0');
    final s = (d.inSeconds % 60).toString().padLeft(2, '0');
    return '$h:$m:$s';
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient(isDark)),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('سكينة', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 26)),
                  IconButton(
                    icon: const Icon(Icons.settings),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SettingsScreen()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              GlassCard(
                child: Column(
                  children: [
                    Text('الصلاة القادمة: ${_next?.key ?? '-'}',
                        style: const TextStyle(fontSize: 18, color: AppColors.goldLight)),
                    const SizedBox(height: 10),
                    Container(
                      width: 160,
                      height: 160,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const RadialGradient(
                          colors: [AppColors.emeraldLight, AppColors.navyMid],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.gold.withOpacity(0.35),
                            blurRadius: 30,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          _fmt(_remaining),
                          style: const TextStyle(
                            fontSize: 24,
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GlassCard(
                floating: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('وِرد اليوم', style: TextStyle(color: AppColors.goldLight, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(_dailyWird, style: const TextStyle(height: 1.8)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 1.3,
                children: [
                  _quickAction(context, Icons.access_time_filled, 'مواقيت الصلاة', const PrayerTimesScreen()),
                  _quickAction(context, Icons.self_improvement, 'الأذكار', const AthkarScreen()),
                  _quickAction(context, Icons.menu_book, 'الأدعية', const DuasScreen()),
                  _quickAction(context, Icons.circle_outlined, 'السبحة الرقمية', const TasbihScreen()),
                  _quickAction(context, Icons.auto_awesome, 'أسماء الله الحسنى', const AsmaScreen()),
                  _quickAction(context, Icons.settings, 'الإعدادات', const SettingsScreen()),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _quickAction(BuildContext context, IconData icon, String label, Widget page) {
    return GlassCard(
      padding: const EdgeInsets.all(10),
      onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => page)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 34, color: AppColors.goldLight),
          const SizedBox(height: 8),
          Text(label, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}
