import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/calculator_theme.dart';
import '../../../design_system/design_system.dart';
import '../controllers/calculator_controller.dart';

class SettingsSheet extends StatelessWidget {
  final CalculatorController controller;

  const SettingsSheet({
    super.key,
    required this.controller,
  });

  static Future<void> show(
    BuildContext context,
    CalculatorController controller,
  ) {
    return showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (_) => SettingsSheet(controller: controller),
    );
  }

  void _copyContact(
    BuildContext context,
    CalculatorTheme theme,
    String label,
    String value,
  ) {
    Clipboard.setData(ClipboardData(text: value));
    controller.triggerSelectFeedback();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم نسخ $label: $value'),
        backgroundColor: theme.surfaceColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final theme = controller.theme;

        return DraggableScrollableSheet(
          initialChildSize: 0.72,
          minChildSize: 0.45,
          maxChildSize: 0.92,
          expand: false,
          builder: (context, scrollController) {
            return Material(
              color: theme.surfaceColor,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
              clipBehavior: Clip.antiAlias,
              child: Container(
                decoration: BoxDecoration(
                  border: Border.all(color: theme.borderColor, width: 1),
                  borderRadius:
                      const BorderRadius.vertical(top: Radius.circular(28)),
                ),
                child: SafeArea(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 12),
                      Center(
                        child: Container(
                          width: 42,
                          height: 4,
                          decoration: BoxDecoration(
                            color: theme.displayEquationColor.withAlpha(90),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Header
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.settings_rounded,
                                  color: theme.accentColor,
                                  size: 26,
                                ),
                                const SizedBox(width: 10),
                                Text(
                                  'الإعدادات وحول التطبيق',
                                  style: TextStyle(
                                    color: theme.displayResultColor,
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            IconButton(
                              icon: Icon(
                                Icons.close_rounded,
                                color: theme.displayEquationColor,
                              ),
                              tooltip: 'Close settings',
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Divider(color: theme.dividerColor, height: 1),

                      // Scrollable Body
                      Expanded(
                        child: ListView(
                          controller: scrollController,
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                          children: [
                            Text(
                              'المؤثرات التفاعلية (مؤقتة للجلسة الحالية)',
                              style: TextStyle(
                                color: theme.accentColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),

                            Material(
                              color: theme.backgroundColor,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(18),
                                side: BorderSide(color: theme.borderColor),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Column(
                                children: [
                                  SwitchListTile(
                                    value: controller.hapticsEnabled,
                                    onChanged: (val) {
                                      controller.setHapticsEnabled(val);
                                      controller.triggerTapFeedback();
                                    },
                                    activeThumbColor: theme.accentColor,
                                    secondary: Icon(
                                      Icons.vibration_rounded,
                                      color: controller.hapticsEnabled
                                          ? theme.accentColor
                                          : theme.displayEquationColor,
                                    ),
                                    title: Text(
                                      'الاهتزاز اللمسي',
                                      style: TextStyle(
                                        color: theme.displayResultColor,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'اهتزاز خفيف عند لمس الأزرار',
                                      style: TextStyle(
                                        color: theme.displayEquationColor,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                  Divider(color: theme.dividerColor, height: 1),
                                  SwitchListTile(
                                    value: controller.soundEnabled,
                                    onChanged: (val) {
                                      controller.setSoundEnabled(val);
                                      controller.triggerTapFeedback();
                                    },
                                    activeThumbColor: theme.accentColor,
                                    secondary: Icon(
                                      controller.soundEnabled
                                          ? Icons.volume_up_rounded
                                          : Icons.volume_off_rounded,
                                      color: controller.soundEnabled
                                          ? theme.accentColor
                                          : theme.displayEquationColor,
                                    ),
                                    title: Text(
                                      'أصوات النقر',
                                      style: TextStyle(
                                        color: theme.displayResultColor,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'تشغيل صوت النقر عند الضغط',
                                      style: TextStyle(
                                        color: theme.displayEquationColor,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Permanent About App & Developer Section
                            Text(
                              'حول التطبيق وتواصل معنا',
                              style: TextStyle(
                                color: theme.accentColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 8),

                            AppSurface(
                              identity: theme,
                              backgroundColor: theme.backgroundColor,
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Container(
                                        width: 44,
                                        height: 44,
                                        decoration: BoxDecoration(
                                          color: theme.operatorButtonBg,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                        ),
                                        child: Icon(
                                          Icons.calculate_rounded,
                                          color: theme.operatorButtonText,
                                          size: 26,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'حاسبة الخولاني برو',
                                              style: TextStyle(
                                                color: theme.displayResultColor,
                                                fontSize: 17,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Text(
                                              'الإصدار 4.0.0 • Native-First UI',
                                              style: TextStyle(
                                                color: theme.accentColor,
                                                fontSize: 12,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    'آلة حاسبة علمية ومالية متكاملة، محوّل وحدات شامل، سجل عمليات دائم، و8 هويات بصرية أصلية بتصميم مخصص وعالي الأداء.',
                                    style: TextStyle(
                                      color: theme.displayEquationColor,
                                      fontSize: 13,
                                      height: 1.45,
                                    ),
                                  ),
                                  Divider(
                                    color: theme.dividerColor,
                                    height: 24,
                                  ),

                                  // Developer Info
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.person_outline_rounded,
                                        color: theme.accentColor,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'تصميم وتطوير المهندس',
                                              style: TextStyle(
                                                color:
                                                    theme.displayEquationColor,
                                                fontSize: 11,
                                              ),
                                            ),
                                            Text(
                                              'م. مبارك نجيب الخولاني',
                                              style: TextStyle(
                                                color: theme.displayResultColor,
                                                fontSize: 15,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),

                                  _buildContactTile(
                                    context: context,
                                    theme: theme,
                                    icon: Icons.email_outlined,
                                    label: 'البريد الإلكتروني',
                                    value: 'mubarkalkhawlani@gmail.com',
                                  ),
                                  const SizedBox(height: 8),
                                  _buildContactTile(
                                    context: context,
                                    theme: theme,
                                    icon: Icons.phone_outlined,
                                    label: 'رقم الهاتف / واتساب',
                                    value: '967770627983',
                                  ),
                                  const SizedBox(height: 8),
                                  _buildContactTile(
                                    context: context,
                                    theme: theme,
                                    icon: Icons.code_rounded,
                                    label: 'GitHub',
                                    value: 'https://github.com/mubarknajeeb',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildContactTile({
    required BuildContext context,
    required CalculatorTheme theme,
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Material(
      color: theme.surfaceColor,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _copyContact(context, theme, label, value),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: theme.accentColor, size: 18),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        color: theme.displayEquationColor,
                        fontSize: 11,
                      ),
                    ),
                    Text(
                      value,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: theme.displayResultColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.copy_rounded,
                size: 16,
                color: theme.displayEquationColor,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
