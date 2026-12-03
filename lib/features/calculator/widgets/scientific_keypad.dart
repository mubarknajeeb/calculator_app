import 'package:flutter/material.dart';
import '../../../core/theme/calculator_theme.dart';
import 'calculator_button.dart';

class ScientificKeypad extends StatelessWidget {
  final bool isRadian;
  final ValueChanged<String> onButtonPressed;
  final CalculatorTheme? theme;
  final bool hapticsEnabled;
  final bool soundEnabled;

  const ScientificKeypad({
    super.key,
    required this.isRadian,
    required this.onButtonPressed,
    this.theme,
    this.hapticsEnabled = true,
    this.soundEnabled = false,
  });

  Widget _btn(
    String text, {
    ButtonVariant variant = ButtonVariant.function,
    double fontSize = 18,
  }) {
    return CalculatorButton(
      text: text,
      variant: variant,
      fontSize: fontSize,
      theme: theme,
      hapticsEnabled: hapticsEnabled,
      soundEnabled: soundEnabled,
      onTap: () => onButtonPressed(text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14.0),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                _btn(
                  isRadian ? 'RAD' : 'DEG',
                  variant: ButtonVariant.action,
                  fontSize: 16,
                ),
                _btn('sin'),
                _btn('cos'),
                _btn('tan'),
                _btn('π', fontSize: 20),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                _btn('ln'),
                _btn('log'),
                _btn('√', fontSize: 20),
                _btn('x²'),
                _btn('^', fontSize: 20),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                _btn('(', fontSize: 20),
                _btn(')', fontSize: 20),
                _btn('e', fontSize: 20),
                _btn('+/-'),
                _btn('%'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
