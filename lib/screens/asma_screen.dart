import 'package:flutter/material.dart';
import '../data/asma_data.dart';
import '../theme/app_theme.dart';

class AsmaScreen extends StatelessWidget {
  const AsmaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('أسماء الله الحسنى')),
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient(isDark)),
        child: SafeArea(
          child: GridView.builder(
            padding: const EdgeInsets.all(16),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.95,
            ),
            itemCount: asmaUlHusna.length,
            itemBuilder: (context, i) => _FlipCard(item: asmaUlHusna[i]),
          ),
        ),
      ),
    );
  }
}

class _FlipCard extends StatefulWidget {
  final AsmaItem item;
  const _FlipCard({required this.item});
  @override
  State<_FlipCard> createState() => _FlipCardState();
}

class _FlipCardState extends State<_FlipCard> with SingleTickerProviderStateMixin {
  late AnimationController _c;
  bool _front = true;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 500));
  }

  void _flip() {
    if (_front) {
      _c.forward();
    } else {
      _c.reverse();
    }
    setState(() => _front = !_front);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _flip,
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, child) {
          final angle = _c.value * 3.14159;
          final isBack = angle > 3.14159 / 2;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.0015)
              ..rotateY(angle),
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                gradient: LinearGradient(
                  colors: isBack
                      ? [AppColors.navyMid, AppColors.emerald]
                      : [AppColors.emerald, AppColors.navyDark],
                ),
                border: Border.all(color: AppColors.gold.withOpacity(0.4)),
              ),
              padding: const EdgeInsets.all(12),
              child: Center(
                child: isBack
                    ? Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()..rotateY(3.14159),
                        child: Text(
                          widget.item.meaning,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12, color: AppColors.textLight),
                        ),
                      )
                    : Text(
                        widget.item.name,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 20, color: AppColors.goldLight, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}
