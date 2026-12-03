import 'package:flutter/foundation.dart';
import '../../../core/theme/calculator_theme.dart';
import '../../../core/utils/feedback_helper.dart';
import '../models/calculation_record.dart';
import '../models/calculator_state.dart';
import '../services/expression_evaluator.dart';
import '../services/history_persistence_service.dart';

class CalculatorController extends ChangeNotifier {
  final HistoryPersistenceService? _persistenceService;
  CalculatorState _state = const CalculatorState();

  double? _firstOperand;
  String? _operator;
  bool _shouldResetInput = false;
  bool _hasCalculated = false;

  CalculatorController({HistoryPersistenceService? persistenceService})
      : _persistenceService = persistenceService ?? HistoryPersistenceService() {
    _loadPersistedState();
  }

  Future<void> _loadPersistedState() async {
    final service = _persistenceService;
    if (service == null) return;
    try {
      final savedHistory = await service.loadHistory();
      final savedTheme = await service.loadTheme();
      final savedRadian = await service.loadIsRadian();
      final savedScientific = await service.loadIsScientific();

      _state = _state.copyWith(
        history: savedHistory,
        themeType: savedTheme ?? _state.themeType,
        isRadian: savedRadian ?? _state.isRadian,
        isScientific: savedScientific ?? _state.isScientific,
      );
      notifyListeners();
    } catch (_) {}
  }

  CalculatorState get state => _state;
  String get equation => _state.equation;
  String get result => _state.result;
  bool get isError => _state.isError;
  bool get isScientific => _state.isScientific;
  bool get isRadian => _state.isRadian;
  CalculatorThemeType get themeType => _state.themeType;
  CalculatorTheme get theme => CalculatorTheme.fromType(_state.themeType);
  bool get hapticsEnabled => _state.hapticsEnabled;
  bool get soundEnabled => _state.soundEnabled;
  List<CalculationRecord> get history => _state.history;

  void setHapticsEnabled(bool enabled) {
    if (_state.hapticsEnabled != enabled) {
      _state = _state.copyWith(hapticsEnabled: enabled);
      notifyListeners();
    }
  }

  void setSoundEnabled(bool enabled) {
    if (_state.soundEnabled != enabled) {
      _state = _state.copyWith(soundEnabled: enabled);
      notifyListeners();
    }
  }

  void triggerTapFeedback() {
    FeedbackHelper.tap(
      hapticsEnabled: _state.hapticsEnabled,
      soundEnabled: _state.soundEnabled,
    );
  }

  void triggerSelectFeedback() {
    FeedbackHelper.select(
      hapticsEnabled: _state.hapticsEnabled,
      soundEnabled: _state.soundEnabled,
    );
  }

  void triggerMediumFeedback() {
    FeedbackHelper.medium(
      hapticsEnabled: _state.hapticsEnabled,
      soundEnabled: _state.soundEnabled,
    );
  }

  void setTheme(CalculatorThemeType type) {
    if (_state.themeType != type) {
      _state = _state.copyWith(themeType: type);
      _persistenceService?.saveTheme(type);
      notifyListeners();
    }
  }

  void toggleScientific() {
    final next = !_state.isScientific;
    _state = _state.copyWith(isScientific: next);
    _persistenceService?.saveIsScientific(next);
    notifyListeners();
  }

  void toggleAngleUnit() {
    final next = !_state.isRadian;
    _state = _state.copyWith(isRadian: next);
    _persistenceService?.saveIsRadian(next);
    notifyListeners();
  }

  bool pasteText(String raw, {bool replace = false}) {
    final cleaned = raw.trim().replaceAll(',', '');
    if (cleaned.isEmpty) return false;

    // Check if it's a valid number
    final numVal = double.tryParse(cleaned);
    if (numVal != null) {
      final formatted = _formatNumber(numVal);
      if (replace ||
          _state.isError ||
          _hasCalculated ||
          _state.result == '0' ||
          _shouldResetInput) {
        _firstOperand = null;
        _operator = null;
        _hasCalculated = false;
        _state = _state.copyWith(
          equation: replace ? '' : _state.equation,
          result: formatted,
          isError: false,
        );
        _shouldResetInput = false;
      } else {
        _state = _state.copyWith(result: _state.result + formatted);
      }
      notifyListeners();
      return true;
    }

    // Check if it's a valid mathematical expression
    final eval = ExpressionEvaluator(isRadian: _state.isRadian).evaluate(cleaned);
    if (eval.isSuccess) {
      _state = _state.copyWith(
        result: cleaned,
        isError: false,
      );
      _shouldResetInput = false;
      _hasCalculated = false;
      notifyListeners();
      return true;
    }

    return false;
  }

  void onButtonPressed(String buttonText) {
    if (buttonText == 'AC') {
      clear();
    } else if (buttonText == '⌫') {
      delete();
    } else if (buttonText == '+/-') {
      toggleSign();
    } else if (buttonText == '%') {
      percentage();
    } else if (buttonText == '=') {
      calculate();
    } else if (['+', '-', '×', '÷'].contains(buttonText)) {
      setOperator(buttonText);
    } else if (buttonText == '.') {
      inputDecimal();
    } else if (RegExp(r'^[0-9]$').hasMatch(buttonText)) {
      inputDigit(buttonText);
    } else if (['sin', 'cos', 'tan', 'ln', 'log', '√'].contains(buttonText)) {
      inputFunction(buttonText);
    } else if (buttonText == '(' || buttonText == ')') {
      inputParenthesis(buttonText);
    } else if (buttonText == 'π' || buttonText == 'e') {
      inputConstant(buttonText);
    } else if (buttonText == '^') {
      inputOperator('^');
    } else if (buttonText == 'x²') {
      inputPowerTwo();
    } else if (buttonText == 'DEG' || buttonText == 'RAD') {
      toggleAngleUnit();
    }
  }

  void inputDigit(String digit) {
    if (_state.isError || _hasCalculated) {
      _firstOperand = null;
      _operator = null;
      _hasCalculated = false;
      _state = _state.copyWith(
        equation: '',
        result: digit,
        isError: false,
      );
      _shouldResetInput = false;
      notifyListeners();
      return;
    }

    if (_shouldResetInput) {
      _state = _state.copyWith(result: digit);
      _shouldResetInput = false;
    } else {
      if (_state.result == '0') {
        _state = _state.copyWith(result: digit);
      } else {
        if (_state.result.replaceAll(RegExp(r'[^0-9]'), '').length >= 18) {
          return;
        }
        _state = _state.copyWith(result: _state.result + digit);
      }
    }
    notifyListeners();
  }

  void inputDecimal() {
    if (_state.isError || _hasCalculated) {
      _firstOperand = null;
      _operator = null;
      _hasCalculated = false;
      _state = _state.copyWith(
        equation: '',
        result: '0.',
        isError: false,
      );
      _shouldResetInput = false;
      notifyListeners();
      return;
    }

    if (_shouldResetInput) {
      _state = _state.copyWith(result: '0.');
      _shouldResetInput = false;
    } else if (!_state.result.contains('.')) {
      _state = _state.copyWith(result: '${_state.result}.');
    }
    notifyListeners();
  }

  void inputFunction(String fn) {
    final fnCall = '$fn(';
    if (_state.isError || _hasCalculated || _state.result == '0' || _shouldResetInput) {
      _firstOperand = null;
      _operator = null;
      _hasCalculated = false;
      _state = _state.copyWith(
        equation: '',
        result: fnCall,
        isError: false,
      );
      _shouldResetInput = false;
    } else {
      _state = _state.copyWith(result: _state.result + fnCall);
    }
    notifyListeners();
  }

  void inputParenthesis(String paren) {
    if (_state.isError || _hasCalculated) {
      _firstOperand = null;
      _operator = null;
      _hasCalculated = false;
      _state = _state.copyWith(
        equation: '',
        result: paren,
        isError: false,
      );
      _shouldResetInput = false;
    } else if (_shouldResetInput) {
      _state = _state.copyWith(result: paren);
      _shouldResetInput = false;
    } else if (_state.result == '0' && paren == '(') {
      _state = _state.copyWith(result: '(');
    } else {
      _state = _state.copyWith(result: _state.result + paren);
    }
    notifyListeners();
  }

  void inputConstant(String constant) {
    if (_state.isError || _hasCalculated || _state.result == '0' || _shouldResetInput) {
      _firstOperand = null;
      _operator = null;
      _hasCalculated = false;
      _state = _state.copyWith(
        equation: '',
        result: constant,
        isError: false,
      );
      _shouldResetInput = false;
    } else {
      _state = _state.copyWith(result: _state.result + constant);
    }
    notifyListeners();
  }

  void inputOperator(String op) {
    if (_state.isError) return;
    _state = _state.copyWith(result: '${_state.result}$op');
    _shouldResetInput = false;
    notifyListeners();
  }

  void inputPowerTwo() {
    if (_state.isError) return;
    _state = _state.copyWith(result: '${_state.result}^2');
    _shouldResetInput = false;
    notifyListeners();
  }

  void setOperator(String newOperator) {
    if (_state.isError) return;

    // If result contains complex expressions (parentheses or functions), append operator
    if (_containsComplexExpression(_state.result)) {
      _state = _state.copyWith(result: '${_state.result} $newOperator ');
      _shouldResetInput = false;
      notifyListeners();
      return;
    }

    final currentVal = double.tryParse(_state.result) ?? 0.0;

    if (_operator != null && !_shouldResetInput && _firstOperand != null) {
      final intermediate = _compute(_firstOperand!, _operator!, currentVal);
      if (intermediate == null) {
        _handleDivisionByZero();
        return;
      }
      _firstOperand = intermediate;
      _state = _state.copyWith(
        equation: '${_formatNumber(_firstOperand!)} $newOperator',
        result: _formatNumber(_firstOperand!),
      );
    } else {
      _firstOperand = currentVal;
      _state = _state.copyWith(
        equation: '${_formatNumber(_firstOperand!)} $newOperator',
      );
    }

    _operator = newOperator;
    _shouldResetInput = true;
    _hasCalculated = false;
    notifyListeners();
  }

  void calculate() {
    if (_state.isError) return;

    String fullExpr;
    if (_operator != null && _firstOperand != null && !_shouldResetInput) {
      fullExpr = '${_formatNumber(_firstOperand!)} $_operator ${_state.result}';
    } else if (_operator != null && _firstOperand != null && _shouldResetInput) {
      fullExpr = '${_formatNumber(_firstOperand!)} $_operator ${_formatNumber(_firstOperand!)}';
    } else {
      fullExpr = _state.result;
    }

    // Evaluate with ExpressionEvaluator
    final evaluator = ExpressionEvaluator(isRadian: _state.isRadian);
    final evalResult = evaluator.evaluate(fullExpr);

    if (!evalResult.isSuccess) {
      _state = _state.copyWith(
        equation: '$fullExpr =',
        result: evalResult.error ?? 'Error',
        isError: true,
      );
      _firstOperand = null;
      _operator = null;
      _shouldResetInput = true;
      _hasCalculated = false;
      notifyListeners();
      return;
    }

    final calculatedValue = evalResult.value!;
    final formattedRes = _formatNumber(calculatedValue);
    final equationStr = '$fullExpr =';

    final newRecord = CalculationRecord(
      equation: equationStr,
      result: formattedRes,
    );

    final newHistory = [newRecord, ..._state.history];
    _state = _state.copyWith(
      equation: equationStr,
      result: formattedRes,
      isError: false,
      history: newHistory,
    );
    _persistenceService?.saveHistory(newHistory);

    _firstOperand = calculatedValue;
    _operator = null;
    _shouldResetInput = true;
    _hasCalculated = true;
    notifyListeners();
  }

  void toggleSign() {
    if (_state.isError || _state.result == '0') return;

    if (_state.result.startsWith('-')) {
      _state = _state.copyWith(result: _state.result.substring(1));
    } else {
      _state = _state.copyWith(result: '-${_state.result}');
    }
    notifyListeners();
  }

  void percentage() {
    if (_state.isError) return;

    final currentVal = double.tryParse(_state.result) ?? 0.0;
    double percentVal;

    if (_operator != null && _firstOperand != null && (_operator == '+' || _operator == '-')) {
      percentVal = _firstOperand! * (currentVal / 100.0);
    } else {
      percentVal = currentVal / 100.0;
    }

    _state = _state.copyWith(result: _formatNumber(percentVal));
    notifyListeners();
  }

  void delete() {
    if (_state.isError || _hasCalculated) {
      clear();
      return;
    }

    if (_shouldResetInput) {
      _state = _state.copyWith(result: '0');
      notifyListeners();
      return;
    }

    if (_state.result.length > 1) {
      // Check for multi-char function tokens (e.g. sin(, cos(, tan(, log(, ln()
      final fnTokens = ['sin(', 'cos(', 'tan(', 'log(', 'ln(', '√('];
      for (final fn in fnTokens) {
        if (_state.result.endsWith(fn)) {
          final newStr = _state.result.substring(0, _state.result.length - fn.length);
          _state = _state.copyWith(result: newStr.isEmpty ? '0' : newStr);
          notifyListeners();
          return;
        }
      }

      if (_state.result.length == 2 && _state.result.startsWith('-')) {
        _state = _state.copyWith(result: '0');
      } else {
        _state = _state.copyWith(
          result: _state.result.substring(0, _state.result.length - 1),
        );
      }
    } else {
      _state = _state.copyWith(result: '0');
    }
    notifyListeners();
  }

  void clear() {
    _firstOperand = null;
    _operator = null;
    _shouldResetInput = false;
    _hasCalculated = false;
    _state = _state.copyWith(
      equation: '',
      result: '0',
      isError: false,
    );
    notifyListeners();
  }

  void clearHistory() {
    _state = _state.copyWith(history: []);
    _persistenceService?.clearHistory();
    notifyListeners();
  }

  void deleteHistoryItem(String id) {
    final updated = _state.history.where((item) => item.id != id).toList();
    _state = _state.copyWith(history: updated);
    _persistenceService?.saveHistory(updated);
    notifyListeners();
  }

  String exportHistoryAsText() {
    if (_state.history.isEmpty) return 'لا توجد عمليات سابقة.';
    final buffer = StringBuffer('=== سجل العمليات الحسابية ===\n\n');
    for (final item in _state.history) {
      buffer.writeln('${item.formattedDate}  ${item.formattedTime}');
      buffer.writeln('${item.equation} ${item.result}');
      buffer.writeln('--------------------------------');
    }
    return buffer.toString().trim();
  }

  void recallHistory(CalculationRecord record) {
    _firstOperand = double.tryParse(record.result);
    _operator = null;
    _shouldResetInput = true;
    _hasCalculated = true;
    _state = _state.copyWith(
      equation: record.equation,
      result: record.result,
      isError: false,
    );
    notifyListeners();
  }

  bool _containsComplexExpression(String s) {
    return s.contains('(') ||
        s.contains(')') ||
        s.contains('sin') ||
        s.contains('cos') ||
        s.contains('tan') ||
        s.contains('log') ||
        s.contains('ln') ||
        s.contains('√') ||
        s.contains('^');
  }

  double? _compute(double a, String op, double b) {
    switch (op) {
      case '+':
        return a + b;
      case '-':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        if (b == 0.0) return null;
        return a / b;
      default:
        return b;
    }
  }

  void _handleDivisionByZero() {
    _state = _state.copyWith(
      equation: _firstOperand != null ? '${_formatNumber(_firstOperand!)} ÷ 0 =' : '÷ 0 =',
      result: 'Cannot divide by 0',
      isError: true,
    );
    _firstOperand = null;
    _operator = null;
    _shouldResetInput = true;
    _hasCalculated = false;
    notifyListeners();
  }

  String _formatNumber(double val) {
    if (val.isNaN || val.isInfinite) return 'Error';

    if (val == val.roundToDouble() && val.abs() < 1e12) {
      return val.toInt().toString();
    }

    String str = val.toStringAsPrecision(10);
    if (str.contains('.')) {
      str = str.replaceAll(RegExp(r'0+$'), '');
      str = str.replaceAll(RegExp(r'\.$'), '');
    }
    return str;
  }
}
