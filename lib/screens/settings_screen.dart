import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../services/pro_service.dart';
import '../widgets/glass_card.dart';
import '../theme/app_theme.dart';
import '../main.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});
  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _codeController = TextEditingController();
  bool _isPro = false;
  String? _message;
  bool _messageIsError = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final pro = await ProService.isPro();
    setState(() => _isPro = pro);
  }

  Future<void> _activate() async {
    final ok = await ProService.tryActivate(_codeController.text);
    setState(() {
      if (ok) {
        _message = 'تم تفعيل النسخة المميزة، بارك الله فيك.';
        _messageIsError = false;
        _isPro = true;
      } else {
        _message = 'الكود غير صحيح، يمكنك التواصل معنا للحصول على كود صالح.';
        _messageIsError = true;
      }
    });
  }

  Future<void> _openWhatsapp() async {
    final uri = Uri.parse('https://wa.me/${ProService.whatsappNumber}?text=${Uri.encodeComponent('أرغب في الحصول على كود تفعيل PRO لتطبيق سكينة')}');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Scaffold(
      appBar: AppBar(title: const Text('الإعدادات')),
      body: Container(
        decoration: BoxDecoration(gradient: AppTheme.backgroundGradient(isDark)),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(18),
            children: [
              GlassCard(
                floating: false,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('الوضع الليلي / النهاري'),
                    Switch(
                      value: isDark,
                      onChanged: (_) => SkeenaApp.toggleTheme(context),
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
                    Row(
                      children: [
                        Icon(_isPro ? Icons.workspace_premium : Icons.lock_open, color: AppColors.goldLight),
                        const SizedBox(width: 8),
                        Text(_isPro ? 'حسابك مفعّل PRO' : 'تفعيل النسخة المميزة PRO',
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                      ],
                    ),
                    if (!_isPro) ...[
                      const SizedBox(height: 14),
                      TextField(
                        controller: _codeController,
                        textAlign: TextAlign.center,
                        decoration: InputDecoration(
                          hintText: 'أدخل كود التفعيل',
                          filled: true,
                          fillColor: (isDark ? Colors.white : Colors.black).withOpacity(0.05),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _activate,
                          child: const Text('تفعيل'),
                        ),
                      ),
                      if (_message != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 10),
                          child: Text(_message!,
                              style: TextStyle(color: _messageIsError ? Colors.orangeAccent : Colors.greenAccent)),
                        ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _openWhatsapp,
                        icon: const Icon(Icons.chat),
                        label: const Text('تواصل واتساب للحصول على كود التفعيل'),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text('تطبيق سكينة — اللهم اجعلنا من الذاكرين', style: TextStyle(fontSize: 12, color: Colors.grey)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
