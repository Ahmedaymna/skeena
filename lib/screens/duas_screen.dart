import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import '../data/duas_data.dart';
import '../services/pro_service.dart';
import '../widgets/glass_card.dart';
import '../theme/app_theme.dart';
import 'settings_screen.dart';

class DuasScreen extends StatelessWidget {
  const DuasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('الأدعية')),
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient(isDark)),
        child: SafeArea(
          child: FutureBuilder<bool>(
            future: ProService.isPro(),
            builder: (context, snap) {
              final isPro = snap.data ?? false;
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: duaCategories.length,
                itemBuilder: (context, i) {
                  final cat = duaCategories[i];
                  final locked = cat.pro && !isPro;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        title: Row(
                          children: [
                            Expanded(child: Text(cat.title)),
                            if (locked) const Icon(Icons.lock, size: 18, color: AppColors.goldLight),
                          ],
                        ),
                        collapsedBackgroundColor: (isDark ? Colors.white : Colors.black).withOpacity(0.05),
                        backgroundColor: (isDark ? Colors.white : Colors.black).withOpacity(0.05),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                        children: locked
                            ? [
                                ListTile(
                                  title: const Text('هذا القسم ضمن نسخة PRO'),
                                  trailing: const Icon(Icons.chevron_left),
                                  onTap: () => Navigator.push(
                                      context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
                                ),
                              ]
                            : cat.duas
                                .map((d) => Padding(
                                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                      child: GlassCard(
                                        floating: false,
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(d, style: const TextStyle(height: 1.9, fontSize: 16)),
                                            Align(
                                              alignment: Alignment.centerLeft,
                                              child: IconButton(
                                                icon: const Icon(Icons.share, size: 20, color: AppColors.goldLight),
                                                onPressed: () => Share.share(d),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ))
                                .toList(),
                      ),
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
