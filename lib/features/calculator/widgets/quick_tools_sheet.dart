import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../core/theme/calculator_theme.dart';
import '../controllers/calculator_controller.dart';
import '../services/financial_tools_service.dart';

enum QuickToolTab {
  discountTax,
  splitBill,
}

class QuickToolsSheet extends StatefulWidget {
  final CalculatorController controller;

  const QuickToolsSheet({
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
      builder: (_) => QuickToolsSheet(controller: controller),
    );
  }

  @override
  State<QuickToolsSheet> createState() => _QuickToolsSheetState();
}

class _QuickToolsSheetState extends State<QuickToolsSheet> {
  final FinancialToolsService _service = const FinancialToolsService();

  QuickToolTab _activeTab = QuickToolTab.discountTax;

  late final TextEditingController _priceController;
  late final TextEditingController _discountController;
  late final TextEditingController _taxController;

  late final TextEditingController _billController;
  late final TextEditingController _tipController;
  int _peopleCount = 2;

  @override
  void initState() {
    super.initState();
    final currentNum = double.tryParse(widget.controller.result);
    final initialAmount = (!widget.controller.isError &&
            currentNum != null &&
            currentNum > 0)
        ? widget.controller.result
        : '100';

    _priceController = TextEditingController(text: initialAmount);
    _discountController = TextEditingController(text: '10');
    _taxController = TextEditingController(text: '15');

    _billController = TextEditingController(text: initialAmount);
    _tipController = TextEditingController(text: '0');
  }

  @override
  void dispose() {
    _priceController.dispose();
    _discountController.dispose();
    _taxController.dispose();
    _billController.dispose();
    _tipController.dispose();
    super.dispose();
  }

  double _parse(TextEditingController c) {
    final cleaned = c.text.trim().replaceAll(',', '');
    return double.tryParse(cleaned) ?? 0.0;
  }

  @override
  Widget build(BuildContext context) {
    final theme = widget.controller.theme;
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
                            Icons.receipt_long_rounded,
                            color: theme.accentColor,
                            size: 26,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            'الأدوات السريعة',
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
                        tooltip: 'Close tools',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Mode Selector
                  Row(
                    children: [
                      Expanded(
                        child: _buildTabButton(
                          theme: theme,
                          label: 'الخصم والضريبة',
                          icon: Icons.percent_rounded,
                          selected: _activeTab == QuickToolTab.discountTax,
                          onTap: () {
                            widget.controller.triggerSelectFeedback();
                            setState(() => _activeTab = QuickToolTab.discountTax);
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildTabButton(
                          theme: theme,
                          label: 'تقسيم الفاتورة',
                          icon: Icons.groups_outlined,
                          selected: _activeTab == QuickToolTab.splitBill,
                          onTap: () {
                            widget.controller.triggerSelectFeedback();
                            setState(() => _activeTab = QuickToolTab.splitBill);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  if (_activeTab == QuickToolTab.discountTax)
                    _buildDiscountTaxSection(theme)
                  else
                    _buildSplitBillSection(theme),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabButton({
    required CalculatorTheme theme,
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 11, horizontal: 12),
        decoration: BoxDecoration(
          color: selected ? theme.accentColor : theme.backgroundColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? theme.accentColor : theme.dividerColor,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 18,
              color: selected ? theme.operatorButtonText : theme.displayEquationColor,
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: selected ? theme.operatorButtonText : theme.displayResultColor,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiscountTaxSection(CalculatorTheme theme) {
    final res = _service.calculateDiscountAndTax(
      originalPrice: _parse(_priceController),
      discountPercent: _parse(_discountController),
      taxPercent: _parse(_taxController),
    );
    final finalFormatted = _service.formatAmount(res.finalPrice);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _buildNumericField(
          theme: theme,
          label: 'السعر الأصلي',
          controller: _priceController,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildNumericField(
                theme: theme,
                label: 'الخصم %',
                controller: _discountController,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildNumericField(
                theme: theme,
                label: 'الضريبة %',
                controller: _taxController,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Quick discount presets
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: ['0', '10', '15', '20', '25', '50'].map((pct) {
              final isSelected = _discountController.text.trim() == pct;
              return Padding(
                padding: const EdgeInsets.only(right: 6),
                child: ChoiceChip(
                  label: Text('خصم $pct%'),
                  selected: isSelected,
                  onSelected: (_) {
                    widget.controller.triggerSelectFeedback();
                    setState(() => _discountController.text = pct);
                  },
                  selectedColor: theme.accentColor,
                  backgroundColor: theme.backgroundColor,
                  labelStyle: TextStyle(
                    color: isSelected
                        ? theme.operatorButtonText
                        : theme.displayResultColor,
                    fontSize: 12,
                  ),
                  side: BorderSide(
                    color: isSelected ? theme.accentColor : theme.dividerColor,
                  ),
                  showCheckmark: false,
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),

        // Summary Box
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.backgroundColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            children: [
              _buildSummaryRow(
                theme: theme,
                label: 'مقدار التوفير',
                value: _service.formatAmount(res.discountAmount),
              ),
              const SizedBox(height: 6),
              _buildSummaryRow(
                theme: theme,
                label: 'السعر بعد الخصم',
                value: _service.formatAmount(res.priceAfterDiscount),
              ),
              const SizedBox(height: 6),
              _buildSummaryRow(
                theme: theme,
                label: 'الضريبة (${_service.formatAmount(res.taxPercent)}%)',
                value: _service.formatAmount(res.taxAmount),
              ),
              Divider(color: theme.dividerColor, height: 18),
              _buildHighlightResultRow(
                theme: theme,
                label: 'الإجمالي النهائي',
                value: finalFormatted,
                onCopy: () => _copyValue(theme, finalFormatted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        _buildSendButton(
          theme: theme,
          label: 'إرسال الإجمالي إلى الحاسبة',
          value: finalFormatted,
        ),
      ],
    );
  }

  Widget _buildSplitBillSection(CalculatorTheme theme) {
    final res = _service.calculateSplitBill(
      totalAmount: _parse(_billController),
      tipPercent: _parse(_tipController),
      peopleCount: _peopleCount,
    );
    final perPersonFormatted = _service.formatAmount(res.perPerson);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              flex: 3,
              child: _buildNumericField(
                theme: theme,
                label: 'إجمالي الفاتورة',
                controller: _billController,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 2,
              child: _buildNumericField(
                theme: theme,
                label: 'الخدمة %',
                controller: _tipController,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // People Count Stepper
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: theme.backgroundColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'عدد الأشخاص',
                style: TextStyle(
                  color: theme.displayEquationColor,
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Row(
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.remove_circle_outline_rounded,
                      color: _peopleCount > 1
                          ? theme.accentColor
                          : theme.displayEquationColor.withAlpha(90),
                    ),
                    tooltip: 'Decrease people',
                    onPressed: _peopleCount > 1
                        ? () {
                            widget.controller.triggerSelectFeedback();
                            setState(() => _peopleCount--);
                          }
                        : null,
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text(
                      '$_peopleCount',
                      style: TextStyle(
                        color: theme.displayResultColor,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.add_circle_outline_rounded,
                      color: theme.accentColor,
                    ),
                    tooltip: 'Increase people',
                    onPressed: () {
                      widget.controller.triggerSelectFeedback();
                      setState(() => _peopleCount++);
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),

        // Summary Box
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: theme.backgroundColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: theme.dividerColor),
          ),
          child: Column(
            children: [
              _buildSummaryRow(
                theme: theme,
                label: 'الخدمة / الإكرامية',
                value: _service.formatAmount(res.tipAmount),
              ),
              const SizedBox(height: 6),
              _buildSummaryRow(
                theme: theme,
                label: 'الإجمالي الكلي',
                value: _service.formatAmount(res.grandTotal),
              ),
              Divider(color: theme.dividerColor, height: 18),
              _buildHighlightResultRow(
                theme: theme,
                label: 'نصيب كل شخص',
                value: perPersonFormatted,
                onCopy: () => _copyValue(theme, perPersonFormatted),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),

        _buildSendButton(
          theme: theme,
          label: 'إرسال نصيب الشخص إلى الحاسبة',
          value: perPersonFormatted,
        ),
      ],
    );
  }

  Widget _buildNumericField({
    required CalculatorTheme theme,
    required String label,
    required TextEditingController controller,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: theme.backgroundColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: theme.displayEquationColor,
              fontSize: 12,
            ),
          ),
          TextField(
            controller: controller,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^[0-9]*\.?[0-9]*')),
            ],
            style: TextStyle(
              color: theme.displayResultColor,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
            decoration: const InputDecoration(
              isDense: true,
              border: InputBorder.none,
              contentPadding: EdgeInsets.only(top: 4, bottom: 2),
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow({
    required CalculatorTheme theme,
    required String label,
    required String value,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: theme.displayEquationColor,
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: theme.displayResultColor,
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildHighlightResultRow({
    required CalculatorTheme theme,
    required String label,
    required String value,
    required VoidCallback onCopy,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: theme.displayResultColor,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Row(
          children: [
            Text(
              value,
              style: TextStyle(
                color: theme.accentColor,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            IconButton(
              icon: Icon(
                Icons.copy_rounded,
                size: 18,
                color: theme.displayEquationColor,
              ),
              tooltip: 'Copy financial result',
              onPressed: onCopy,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSendButton({
    required CalculatorTheme theme,
    required String label,
    required String value,
  }) {
    return ElevatedButton.icon(
      onPressed: () {
        widget.controller.triggerTapFeedback();
        widget.controller.pasteText(value, replace: true);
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
      label: Text(
        label,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  void _copyValue(CalculatorTheme theme, String value) {
    Clipboard.setData(ClipboardData(text: value));
    widget.controller.triggerSelectFeedback();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم نسخ "$value" إلى الحافظة'),
        backgroundColor: theme.surfaceColor,
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 1),
      ),
    );
  }
}
