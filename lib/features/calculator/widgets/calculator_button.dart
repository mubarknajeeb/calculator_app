import 'package:flutter/material.dart';
import '../../../core/theme/calculator_theme.dart';
import '../../../design_system/design_system.dart';

enum ButtonVariant {
  number,
  function,
  operator,
  action,
}

class CalculatorButton extends StatelessWidget {
  final String text;
  final IconData? icon;
  final ButtonVariant variant;
  final VoidCallback onTap;
  final int flex;
  final double? fontSize;
  final CalculatorTheme? theme;
  final Color? backgroundColor;
  final Color? textColor;
  final bool hapticsEnabled;
  final bool soundEnabled;

  const CalculatorButton({
    super.key,
    required this.text,
    this.icon,
    this.variant = ButtonVariant.number,
    required this.onTap,
    this.flex = 1,
    this.fontSize,
    this.theme,
    this.backgroundColor,
    this.textColor,
    this.hapticsEnabled = true,
    this.soundEnabled = false,
  });

  Color _getBackgroundColor(AppIdentityTheme t) {
    if (backgroundColor != null) return backgroundColor!;
    switch (variant) {
      case ButtonVariant.number:
        return t.numberButtonBg;
      case ButtonVariant.operator:
        return t.operatorButtonBg;
      case ButtonVariant.action:
        return t.actionButtonBg;
      case ButtonVariant.function:
        return t.scientificButtonBg;
    }
  }

  Color _getTextColor(AppIdentityTheme t) {
    if (textColor != null) return textColor!;
    switch (variant) {
      case ButtonVariant.number:
        return t.numberButtonText;
      case ButtonVariant.operator:
        return t.operatorButtonText;
      case ButtonVariant.action:
        return t.actionButtonText;
      case ButtonVariant.function:
        return t.scientificButtonText;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = theme ??
        Theme.of(context).extension<AppIdentityTheme>() ??
        AppIdentityTheme.auroraGlow;
    final bgColor = _getBackgroundColor(t);
    final fgColor = _getTextColor(t);
    final isPrimaryCta = text == '=';

    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(5.0),
        child: AppPressable(
          identity: t,
          hapticsEnabled: hapticsEnabled,
          soundEnabled: soundEnabled,
          onTap: onTap,
          builder: (context, isPressed) {
            return AppSurface(
              identity: t,
              backgroundColor: bgColor,
              isPressed: isPressed,
              glowing: isPrimaryCta,
              child: Center(
                child: icon != null
                    ? Icon(icon, color: fgColor, size: 26)
                    : Text(
                        text,
                        style: TextStyle(
                          color: fgColor,
                          fontSize: fontSize ?? 26,
                          fontWeight: variant == ButtonVariant.operator
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}
