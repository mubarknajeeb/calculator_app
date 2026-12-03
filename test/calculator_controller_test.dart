import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:calculator_app/core/theme/calculator_theme.dart';
import 'package:calculator_app/features/calculator/controllers/calculator_controller.dart';
import 'package:calculator_app/features/calculator/models/calculation_record.dart';
import 'package:calculator_app/features/calculator/services/financial_tools_service.dart';
import 'package:calculator_app/features/calculator/services/history_persistence_service.dart';
import 'package:calculator_app/features/calculator/services/unit_converter_service.dart';

void main() {
  late CalculatorController controller;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    controller = CalculatorController();
  });

  tearDown(() {
    controller.dispose();
  });

  group('CalculatorController - Basic Inputs', () {
    test('Initial state is zero and empty equation', () {
      expect(controller.result, '0');
      expect(controller.equation, '');
      expect(controller.isError, false);
    });

    test('Input digits sequentially', () {
      controller.onButtonPressed('1');
      controller.onButtonPressed('2');
      controller.onButtonPressed('3');
      expect(controller.result, '123');
    });

    test('Input decimal point correctly', () {
      controller.onButtonPressed('0');
      controller.onButtonPressed('.');
      controller.onButtonPressed('5');
      expect(controller.result, '0.5');

      // Second decimal point is ignored
      controller.onButtonPressed('.');
      expect(controller.result, '0.5');
    });

    test('Toggle sign +/- toggles positive and negative', () {
      controller.onButtonPressed('9');
      controller.onButtonPressed('+/-');
      expect(controller.result, '-9');

      controller.onButtonPressed('+/-');
      expect(controller.result, '9');
    });

    test('Backspace deletes last character', () {
      controller.onButtonPressed('1');
      controller.onButtonPressed('2');
      controller.onButtonPressed('3');
      controller.onButtonPressed('⌫');
      expect(controller.result, '12');

      controller.onButtonPressed('⌫');
      expect(controller.result, '1');

      controller.onButtonPressed('⌫');
      expect(controller.result, '0');
    });

    test('AC clears all states', () {
      controller.onButtonPressed('5');
      controller.onButtonPressed('+');
      controller.onButtonPressed('5');
      controller.onButtonPressed('AC');

      expect(controller.result, '0');
      expect(controller.equation, '');
      expect(controller.isError, false);
    });
  });

  group('CalculatorController - Arithmetic Operations', () {
    test('Addition: 15 + 27 = 42', () {
      controller.onButtonPressed('1');
      controller.onButtonPressed('5');
      controller.onButtonPressed('+');
      controller.onButtonPressed('2');
      controller.onButtonPressed('7');
      controller.onButtonPressed('=');

      expect(controller.result, '42');
      expect(controller.equation, '15 + 27 =');
    });

    test('Subtraction: 100 - 35 = 65', () {
      controller.onButtonPressed('1');
      controller.onButtonPressed('0');
      controller.onButtonPressed('0');
      controller.onButtonPressed('-');
      controller.onButtonPressed('3');
      controller.onButtonPressed('5');
      controller.onButtonPressed('=');

      expect(controller.result, '65');
      expect(controller.equation, '100 - 35 =');
    });

    test('Multiplication: 8 × 9 = 72', () {
      controller.onButtonPressed('8');
      controller.onButtonPressed('×');
      controller.onButtonPressed('9');
      controller.onButtonPressed('=');

      expect(controller.result, '72');
      expect(controller.equation, '8 × 9 =');
    });

    test('Division: 81 ÷ 9 = 9', () {
      controller.onButtonPressed('8');
      controller.onButtonPressed('1');
      controller.onButtonPressed('÷');
      controller.onButtonPressed('9');
      controller.onButtonPressed('=');

      expect(controller.result, '9');
      expect(controller.equation, '81 ÷ 9 =');
    });

    test('Division by zero displays error', () {
      controller.onButtonPressed('7');
      controller.onButtonPressed('÷');
      controller.onButtonPressed('0');
      controller.onButtonPressed('=');

      expect(controller.result, 'Cannot divide by 0');
      expect(controller.isError, true);
    });

    test('Floating point accuracy: 0.1 + 0.2 = 0.3', () {
      controller.onButtonPressed('0');
      controller.onButtonPressed('.');
      controller.onButtonPressed('1');
      controller.onButtonPressed('+');
      controller.onButtonPressed('0');
      controller.onButtonPressed('.');
      controller.onButtonPressed('2');
      controller.onButtonPressed('=');

      expect(controller.result, '0.3');
    });

    test('Chained calculations: 2 + 3 × 4 = 20', () {
      controller.onButtonPressed('2');
      controller.onButtonPressed('+');
      controller.onButtonPressed('3');
      controller.onButtonPressed('×');
      expect(controller.result, '5');

      controller.onButtonPressed('4');
      controller.onButtonPressed('=');
      expect(controller.result, '20');
    });

    test('Changing operator before second operand: 5 + -> × 4 = 20', () {
      controller.onButtonPressed('5');
      controller.onButtonPressed('+');
      controller.onButtonPressed('×'); // Switch to multiply
      controller.onButtonPressed('4');
      controller.onButtonPressed('=');

      expect(controller.result, '20');
      expect(controller.equation, '5 × 4 =');
    });

    test('Percentage: 100 + 10% = 110', () {
      controller.onButtonPressed('1');
      controller.onButtonPressed('0');
      controller.onButtonPressed('0');
      controller.onButtonPressed('+');
      controller.onButtonPressed('1');
      controller.onButtonPressed('0');
      controller.onButtonPressed('%');
      controller.onButtonPressed('=');

      expect(controller.result, '110');
    });
  });

  group('CalculatorController - History Management', () {
    test('Successful calculation saves record to history', () {
      expect(controller.history, isEmpty);

      controller.onButtonPressed('1');
      controller.onButtonPressed('2');
      controller.onButtonPressed('+');
      controller.onButtonPressed('8');
      controller.onButtonPressed('=');

      expect(controller.history.length, 1);
      expect(controller.history.first.equation, '12 + 8 =');
      expect(controller.history.first.result, '20');
    });

    test('AC clears current calculation but keeps history intact', () {
      controller.onButtonPressed('3');
      controller.onButtonPressed('×');
      controller.onButtonPressed('5');
      controller.onButtonPressed('=');

      expect(controller.history.length, 1);

      controller.onButtonPressed('AC');
      expect(controller.result, '0');
      expect(controller.history.length, 1);
    });

    test('Clear history empties the history list', () {
      controller.onButtonPressed('4');
      controller.onButtonPressed('+');
      controller.onButtonPressed('4');
      controller.onButtonPressed('=');

      expect(controller.history.length, 1);

      controller.clearHistory();
      expect(controller.history, isEmpty);
    });

    test('Delete specific history item', () {
      controller.onButtonPressed('2');
      controller.onButtonPressed('+');
      controller.onButtonPressed('2');
      controller.onButtonPressed('=');

      controller.onButtonPressed('3');
      controller.onButtonPressed('+');
      controller.onButtonPressed('3');
      controller.onButtonPressed('=');

      expect(controller.history.length, 2);
      final firstItemId = controller.history.first.id;

      controller.deleteHistoryItem(firstItemId);
      expect(controller.history.length, 1);
      expect(controller.history.any((r) => r.id == firstItemId), false);
    });

    test('Recall history restores calculation into display', () {
      controller.onButtonPressed('7');
      controller.onButtonPressed('×');
      controller.onButtonPressed('6');
      controller.onButtonPressed('=');

      final record = controller.history.first;
      expect(record.result, '42');

      controller.onButtonPressed('AC');
      expect(controller.result, '0');

      controller.recallHistory(record);
      expect(controller.result, '42');
      expect(controller.equation, '7 × 6 =');
    });
  });

  group('CalculatorController - Scientific Mode', () {
    test('Toggle scientific mode and angle units', () {
      expect(controller.isScientific, false);
      expect(controller.isRadian, false);

      controller.toggleScientific();
      expect(controller.isScientific, true);

      controller.toggleAngleUnit();
      expect(controller.isRadian, true);

      controller.onButtonPressed('RAD');
      expect(controller.isRadian, false);
    });

    test('Trigonometric operations in Degrees (DEG)', () {
      // sin(30) = 0.5
      controller.onButtonPressed('sin');
      controller.onButtonPressed('3');
      controller.onButtonPressed('0');
      controller.onButtonPressed(')');
      controller.onButtonPressed('=');
      expect(controller.result, '0.5');

      // cos(60) = 0.5
      controller.onButtonPressed('cos');
      controller.onButtonPressed('6');
      controller.onButtonPressed('0');
      controller.onButtonPressed(')');
      controller.onButtonPressed('=');
      expect(controller.result, '0.5');

      // tan(45) = 1
      controller.onButtonPressed('tan');
      controller.onButtonPressed('4');
      controller.onButtonPressed('5');
      controller.onButtonPressed(')');
      controller.onButtonPressed('=');
      expect(controller.result, '1');
    });

    test('Trigonometric operations in Radians (RAD)', () {
      controller.toggleAngleUnit();
      expect(controller.isRadian, true);

      // cos(π) = -1
      controller.onButtonPressed('cos');
      controller.onButtonPressed('π');
      controller.onButtonPressed(')');
      controller.onButtonPressed('=');
      expect(controller.result, '-1');
    });

    test('Powers, Squares, and Roots', () {
      // 2 ^ 3 = 8
      controller.onButtonPressed('2');
      controller.onButtonPressed('^');
      controller.onButtonPressed('3');
      controller.onButtonPressed('=');
      expect(controller.result, '8');

      // 7 x² = 49
      controller.onButtonPressed('7');
      controller.onButtonPressed('x²');
      controller.onButtonPressed('=');
      expect(controller.result, '49');

      // √(25) = 5
      controller.onButtonPressed('√');
      controller.onButtonPressed('2');
      controller.onButtonPressed('5');
      controller.onButtonPressed(')');
      controller.onButtonPressed('=');
      expect(controller.result, '5');
    });

    test('Parentheses with Precedence: (2 + 3) × 4 = 20', () {
      controller.onButtonPressed('(');
      controller.onButtonPressed('2');
      controller.onButtonPressed('+');
      controller.onButtonPressed('3');
      controller.onButtonPressed(')');
      controller.onButtonPressed('×');
      controller.onButtonPressed('4');
      controller.onButtonPressed('=');
      expect(controller.result, '20');
    });

    test('Logarithmic functions: log(100) = 2, ln(e) = 1', () {
      // log(100) = 2
      controller.onButtonPressed('log');
      controller.onButtonPressed('1');
      controller.onButtonPressed('0');
      controller.onButtonPressed('0');
      controller.onButtonPressed(')');
      controller.onButtonPressed('=');
      expect(controller.result, '2');

      // ln(e) = 1
      controller.onButtonPressed('ln');
      controller.onButtonPressed('e');
      controller.onButtonPressed(')');
      controller.onButtonPressed('=');
      expect(controller.result, '1');
    });

    test('Implicit multiplication with constants: 2π', () {
      controller.onButtonPressed('2');
      controller.onButtonPressed('π');
      controller.onButtonPressed('=');
      // 2 * 3.1415926535... ≈ 6.283185307
      expect(controller.result.startsWith('6.283185'), true);
    });
  });

  group('CalculatorController - Themes & Clipboard', () {
    test('Default identity is Aurora Glow', () {
      expect(controller.themeType, AppIdentityType.auroraGlow);
      expect(controller.theme.name, 'Aurora Glow');
      expect(controller.theme.nameArabic, 'الشفق المضيء');
    });

    test('Switching identities updates themeType and supports all 8 identities', () {
      expect(AppIdentityTheme.allIdentities.length, 8);

      controller.setTheme(AppIdentityType.tactile3d);
      expect(controller.themeType, AppIdentityType.tactile3d);
      expect(controller.theme.name, 'Tactile 3D');

      controller.setTheme(AppIdentityType.liquidGlass);
      expect(controller.themeType, AppIdentityType.liquidGlass);
      expect(controller.theme.nameArabic, 'الزجاج السائل');

      controller.setTheme(AppIdentityType.neoBrutalism);
      expect(controller.themeType, AppIdentityType.neoBrutalism);
      expect(controller.theme.name, 'Neo-Brutalism');

      controller.setTheme(AppIdentityType.bentoMinimal);
      expect(controller.themeType, AppIdentityType.bentoMinimal);
      expect(controller.theme.name, 'Bento Minimal');
    });

    test('Legacy theme names migrate cleanly to new identities', () {
      expect(parseLegacyOrIdentityType('midnight'), AppIdentityType.tactile3d);
      expect(parseLegacyOrIdentityType('deepOcean'), AppIdentityType.liquidGlass);
      expect(parseLegacyOrIdentityType('neonMatrix'), AppIdentityType.auroraGlow);
      expect(parseLegacyOrIdentityType('monochrome'), AppIdentityType.bentoMinimal);
    });

    test('Pasting valid number into empty/zero state sets result', () {
      final success = controller.pasteText('246.8');
      expect(success, true);
      expect(controller.result, '246.8');
    });

    test('Pasting number with commas normalizes correctly', () {
      final success = controller.pasteText('1,234,567.89');
      expect(success, true);
      expect(controller.result, '1234567.89');
    });

    test('Pasting valid mathematical expression', () {
      final success = controller.pasteText('sin(30)');
      expect(success, true);
      expect(controller.result, 'sin(30)');
    });

    test('Pasting invalid text returns false and leaves state intact', () {
      controller.onButtonPressed('5');
      final success = controller.pasteText('invalid_math_text');
      expect(success, false);
      expect(controller.result, '5');
    });
  });

  group('CalculationRecord - Serialization & Formatting', () {
    test('toJson and fromJson preserve all record fields', () {
      final now = DateTime(2026, 11, 30, 14, 25);
      final record = CalculationRecord(
        id: 'test_rec_123',
        equation: '25 × 4 =',
        result: '100',
        timestamp: now,
      );

      final json = record.toJson();
      expect(json['id'], 'test_rec_123');
      expect(json['equation'], '25 × 4 =');
      expect(json['result'], '100');
      expect(json['timestamp'], now.toIso8601String());

      final restored = CalculationRecord.fromJson(json);
      expect(restored.id, 'test_rec_123');
      expect(restored.equation, '25 × 4 =');
      expect(restored.result, '100');
      expect(restored.formattedTime, '14:25');
      expect(restored.formattedDate, '2026-11-30');
    });
  });

  group('HistoryPersistenceService - Local Storage Operations', () {
    test('Saves and loads history list accurately', () async {
      SharedPreferences.setMockInitialValues({});
      final service = HistoryPersistenceService();

      expect(await service.loadHistory(), isEmpty);

      final records = [
        CalculationRecord(equation: '1 + 1 =', result: '2'),
        CalculationRecord(equation: '10 × 10 =', result: '100'),
      ];

      await service.saveHistory(records);
      final loaded = await service.loadHistory();
      expect(loaded.length, 2);
      expect(loaded[0].equation, '1 + 1 =');
      expect(loaded[0].result, '2');
      expect(loaded[1].equation, '10 × 10 =');
      expect(loaded[1].result, '100');

      await service.clearHistory();
      expect(await service.loadHistory(), isEmpty);
    });

    test('Saves and loads theme and preferences', () async {
      SharedPreferences.setMockInitialValues({});
      final service = HistoryPersistenceService();

      expect(await service.loadTheme(), isNull);
      await service.saveTheme(AppIdentityType.liquidGlass);
      expect(await service.loadTheme(), AppIdentityType.liquidGlass);

      await service.saveIsRadian(true);
      expect(await service.loadIsRadian(), true);

      await service.saveIsScientific(true);
      expect(await service.loadIsScientific(), true);
    });
  });

  group('CalculatorController - Persistence Integration & Export', () {
    test('Calculations are saved and exportHistoryAsText formats nicely', () async {
      SharedPreferences.setMockInitialValues({});
      final service = HistoryPersistenceService();
      final persistentController = CalculatorController(persistenceService: service);

      persistentController.onButtonPressed('6');
      persistentController.onButtonPressed('×');
      persistentController.onButtonPressed('7');
      persistentController.onButtonPressed('=');

      expect(persistentController.result, '42');
      expect(persistentController.history.length, 1);

      // Verify export text
      final exportText = persistentController.exportHistoryAsText();
      expect(exportText.contains('سجل العمليات الحسابية'), true);
      expect(exportText.contains('6 × 7 = 42'), true);

      // Verify persisted on storage
      final loadedRecords = await service.loadHistory();
      expect(loadedRecords.length, 1);
      expect(loadedRecords.first.result, '42');

      persistentController.dispose();
    });

    test('pasteText with replace=true replaces existing non-zero result cleanly', () {
      controller.onButtonPressed('5');
      expect(controller.result, '5');
      controller.pasteText('1000', replace: true);
      expect(controller.result, '1000');
      expect(controller.equation, '');
    });
  });

  group('UnitConverterService - Conversions', () {
    const converter = UnitConverterService();

    test('Weight conversions: kg <-> g <-> lbs <-> oz', () {
      final kg = UnitConverterService.weightUnits[0];
      final g = UnitConverterService.weightUnits[1];
      final lbs = UnitConverterService.weightUnits[2];
      final oz = UnitConverterService.weightUnits[3];

      expect(converter.convert(value: 2.5, from: kg, to: g), closeTo(2500, 1e-9));
      expect(converter.convert(value: 1, from: kg, to: lbs), closeTo(2.20462262, 1e-6));
      expect(converter.convert(value: 1, from: lbs, to: oz), closeTo(16, 1e-9));
    });

    test('Length conversions: km <-> m <-> cm <-> inch <-> ft <-> mile', () {
      final m = UnitConverterService.lengthUnits[0];
      final cm = UnitConverterService.lengthUnits[1];
      final km = UnitConverterService.lengthUnits[2];
      final inch = UnitConverterService.lengthUnits[3];
      final ft = UnitConverterService.lengthUnits[4];
      final mile = UnitConverterService.lengthUnits[5];

      expect(converter.convert(value: 1.5, from: km, to: m), closeTo(1500, 1e-9));
      expect(converter.convert(value: 2, from: m, to: cm), closeTo(200, 1e-9));
      expect(converter.convert(value: 1, from: ft, to: inch), closeTo(12, 1e-9));
      expect(converter.convert(value: 1, from: mile, to: m), closeTo(1609.344, 1e-9));
    });

    test('Temperature conversions: °C <-> °F <-> K', () {
      final c = UnitConverterService.temperatureUnits[0];
      final f = UnitConverterService.temperatureUnits[1];
      final k = UnitConverterService.temperatureUnits[2];

      expect(converter.convert(value: 0, from: c, to: f), closeTo(32, 1e-9));
      expect(converter.convert(value: 100, from: c, to: f), closeTo(212, 1e-9));
      expect(converter.convert(value: -40, from: c, to: f), closeTo(-40, 1e-9));
      expect(converter.convert(value: 0, from: c, to: k), closeTo(273.15, 1e-9));
      expect(converter.convert(value: 300, from: k, to: c), closeTo(26.85, 1e-9));
    });

    test('Data conversions: B <-> KB <-> MB <-> GB <-> TB', () {
      final b = UnitConverterService.dataUnits[0];
      final kb = UnitConverterService.dataUnits[1];
      final mb = UnitConverterService.dataUnits[2];
      final gb = UnitConverterService.dataUnits[3];
      final tb = UnitConverterService.dataUnits[4];

      expect(converter.convert(value: 1, from: kb, to: b), closeTo(1024, 1e-9));
      expect(converter.convert(value: 2, from: gb, to: mb), closeTo(2048, 1e-9));
      expect(converter.convert(value: 1, from: tb, to: gb), closeTo(1024, 1e-9));
    });

    test('formatValue trims trailing zeroes and avoids negative zero', () {
      expect(converter.formatValue(1000.0), '1000');
      expect(converter.formatValue(12.5000), '12.5');
      expect(converter.formatValue(-0.0), '0');
    });
  });

  group('FinancialToolsService - Discount, Tax & Split Bill', () {
    const tools = FinancialToolsService();

    test('Discount and VAT calculation: 100 with 10% discount and 15% tax = 103.50', () {
      final res = tools.calculateDiscountAndTax(
        originalPrice: 100,
        discountPercent: 10,
        taxPercent: 15,
      );

      expect(res.discountAmount, closeTo(10, 1e-9));
      expect(res.priceAfterDiscount, closeTo(90, 1e-9));
      expect(res.taxAmount, closeTo(13.5, 1e-9));
      expect(res.finalPrice, closeTo(103.5, 1e-9));
      expect(tools.formatAmount(res.finalPrice), '103.50');
    });

    test('Split bill calculation with tip and minimum 1 person', () {
      final res = tools.calculateSplitBill(
        totalAmount: 200,
        tipPercent: 10,
        peopleCount: 4,
      );

      expect(res.tipAmount, closeTo(20, 1e-9));
      expect(res.grandTotal, closeTo(220, 1e-9));
      expect(res.perPerson, closeTo(55, 1e-9));
      expect(tools.formatAmount(res.perPerson), '55');
    });
  });

  group('CalculatorController - Session-only Feedback Settings', () {
    test('Haptics and sound can be toggled at runtime and are NOT persisted', () async {
      SharedPreferences.setMockInitialValues({});
      final service = HistoryPersistenceService();
      final session1 = CalculatorController(persistenceService: service);

      expect(session1.hapticsEnabled, true);
      expect(session1.soundEnabled, false);

      session1.setHapticsEnabled(false);
      session1.setSoundEnabled(true);
      expect(session1.hapticsEnabled, false);
      expect(session1.soundEnabled, true);
      session1.dispose();

      // Creating a new controller instance simulates app restart:
      // feedback settings must revert to defaults (not persisted)
      final session2 = CalculatorController(persistenceService: service);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(session2.hapticsEnabled, true);
      expect(session2.soundEnabled, false);
      session2.dispose();
    });
  });
}
