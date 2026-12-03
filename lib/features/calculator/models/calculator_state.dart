import '../../../core/theme/calculator_theme.dart';
import 'calculation_record.dart';

class CalculatorState {
  final String equation;
  final String result;
  final bool isError;
  final bool isScientific;
  final bool isRadian;
  final CalculatorThemeType themeType;
  final bool hapticsEnabled;
  final bool soundEnabled;
  final List<CalculationRecord> history;

  const CalculatorState({
    this.equation = '',
    this.result = '0',
    this.isError = false,
    this.isScientific = false,
    this.isRadian = false,
    this.themeType = CalculatorThemeType.auroraGlow,
    this.hapticsEnabled = true,
    this.soundEnabled = false,
    this.history = const [],
  });

  CalculatorState copyWith({
    String? equation,
    String? result,
    bool? isError,
    bool? isScientific,
    bool? isRadian,
    CalculatorThemeType? themeType,
    bool? hapticsEnabled,
    bool? soundEnabled,
    List<CalculationRecord>? history,
  }) {
    return CalculatorState(
      equation: equation ?? this.equation,
      result: result ?? this.result,
      isError: isError ?? this.isError,
      isScientific: isScientific ?? this.isScientific,
      isRadian: isRadian ?? this.isRadian,
      themeType: themeType ?? this.themeType,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      history: history ?? this.history,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CalculatorState &&
        other.equation == equation &&
        other.result == result &&
        other.isError == isError &&
        other.isScientific == isScientific &&
        other.isRadian == isRadian &&
        other.themeType == themeType &&
        other.hapticsEnabled == hapticsEnabled &&
        other.soundEnabled == soundEnabled;
  }

  @override
  int get hashCode => Object.hash(
        equation,
        result,
        isError,
        isScientific,
        isRadian,
        themeType,
        hapticsEnabled,
        soundEnabled,
      );
}
