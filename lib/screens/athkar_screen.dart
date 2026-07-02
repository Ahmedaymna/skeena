import 'package:flutter/material.dart';
import '../data/athkar_data.dart';
import '../services/pro_service.dart';
import '../widgets/glass_card.dart';
import '../theme/app_theme.dart';
import 'athkar_detail_screen.dart';
import 'settings_screen.dart';

class AthkarScreen extends StatelessWidget {
  const AthkarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('الأذكار')),
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient(isDark)),
        child: SafeArea(
          child: FutureBuilder<bool>(
            future: ProService.isPro(),
            builder: (context, snap) {
              final isPro = snap.data ?? false;
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: athkarCategories.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, i) {
                  final cat = athkarCategories[i];
                  final locked = cat.pro && !isPro;
                  return GlassCard(
                    floating: false,
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
                    onTap: () {
                      if (locked) {
                        Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
                      } else {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => AthkarDetailScreen(category: cat)),
                        );
                      }
                    },
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(cat.title, style: const TextStyle(fontSize: 17)),
                        Icon(locked ? Icons.lock : Icons.chevron_left, color: AppColors.goldLight),
                      ],
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
