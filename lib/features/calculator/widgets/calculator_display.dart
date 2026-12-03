import 'package:flutter/material.dart';
import '../../../core/theme/calculator_theme.dart';
import '../../../design_system/design_system.dart';

class CalculatorDisplay extends StatelessWidget {
  final String equation;
  final String result;
  final CalculatorTheme? theme;

  const CalculatorDisplay({
    super.key,
    required this.equation,
    required this.result,
    this.theme,
  });

  @override
  Widget build(BuildContext context) {
    final t = theme ??
        Theme.of(context).extension<AppIdentityTheme>() ??
        AppIdentityTheme.auroraGlow;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: AppSurface(
        identity: t,
        elevated: true,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Active Identity Pill
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                  decoration: BoxDecoration(
                    color: t.badgeBg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: t.accentColor.withAlpha(70),
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    t.nameArabic,
                    style: TextStyle(
                      color: t.badgeText,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Text(
                  'اضغط مطولاً للنسخ',
                  style: TextStyle(
                    color: t.displayEquationColor.withAlpha(140),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 2),

            // Equation / Expression line
            IgnorePointer(
              ignoring: equation.isEmpty,
              child: AnimatedOpacity(
                duration: AppMotionScheme.durationOrZero(
                  context,
                  AppMotionScheme.fast,
                ),
                opacity: equation.isNotEmpty ? 1.0 : 0.0,
                child: Container(
                  alignment: Alignment.centerRight,
                  height: 28,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    reverse: true,
                    child: Text(
                      equation.isNotEmpty ? equation : ' ',
                      style: TextStyle(
                        color: t.displayEquationColor,
                        fontSize: 20,
                        fontWeight: FontWeight.w400,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Main result / input line
            Expanded(
              child: Align(
                alignment: Alignment.bottomRight,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerRight,
                  child: Text(
                    result.isEmpty ? '0' : result,
                    maxLines: 1,
                    style: TextStyle(
                      color: t.displayResultColor,
                      fontSize: 68,
                      fontWeight: FontWeight.w300,
                      letterSpacing: -1,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
