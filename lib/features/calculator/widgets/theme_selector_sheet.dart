import 'package:flutter/material.dart';
import '../../../core/theme/calculator_theme.dart';
import '../../../design_system/design_system.dart';
import '../controllers/calculator_controller.dart';

class ThemeSelectorSheet extends StatelessWidget {
  final CalculatorController controller;

  const ThemeSelectorSheet({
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
      builder: (_) => ThemeSelectorSheet(controller: controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeTheme = controller.theme;

    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.45,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Material(
          color: activeTheme.surfaceColor,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          clipBehavior: Clip.antiAlias,
          child: Container(
            decoration: BoxDecoration(
              border: Border.all(
                color: activeTheme.borderColor,
                width: 1,
              ),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            ),
            child: SafeArea(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 12),
                  // Handle bar
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: activeTheme.displayEquationColor.withAlpha(90),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),

                  // Header Row
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.palette_rounded,
                              color: activeTheme.accentColor,
                              size: 24,
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'الهويات البصرية',
                                  style: TextStyle(
                                    color: activeTheme.displayResultColor,
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '8 أنماط تصميمية أصلية (Native-First)',
                                  style: TextStyle(
                                    color: activeTheme.displayEquationColor,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.close_rounded,
                            color: activeTheme.displayEquationColor,
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  Divider(color: activeTheme.dividerColor, height: 1),

                  // Identity Cards List
                  Expanded(
                    child: ListView.separated(
                      controller: scrollController,
                      padding: const EdgeInsets.all(16),
                      itemCount: CalculatorTheme.allThemes.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final itemTheme = CalculatorTheme.allThemes[index];
                        final isSelected =
                            itemTheme.identityType == controller.themeType;

                        return InkWell(
                          onTap: () {
                            controller.triggerSelectFeedback();
                            controller.setTheme(itemTheme.identityType);
                            Navigator.of(context).pop();
                          },
                          borderRadius: BorderRadius.circular(18),
                          child: AnimatedContainer(
                            duration: AppMotionScheme.durationOrZero(
                              context,
                              AppMotionScheme.fast,
                            ),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: itemTheme.backgroundColor,
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: isSelected
                                    ? itemTheme.accentColor
                                    : itemTheme.borderColor,
                                width: isSelected ? 2.2 : 1.0,
                              ),
                              boxShadow: isSelected
                                  ? [
                                      BoxShadow(
                                        color: itemTheme.accentColor.withAlpha(65),
                                        blurRadius: 12,
                                        spreadRadius: 1,
                                      ),
                                    ]
                                  : [],
                            ),
                            child: Row(
                              children: [
                                // Live Miniature Identity Button Preview
                                SizedBox(
                                  width: 48,
                                  height: 48,
                                  child: AppSurface(
                                    identity: itemTheme,
                                    backgroundColor: itemTheme.operatorButtonBg,
                                    glowing: itemTheme.identityType ==
                                        AppIdentityType.auroraGlow,
                                    child: Center(
                                      child: Text(
                                        '=',
                                        style: TextStyle(
                                          color: itemTheme.operatorButtonText,
                                          fontSize: 22,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 14),

                                // Title, English Name & Tagline
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Wrap(
                                        spacing: 8,
                                        runSpacing: 2,
                                        crossAxisAlignment:
                                            WrapCrossAlignment.center,
                                        children: [
                                          Text(
                                            itemTheme.nameArabic,
                                            style: TextStyle(
                                              color: itemTheme.displayResultColor,
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          Text(
                                            '• ${itemTheme.name}',
                                            style: TextStyle(
                                              color: itemTheme.accentColor,
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        itemTheme.taglineArabic,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color: itemTheme.displayEquationColor,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),

                                // Checkmark indicator
                                Icon(
                                  isSelected
                                      ? Icons.check_circle_rounded
                                      : Icons.circle_outlined,
                                  color: isSelected
                                      ? itemTheme.accentColor
                                      : itemTheme.displayEquationColor.withAlpha(90),
                                  size: isSelected ? 24 : 20,
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
