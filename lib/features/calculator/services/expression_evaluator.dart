import 'dart:math' as math;

class EvaluationResult {
  final double? value;
  final String? error;

  const EvaluationResult.success(double val)
      : value = val,
        error = null;

  const EvaluationResult.failure(String err)
      : value = null,
        error = err;

  bool get isSuccess => error == null;
}

class ExpressionEvaluator {
  final bool isRadian;

  const ExpressionEvaluator({this.isRadian = false});

  EvaluationResult evaluate(String rawExpression) {
    if (rawExpression.trim().isEmpty) {
      return const EvaluationResult.success(0.0);
    }

    try {
      final normalized = _normalizeExpression(rawExpression);
      final tokens = _tokenize(normalized);
      if (tokens.isEmpty) {
        return const EvaluationResult.success(0.0);
      }

      final parser = _Parser(tokens, isRadian);
      final result = parser.parse();
      if (result.isNaN || result.isInfinite) {
        return const EvaluationResult.failure('Error');
      }
      return EvaluationResult.success(result);
    } on _EvaluationException catch (e) {
      return EvaluationResult.failure(e.message);
    } catch (_) {
      return const EvaluationResult.failure('Invalid expression');
    }
  }

  String _normalizeExpression(String input) {
    var s = input
        .replaceAll('×', '*')
        .replaceAll('÷', '/')
        .replaceAll('−', '-')
        .replaceAll('√', 'sqrt')
        .replaceAll('π', 'pi');

    // Balance open parentheses if any
    int openCount = 0;
    for (int i = 0; i < s.length; i++) {
      if (s[i] == '(') openCount++;
      if (s[i] == ')') openCount--;
    }
    while (openCount > 0) {
      s += ')';
      openCount--;
    }
    return s;
  }

  List<_Token> _tokenize(String s) {
    final List<_Token> tokens = [];
    int i = 0;

    while (i < s.length) {
      final char = s[i];

      if (char == ' ' || char == '\t') {
        i++;
        continue;
      }

      if (_isDigit(char) || char == '.') {
        final start = i;
        bool hasDecimal = char == '.';
        i++;
        while (i < s.length && (_isDigit(s[i]) || (s[i] == '.' && !hasDecimal))) {
          if (s[i] == '.') hasDecimal = true;
          i++;
        }
        final numStr = s.substring(start, i);
        final val = double.tryParse(numStr);
        if (val == null) {
          throw _EvaluationException('Invalid number: $numStr');
        }
        _addTokenWithImplicitMult(tokens, _Token(_TokenType.number, val, numStr));
        continue;
      }

      if (_isAlpha(char)) {
        final start = i;
        while (i < s.length && _isAlpha(s[i])) {
          i++;
        }
        final ident = s.substring(start, i).toLowerCase();
        if (ident == 'pi') {
          _addTokenWithImplicitMult(tokens, _Token(_TokenType.number, math.pi, 'π'));
        } else if (ident == 'e') {
          _addTokenWithImplicitMult(tokens, _Token(_TokenType.number, math.e, 'e'));
        } else if (['sin', 'cos', 'tan', 'asin', 'acos', 'atan', 'log', 'ln', 'sqrt'].contains(ident)) {
          _addTokenWithImplicitMult(tokens, _Token(_TokenType.function, null, ident));
        } else {
          throw _EvaluationException('Unknown identifier: $ident');
        }
        continue;
      }

      if (char == '(') {
        _addTokenWithImplicitMult(tokens, _Token(_TokenType.lParen, null, '('));
        i++;
        continue;
      }

      if (char == ')') {
        tokens.add(_Token(_TokenType.rParen, null, ')'));
        i++;
        continue;
      }

      if (['+', '-', '*', '/', '%', '^'].contains(char)) {
        tokens.add(_Token(_TokenType.operator, null, char));
        i++;
        continue;
      }

      throw _EvaluationException('Unexpected character: $char');
    }

    return tokens;
  }

  void _addTokenWithImplicitMult(List<_Token> tokens, _Token newToken) {
    if (tokens.isNotEmpty) {
      final prev = tokens.last;
      if (prev.type == _TokenType.number || prev.type == _TokenType.rParen) {
        // e.g. 2(3) -> 2*(3) or (2)(3) -> (2)*(3) or 2pi -> 2*pi or 2sin(30) -> 2*sin(30)
        tokens.add(_Token(_TokenType.operator, null, '*'));
      }
    }
    tokens.add(newToken);
  }

  bool _isDigit(String c) => c.codeUnitAt(0) >= 48 && c.codeUnitAt(0) <= 57;
  bool _isAlpha(String c) {
    final code = c.codeUnitAt(0);
    return (code >= 65 && code <= 90) || (code >= 97 && code <= 122);
  }
}

enum _TokenType { number, operator, function, lParen, rParen }

class _Token {
  final _TokenType type;
  final double? numValue;
  final String text;

  _Token(this.type, this.numValue, this.text);

  @override
  String toString() => text;
}

class _Parser {
  final List<_Token> tokens;
  final bool isRadian;
  int _current = 0;

  _Parser(this.tokens, this.isRadian);

  double parse() {
    final result = _expression();
    if (!isAtEnd()) {
      throw _EvaluationException('Unexpected tokens remaining');
    }
    return result;
  }

  double _expression() {
    var left = _term();

    while (match(['+', '-'])) {
      final op = previous().text;
      final right = _term();
      if (op == '+') {
        left += right;
      } else {
        left -= right;
      }
    }
    return left;
  }

  double _term() {
    var left = _factor();

    while (match(['*', '/', '%'])) {
      final op = previous().text;
      final right = _factor();
      if (op == '*') {
        left *= right;
      } else if (op == '/') {
        if (right == 0.0) {
          throw _EvaluationException('Cannot divide by 0');
        }
        left /= right;
      } else if (op == '%') {
        left %= right;
      }
    }
    return left;
  }

  double _factor() {
    return _power();
  }

  double _power() {
    var base = _unary();

    if (match(['^'])) {
      final exponent = _power(); // right-associative
      return math.pow(base, exponent).toDouble();
    }
    return base;
  }

  double _unary() {
    if (match(['-'])) {
      return -_unary();
    }
    if (match(['+'])) {
      return _unary();
    }
    return _primary();
  }

  double _primary() {
    if (matchType(_TokenType.number)) {
      return previous().numValue!;
    }

    if (matchType(_TokenType.function)) {
      final fn = previous().text;
      consume(_TokenType.lParen, 'Expected "(" after $fn');
      final arg = _expression();
      consume(_TokenType.rParen, 'Expected ")" after argument to $fn');
      return _applyFunction(fn, arg);
    }

    if (matchType(_TokenType.lParen)) {
      final expr = _expression();
      consume(_TokenType.rParen, 'Expected ")"');
      return expr;
    }

    throw _EvaluationException('Expected number or expression');
  }

  double _applyFunction(String fn, double arg) {
    switch (fn) {
      case 'sin':
        final rad = isRadian ? arg : arg * math.pi / 180.0;
        final val = math.sin(rad);
        return _cleanFloat(val);
      case 'cos':
        final rad = isRadian ? arg : arg * math.pi / 180.0;
        final val = math.cos(rad);
        return _cleanFloat(val);
      case 'tan':
        if (!isRadian && (arg % 180 == 90 || arg % 180 == -90)) {
          throw _EvaluationException('Tangent undefined at ${arg.toInt()}°');
        }
        final rad = isRadian ? arg : arg * math.pi / 180.0;
        final val = math.tan(rad);
        return _cleanFloat(val);
      case 'asin':
        if (arg < -1.0 || arg > 1.0) {
          throw _EvaluationException('Invalid asin argument');
        }
        final rad = math.asin(arg);
        return isRadian ? rad : rad * 180.0 / math.pi;
      case 'acos':
        if (arg < -1.0 || arg > 1.0) {
          throw _EvaluationException('Invalid acos argument');
        }
        final rad = math.acos(arg);
        return isRadian ? rad : rad * 180.0 / math.pi;
      case 'atan':
        final rad = math.atan(arg);
        return isRadian ? rad : rad * 180.0 / math.pi;
      case 'log':
        if (arg <= 0) {
          throw _EvaluationException('Log undefined for non-positive values');
        }
        return math.log(arg) / math.ln10;
      case 'ln':
        if (arg <= 0) {
          throw _EvaluationException('Ln undefined for non-positive values');
        }
        return math.log(arg);
      case 'sqrt':
        if (arg < 0) {
          throw _EvaluationException('Square root undefined for negative values');
        }
        return math.sqrt(arg);
      default:
        throw _EvaluationException('Unknown function $fn');
    }
  }

  double _cleanFloat(double val) {
    if (val.abs() < 1e-15) return 0.0;
    if ((val - 1.0).abs() < 1e-15) return 1.0;
    if ((val + 1.0).abs() < 1e-15) return -1.0;
    return val;
  }

  bool match(List<String> opTexts) {
    if (isAtEnd()) return false;
    if (peek().type == _TokenType.operator && opTexts.contains(peek().text)) {
      _current++;
      return true;
    }
    return false;
  }

  bool matchType(_TokenType type) {
    if (isAtEnd()) return false;
    if (peek().type == type) {
      _current++;
      return true;
    }
    return false;
  }

  _Token consume(_TokenType type, String errorMsg) {
    if (check(type)) return advance();
    throw _EvaluationException(errorMsg);
  }

  bool check(_TokenType type) {
    if (isAtEnd()) return false;
    return peek().type == type;
  }

  _Token advance() {
    if (!isAtEnd()) _current++;
    return previous();
  }

  bool isAtEnd() => _current >= tokens.length;
  _Token peek() => tokens[_current];
  _Token previous() => tokens[_current - 1];
}

class _EvaluationException implements Exception {
  final String message;
  _EvaluationException(this.message);
  @override
  String toString() => message;
}
