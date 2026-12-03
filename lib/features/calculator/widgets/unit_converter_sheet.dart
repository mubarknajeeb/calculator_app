import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/calculator_theme.dart';
import '../controllers/calculator_controller.dart';
import '../services/unit_converter_service.dart';

class UnitConverterSheet extends StatefulWidget {
  final CalculatorController controller;

  const UnitConverterSheet({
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
      builder: (_) => UnitConverterSheet(controller: controller),
    );
  }

  @override
  State<UnitConverterSheet> createState() => _UnitConverterSheetState();
}

class _UnitConverterSheetState extends State<UnitConverterSheet> {
  final UnitConverterService _service = const UnitConverterService();
  late final TextEditingController _inputController;

  UnitCategory _selectedCategory = UnitCategory.weight;
  late UnitDefinition _fromUnit;
  late UnitDefinition _toUnit;

  @override
  void initState() {
    super.initState();
    final currentNum = double.tryParse(widget.controller.result);
    final initialText =
        (!widget.controller.isError && currentNum != null && widget.controller.result != '0')
            ? widget.controller.result
            : '1';
    _inputController = TextEditingController(text: initialText);

    final units = UnitConverterService.infoFor(_selectedCategory).units;
    _fromUnit = units[0];
    _toUnit = units[1];
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }

  void _selectCategory(UnitCategory category) {
    if (_selectedCategory == category) return;
    HapticFeedback.selectionClick();
    final units = UnitConverterService.infoFor(category).units;
    setState(() {
      _selectedCategory = category;
      _fromUnit = units[0];
      _toUnit = units.length > 1 ? units[1] : units[0];
    });
  }

  void _swapUnits() {
    HapticFeedback.selectionClick();
    setState(() {
      final temp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = temp;
    });
  }

  void _toggleNegative() {
    HapticFeedback.selectionClick();
    final text = _inputController.text.trim();
    if (text.isEmpty || text == '0') return;
    if (text.startsWith('-')) {
      _inputController.text = text.substring(1);
    } else {
      _inputController.text = '-$text';
    }
    _inputController.selection = TextSelection.fromPosition(
      TextPosition(offset: _inputController.text.length),
    );
    setState(() {});
  }

  String _computeFormattedResult() {
    final raw = _inputController.text.trim().replaceAll(',', '');
    if (raw.isEmpty || raw == '-' || raw == '.') return '0';
    final value = double.tryParse(raw);
    if (value == null) return 'Error';
    final converted = _service.convert(
      value: value,
      from: _fromUnit,
      to: _toUnit,
    );
    return _service.formatValue(converted);
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.controller.theme;
    final categoryInfo = UnitConverterService.infoFor(_selectedCategory);
    final resultText = _computeFormattedResult();
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Material(
        color: theme.surfaceColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        clipBehavior: Clip.antiAlias,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: theme.dividerColor, width: 1),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Drag handle
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),

                  // Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.swap_horiz_rounded,
                            color: theme.accentColor,
                            size: 26,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'محوّل الوحدات',
                            style: TextStyle(
                              color: theme.displayResultColor,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: Icon(
                          Icons.close_rounded,
                          color: theme.displayEquationColor,
                        ),
                        tooltip: 'Close converter',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Category Selector Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: UnitConverterService.categories.map((cat) {
                        final isSelected = cat.category == _selectedCategory;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip(
                            avatar: Icon(
                              cat.icon,
                              size: 18,
                              color: isSelected
                                  ? theme.operatorButtonText
                                  : theme.displayEquationColor,
                            ),
                            label: Text(cat.titleArabic),
                            selected: isSelected,
                            onSelected: (_) => _selectCategory(cat.category),
                            selectedColor: theme.accentColor,
                            backgroundColor: theme.backgroundColor,
                            labelStyle: TextStyle(
                              color: isSelected
                                  ? theme.operatorButtonText
                                  : theme.displayResultColor,
                              fontWeight:
                                  isSelected ? FontWeight.bold : FontWeight.w500,
                            ),
                            side: BorderSide(
                              color: isSelected
                                  ? theme.accentColor
                                  : theme.dividerColor,
                            ),
                            showCheckmark: false,
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // FROM Card
                  _buildUnitCard(
                    theme: theme,
                    label: 'من',
                    units: categoryInfo.units,
                    selectedUnit: _fromUnit,
                    onUnitChanged: (unit) {
                      if (unit == null) return;
                      HapticFeedback.selectionClick();
                      setState(() => _fromUnit = unit);
                    },
                    content: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _inputController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                              signed: true,
                            ),
                            inputFormatters: [
                              FilteringTextInputFormatter.allow(
                                RegExp(r'^-?[0-9]*\.?[0-9]*'),
                              ),
                            ],
                            style: TextStyle(
                              color: theme.displayResultColor,
                              fontSize: 28,
                              fontWeight: FontWeight.w500,
                            ),
                            decoration: InputDecoration(
                              isDense: true,
                              border: InputBorder.none,
                              hintText: '0',
                              hintStyle: TextStyle(
                                color: theme.displayEquationColor.withAlpha(120),
                              ),
                            ),
                            onChanged: (_) => setState(() {}),
                          ),
                        ),
                        IconButton(
                          icon: Text(
                            '+/-',
                            style: TextStyle(
                              color: theme.accentColor,
                              fontWeight: FontWeight.w600,
                              fontSize: 15,
                            ),
                          ),
                          tooltip: 'Toggle sign',
                          onPressed: _toggleNegative,
                        ),
                        if (_inputController.text.isNotEmpty)
                          IconButton(
                            icon: Icon(
                              Icons.clear_rounded,
                              color: theme.displayEquationColor,
                              size: 20,
                            ),
                            tooltip: 'Clear value',
                            onPressed: () {
                              _inputController.clear();
                              setState(() {});
                            },
                          ),
                      ],
                    ),
                  ),

                  // Swap Button
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      child: IconButton.filled(
                        onPressed: _swapUnits,
                        style: IconButton.styleFrom(
                          backgroundColor: theme.badgeBg,
                          foregroundColor: theme.accentColor,
                          side: BorderSide(color: theme.dividerColor),
                        ),
                        icon: const Icon(Icons.swap_vert_rounded, size: 24),
                        tooltip: 'Swap units',
                      ),
                    ),
                  ),

                  // TO Card
                  _buildUnitCard(
                    theme: theme,
                    label: 'إلى',
                    units: categoryInfo.units,
                    selectedUnit: _toUnit,
                    onUnitChanged: (unit) {
                      if (unit == null) return;
                      HapticFeedback.selectionClick();
                      setState(() => _toUnit = unit);
                    },
                    content: Row(
                      children: [
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            child: Text(
                              resultText,
                              style: TextStyle(
                                color: theme.accentColor,
                                fontSize: 30,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            Icons.copy_rounded,
                            color: theme.displayEquationColor,
                            size: 20,
                          ),
                          tooltip: 'Copy converted value',
                          onPressed: resultText == 'Error'
                              ? null
                              : () {
                                  Clipboard.setData(ClipboardData(text: resultText));
                                  HapticFeedback.selectionClick();
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        'تم نسخ "$resultText ${_toUnit.symbol}" إلى الحافظة',
                                      ),
                                      backgroundColor: theme.surfaceColor,
                                      behavior: SnackBarBehavior.floating,
                                      duration: const Duration(seconds: 1),
                                    ),
                                  );
                                },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Action Button: Send result to calculator
                  ElevatedButton.icon(
                    onPressed: resultText == 'Error'
                        ? null
                        : () {
                            HapticFeedback.lightImpact();
                            widget.controller.pasteText(resultText, replace: true);
                            Navigator.of(context).pop();
                          },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.operatorButtonBg,
                      foregroundColor: theme.operatorButtonText,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    icon: const Icon(Icons.calculate_outlined, size: 20),
                    label: const Text(
                      'إرسال النتيجة إلى الحاسبة',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildUnitCard({
    required CalculatorTheme theme,
    required String label,
    required List<UnitDefinition> units,
    required UnitDefinition selectedUnit,
    required ValueChanged<UnitDefinition?> onUnitChanged,
    required Widget content,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.backgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: theme.displayEquationColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              DropdownButtonHideUnderline(
                child: DropdownButton<UnitDefinition>(
                  value: selectedUnit,
                  dropdownColor: theme.surfaceColor,
                  iconEnabledColor: theme.accentColor,
                  borderRadius: BorderRadius.circular(14),
                  style: TextStyle(
                    color: theme.displayResultColor,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                  items: units.map((unit) {
                    return DropdownMenuItem<UnitDefinition>(
                      value: unit,
                      child: Text('${unit.nameArabic} (${unit.symbol})'),
                    );
                  }).toList(),
                  onChanged: onUnitChanged,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          content,
        ],
      ),
    );
  }
}
