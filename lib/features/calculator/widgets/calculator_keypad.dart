import 'package:flutter/material.dart';
import '../../../core/theme/calculator_theme.dart';
import 'calculator_button.dart';

class CalculatorKeypad extends StatelessWidget {
  final ValueChanged<String> onButtonPressed;
  final CalculatorTheme? theme;
  final bool hapticsEnabled;
  final bool soundEnabled;

  const CalculatorKeypad({
    super.key,
    required this.onButtonPressed,
    this.theme,
    this.hapticsEnabled = true,
    this.soundEnabled = false,
  });

  Widget _btn(
    String text, {
    ButtonVariant variant = ButtonVariant.number,
    IconData? icon,
  }) {
    return CalculatorButton(
      text: text,
      icon: icon,
      variant: variant,
      theme: theme,
      hapticsEnabled: hapticsEnabled,
      soundEnabled: soundEnabled,
      onTap: () => onButtonPressed(text),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 8.0),
      child: Column(
        children: [
          Expanded(
            child: Row(
              children: [
                _btn('AC', variant: ButtonVariant.action),
                _btn('+/-', variant: ButtonVariant.action),
                _btn('%', variant: ButtonVariant.action),
                _btn('÷', variant: ButtonVariant.operator),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                _btn('7'),
                _btn('8'),
                _btn('9'),
                _btn('×', variant: ButtonVariant.operator),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                _btn('4'),
                _btn('5'),
                _btn('6'),
                _btn('-', variant: ButtonVariant.operator),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                _btn('1'),
                _btn('2'),
                _btn('3'),
                _btn('+', variant: ButtonVariant.operator),
              ],
            ),
          ),
          Expanded(
            child: Row(
              children: [
                _btn('0'),
                _btn('.'),
                _btn(
                  '⌫',
                  icon: Icons.backspace_outlined,
                  variant: ButtonVariant.action,
                ),
                _btn('=', variant: ButtonVariant.operator),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
