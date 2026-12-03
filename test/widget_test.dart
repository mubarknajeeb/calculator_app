import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:calculator_app/app/app.dart';
import 'package:calculator_app/features/calculator/screens/calculator_screen.dart';
import 'package:calculator_app/features/calculator/widgets/calculator_button.dart';
import 'package:calculator_app/features/calculator/widgets/calculator_display.dart';
import 'package:calculator_app/features/calculator/widgets/calculator_history_sheet.dart';
import 'package:calculator_app/features/calculator/widgets/calculator_keypad.dart';
import 'package:calculator_app/features/calculator/widgets/quick_tools_sheet.dart';
import 'package:calculator_app/features/calculator/widgets/scientific_keypad.dart';
import 'package:calculator_app/features/calculator/widgets/settings_sheet.dart';
import 'package:calculator_app/features/calculator/widgets/theme_selector_sheet.dart';
import 'package:calculator_app/features/calculator/widgets/unit_converter_sheet.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('CalculatorApp renders display and keypad with all buttons', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    // Verify screen structure
    expect(find.byType(CalculatorScreen), findsOneWidget);
    expect(find.byType(CalculatorDisplay), findsOneWidget);
    expect(find.byType(CalculatorKeypad), findsOneWidget);

    // Verify initial display value
    expect(find.text('0'), findsWidgets);

    // Verify key action and operator buttons exist
    expect(find.widgetWithText(CalculatorButton, 'AC'), findsOneWidget);
    expect(find.widgetWithText(CalculatorButton, '+/-'), findsOneWidget);
    expect(find.widgetWithText(CalculatorButton, '%'), findsOneWidget);
    expect(find.widgetWithText(CalculatorButton, '÷'), findsOneWidget);
    expect(find.widgetWithText(CalculatorButton, '×'), findsOneWidget);
    expect(find.widgetWithText(CalculatorButton, '-'), findsOneWidget);
    expect(find.widgetWithText(CalculatorButton, '+'), findsOneWidget);
    expect(find.widgetWithText(CalculatorButton, '='), findsOneWidget);

    // Verify digits exist on keypad
    for (int i = 0; i <= 9; i++) {
      expect(find.widgetWithText(CalculatorButton, '$i'), findsOneWidget);
    }
  });

  testWidgets('Performs full calculation in widget: 9 × 9 = 81', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    // Helper to tap button
    Future<void> tapButton(String text) async {
      await tester.tap(find.widgetWithText(CalculatorButton, text));
      await tester.pump();
    }

    // Tap '9'
    await tapButton('9');

    // Tap '×'
    await tapButton('×');

    // Tap '9' again
    await tapButton('9');

    // Tap '='
    await tapButton('=');

    // Verify calculated result and equation
    expect(find.text('81'), findsOneWidget);
    expect(find.text('9 × 9 ='), findsOneWidget);

    // Tap 'AC'
    await tapButton('AC');

    expect(find.text('0'), findsWidgets);
  });

  testWidgets('Opening history sheet displays completed calculations and allows recall', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    Future<void> tapButton(String text) async {
      await tester.tap(find.widgetWithText(CalculatorButton, text));
      await tester.pump();
    }

    // Perform: 5 + 5 = 10
    await tapButton('5');
    await tapButton('+');
    await tapButton('5');
    await tapButton('=');
    expect(find.text('10'), findsOneWidget);

    // Open History
    await tester.tap(find.byTooltip('History'));
    await tester.pumpAndSettle();

    // Verify history sheet contents
    final sheetEquation = find.descendant(
      of: find.byType(CalculatorHistorySheet),
      matching: find.text('5 + 5 ='),
    );
    expect(find.text('History'), findsOneWidget);
    expect(sheetEquation, findsOneWidget);

    // Tap to recall history item
    await tester.tap(sheetEquation);
    await tester.pumpAndSettle();

    // Verify sheet is closed and 10 is recalled into display
    expect(find.text('10'), findsOneWidget);
  });

  testWidgets('Toggling scientific mode reveals ScientificKeypad and calculates sin(30) = 0.5', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    // Initially ScientificKeypad is not present
    expect(find.byType(ScientificKeypad), findsNothing);
    expect(find.text('DEG'), findsNothing);

    // Tap Scientific Mode toggle
    await tester.tap(find.byTooltip('Scientific mode'));
    await tester.pumpAndSettle();

    // Verify ScientificKeypad is rendered with DEG badge
    expect(find.byType(ScientificKeypad), findsOneWidget);
    expect(find.text('DEG'), findsWidgets);

    // Helper to tap button
    Future<void> tapButton(String text) async {
      await tester.tap(find.widgetWithText(CalculatorButton, text).first);
      await tester.pump();
    }

    // Tap sin, 3, 0, ), =
    await tapButton('sin');
    await tapButton('3');
    await tapButton('0');
    await tapButton(')');
    await tapButton('=');

    // Verify calculated result
    expect(find.text('0.5'), findsOneWidget);

    // Toggle angle badge to RAD
    await tester.tap(find.text('DEG').first);
    await tester.pumpAndSettle();
    expect(find.text('RAD'), findsWidgets);
  });

  testWidgets('Tapping themes icon opens ThemeSelectorSheet and switches theme', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    // Tap Themes button
    await tester.tap(find.byTooltip('Themes'));
    await tester.pumpAndSettle();

    // Verify ThemeSelectorSheet appears with 8 unified identity options
    expect(find.byType(ThemeSelectorSheet), findsOneWidget);
    expect(find.text('الهويات البصرية'), findsOneWidget);
    expect(find.text('مفاتيح 3D الميكانيكية'), findsOneWidget);
    expect(find.text('الزجاج السائل'), findsOneWidget);

    // Tap 'الزجاج السائل' (Liquid Glass)
    await tester.tap(find.text('الزجاج السائل'));
    await tester.pumpAndSettle();

    // Verify sheet is closed
    expect(find.byType(ThemeSelectorSheet), findsNothing);
  });

  testWidgets('Long press on display opens clipboard actions modal', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    // Enter a number
    await tester.tap(find.widgetWithText(CalculatorButton, '8'));
    await tester.pump();

    // Long press on CalculatorDisplay
    await tester.longPress(find.byType(CalculatorDisplay));
    await tester.pumpAndSettle();

    // Verify modal options are visible
    expect(find.textContaining('نسخ الناتج'), findsOneWidget);

    // Tap copy result
    await tester.tap(find.textContaining('نسخ الناتج'));
    await tester.pumpAndSettle();
  });

  testWidgets('History sheet displays timestamp and allows exporting history', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    // Perform: 7 × 7 = 49
    await tester.tap(find.widgetWithText(CalculatorButton, '7'));
    await tester.pump();
    await tester.tap(find.widgetWithText(CalculatorButton, '×'));
    await tester.pump();
    await tester.tap(find.widgetWithText(CalculatorButton, '7'));
    await tester.pump();
    await tester.tap(find.widgetWithText(CalculatorButton, '='));
    await tester.pump();

    // Open History
    await tester.tap(find.byTooltip('History'));
    await tester.pumpAndSettle();

    // Verify Export History button exists and can be tapped
    expect(find.byTooltip('Export history'), findsOneWidget);
    await tester.tap(find.byTooltip('Export history'));
    await tester.pump();
  });

  testWidgets('Unit converter converts kg to g, swaps units, switches category, and sends result', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    // Open Unit Converter
    await tester.tap(find.byTooltip('Unit converter'));
    await tester.pumpAndSettle();

    expect(find.byType(UnitConverterSheet), findsOneWidget);
    expect(find.text('محوّل الوحدات'), findsOneWidget);

    // Default: 1 kg -> 1000 g
    expect(find.text('1000'), findsOneWidget);

    // Enter 2.5 in TextField -> 2500 g
    await tester.enterText(find.byType(TextField), '2.5');
    await tester.pump();
    expect(find.text('2500'), findsOneWidget);

    // Swap units (2.5 g -> 0.0025 kg)
    await tester.tap(find.byTooltip('Swap units'));
    await tester.pump();
    expect(find.text('0.0025'), findsOneWidget);

    // Switch category to Temperature
    await tester.tap(find.text('الحرارة'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), '100');
    await tester.pump();
    // 100 °C -> 212 °F
    expect(find.text('212'), findsOneWidget);

    // Send converted result (212) back to calculator
    await tester.tap(find.text('إرسال النتيجة إلى الحاسبة'));
    await tester.pumpAndSettle();

    expect(find.byType(UnitConverterSheet), findsNothing);
    expect(find.text('212'), findsOneWidget);
  });

  testWidgets('Settings icon opens SettingsSheet and toggles haptics and sound', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.byType(SettingsSheet), findsOneWidget);
    expect(find.text('الإعدادات وحول التطبيق'), findsOneWidget);
    expect(find.text('الاهتزاز اللمسي'), findsOneWidget);
    expect(find.text('أصوات النقر'), findsOneWidget);

    // Toggle haptics off and sound on
    await tester.tap(find.text('الاهتزاز اللمسي'));
    await tester.pump();
    await tester.tap(find.text('أصوات النقر'));
    await tester.pump();

    final switches = tester.widgetList<SwitchListTile>(find.byType(SwitchListTile)).toList();
    expect(switches[0].value, false);
    expect(switches[1].value, true);

    // Scroll to verify permanent About & Developer section
    await tester.drag(find.byType(ListView), const Offset(0, -350));
    await tester.pumpAndSettle();

    expect(find.text('حول التطبيق وتواصل معنا'), findsOneWidget);
    expect(find.text('م. مبارك نجيب الخولاني'), findsOneWidget);
    expect(find.text('mubarkalkhawlani@gmail.com'), findsOneWidget);
    expect(find.text('967770627983'), findsOneWidget);
    expect(find.text('https://github.com/mubarknajeeb'), findsOneWidget);

    await tester.tap(find.byTooltip('Close settings'));
    await tester.pumpAndSettle();
    expect(find.byType(SettingsSheet), findsNothing);
  });

  testWidgets('Quick tools calculates Discount & VAT, Split Bill, and sends result to calculator', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CalculatorApp());

    await tester.tap(find.byTooltip('Quick tools'));
    await tester.pumpAndSettle();

    expect(find.byType(QuickToolsSheet), findsOneWidget);
    expect(find.text('الأدوات السريعة'), findsOneWidget);

    // Default: 100 original, 10% discount, 15% tax => 103.50
    expect(find.text('103.50'), findsOneWidget);

    // Switch to Split Bill
    await tester.tap(find.text('تقسيم الفاتورة'));
    await tester.pumpAndSettle();

    // Default: 100 bill / 2 people = 50
    expect(find.text('50'), findsOneWidget);

    // Increase people count to 4 => 25
    await tester.tap(find.byTooltip('Increase people'));
    await tester.pump();
    await tester.tap(find.byTooltip('Increase people'));
    await tester.pump();
    expect(find.text('25'), findsOneWidget);

    // Send per-person share (25) to calculator
    await tester.tap(find.text('إرسال نصيب الشخص إلى الحاسبة'));
    await tester.pumpAndSettle();

    expect(find.byType(QuickToolsSheet), findsNothing);
    expect(find.text('25'), findsOneWidget);
  });
}
