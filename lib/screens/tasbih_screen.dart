import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/glass_card.dart';
import '../theme/app_theme.dart';

class TasbihScreen extends StatefulWidget {
  const TasbihScreen({super.key});
  @override
  State<TasbihScreen> createState() => _TasbihScreenState();
}

class _TasbihScreenState extends State<TasbihScreen> with SingleTickerProviderStateMixin {
  int _count = 0;
  int _target = 33;
  int _totalToday = 0;
  late AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 180));
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() => _totalToday = prefs.getInt('tasbih_total_${_todayKey()}') ?? 0);
  }

  String _todayKey() {
    final d = DateTime.now();
    return '${d.year}-${d.month}-${d.day}';
  }

  Future<void> _saveTotal() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('tasbih_total_${_todayKey()}', _totalToday);
  }

  void _increment() {
    HapticFeedback.lightImpact();
    _pulse.forward(from: 0);
    setState(() {
      _count++;
      _totalToday++;
      if (_count >= _target) {
        HapticFeedback.mediumImpact();
        _count = 0;
      }
    });
    _saveTotal();
  }

  void _reset() => setState(() => _count = 0);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('السبحة الرقمية')),
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient(isDark)),
        child: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 10),
              Wrap(
                spacing: 10,
                children: [33, 99, 100].map((t) {
                  return ChoiceChip(
                    label: Text('$t'),
                    selected: _target == t,
                    onSelected: (_) => setState(() => _target = t),
                  );
                }).toList(),
              ),
              const Spacer(),
              GestureDetector(
                onTap: _increment,
                child: AnimatedBuilder(
                  animation: _pulse,
                  builder: (context, child) {
                    final scale = 1.0 - (_pulse.value * 0.06);
                    return Transform.scale(scale: scale, child: child);
                  },
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const RadialGradient(colors: [AppColors.emeraldLight, AppColors.navyDark]),
                      boxShadow: [
                        BoxShadow(color: AppColors.gold.withOpacity(0.4), blurRadius: 40, spreadRadius: 4),
                      ],
                    ),
                    child: Center(
                      child: Text('$_count',
                          style: const TextStyle(fontSize: 56, color: Colors.white, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text('الهدف: $_target', style: const TextStyle(color: AppColors.goldLight)),
              const Spacer(),
              GlassCard(
                floating: false,
                child: Text('إجمالي اليوم: $_totalToday تسبيحة', style: const TextStyle(fontSize: 15)),
              ),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: _reset,
                icon: const Icon(Icons.refresh),
                label: const Text('إعادة تعيين العداد الحالي'),
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }
}
