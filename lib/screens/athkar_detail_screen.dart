import 'package:flutter/material.dart';
import '../data/athkar_data.dart';
import '../widgets/glass_card.dart';
import '../theme/app_theme.dart';

class AthkarDetailScreen extends StatefulWidget {
  final AthkarCategory category;
  const AthkarDetailScreen({super.key, required this.category});

  @override
  State<AthkarDetailScreen> createState() => _AthkarDetailScreenState();
}

class _AthkarDetailScreenState extends State<AthkarDetailScreen> {
  late final PageController _controller;
  int _page = 0;
  late List<int> _remaining;

  @override
  void initState() {
    super.initState();
    _controller = PageController();
    _remaining = widget.category.items.map((e) => e.count).toList();
  }

  void _tap() {
    setState(() {
      if (_remaining[_page] > 0) _remaining[_page]--;
      if (_remaining[_page] == 0 && _page < widget.category.items.length - 1) {
        Future.delayed(const Duration(milliseconds: 400), () {
          _controller.nextPage(duration: const Duration(milliseconds: 500), curve: Curves.easeInOut);
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: Text(widget.category.title)),
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient(isDark)),
        child: SafeArea(
          child: PageView.builder(
            controller: _controller,
            onPageChanged: (i) => setState(() => _page = i),
            itemCount: widget.category.items.length,
            itemBuilder: (context, i) {
              final item = widget.category.items[i];
              final left = _remaining[i];
              return Padding(
                padding: const EdgeInsets.all(20),
                child: GestureDetector(
                  onTap: _tap,
                  child: GlassCard(
                    floating: false,
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          item.text,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 20, height: 2.0),
                        ),
                        const SizedBox(height: 30),
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: AppColors.gold, width: 3),
                          ),
                          child: Center(
                            child: Text(
                              '$left',
                              style: const TextStyle(fontSize: 26, color: AppColors.goldLight, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text('${i + 1} / ${widget.category.items.length}',
                            style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
