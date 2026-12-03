import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../design_system/design_system.dart';
import '../controllers/calculator_controller.dart';
import '../widgets/calculator_display.dart';
import '../widgets/calculator_history_sheet.dart';
import '../widgets/calculator_keypad.dart';
import '../widgets/quick_tools_sheet.dart';
import '../widgets/scientific_keypad.dart';
import '../widgets/settings_sheet.dart';
import '../widgets/theme_selector_sheet.dart';
import '../widgets/unit_converter_sheet.dart';

class CalculatorScreen extends StatefulWidget {
  final CalculatorController? controller;

  const CalculatorScreen({
    super.key,
    this.controller,
  });

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late final CalculatorController _controller;
  bool _internalController = false;

  @override
  void initState() {
    super.initState();
    if (widget.controller != null) {
      _controller = widget.controller!;
    } else {
      _controller = CalculatorController();
      _internalController = true;
    }
  }

  @override
  void dispose() {
    if (_internalController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _showClipboardSheet() {
    _controller.triggerMediumFeedback();
    final theme = _controller.theme;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => FutureBuilder<ClipboardData?>(
        future: Clipboard.getData(Clipboard.kTextPlain),
        builder: (ctx, snapshot) {
          final rawClip = snapshot.data?.text?.trim() ?? '';
          final hasClipboardText = rawClip.isNotEmpty;

          return Material(
            color: theme.surfaceColor,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            clipBehavior: Clip.antiAlias,
            child: Container(
              decoration: BoxDecoration(
                border: Border.all(color: theme.dividerColor, width: 1),
                borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: SafeArea(
                child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 36,
                    height: 4,
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),

                  // Copy Result
                  ListTile(
                    leading: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: theme.backgroundColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(Icons.copy_rounded, color: theme.accentColor, size: 20),
                    ),
                    title: Text(
                      'نسخ الناتج (${_controller.result})',
                      style: TextStyle(
                        color: theme.displayResultColor,
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    onTap: () {
                      Clipboard.setData(ClipboardData(text: _controller.result));
                      Navigator.pop(ctx);
                      HapticFeedback.lightImpact();
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('تم نسخ "${_controller.result}" إلى الحافظة'),
                          backgroundColor: theme.surfaceColor,
                          behavior: SnackBarBehavior.floating,
                          duration: const Duration(seconds: 1),
                        ),
                      );
                    },
                  ),

                  // Copy Equation
                  if (_controller.equation.isNotEmpty)
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.backgroundColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.calculate_outlined, color: theme.accentColor, size: 20),
                      ),
                      title: Text(
                        'نسخ المعادلة (${_controller.equation})',
                        style: TextStyle(
                          color: theme.displayResultColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        Clipboard.setData(ClipboardData(text: _controller.equation));
                        Navigator.pop(ctx);
                        HapticFeedback.lightImpact();
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: const Text('تم نسخ المعادلة إلى الحافظة'),
                            backgroundColor: theme.surfaceColor,
                            behavior: SnackBarBehavior.floating,
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                    ),

                  // Paste Option
                  if (hasClipboardText)
                    ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: theme.backgroundColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(Icons.paste_rounded, color: theme.accentColor, size: 20),
                      ),
                      title: Text(
                        'لصق من الحافظة ($rawClip)',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: theme.displayResultColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      onTap: () {
                        final success = _controller.pasteText(rawClip);
                        Navigator.pop(ctx);
                        HapticFeedback.lightImpact();
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              success ? 'تم لصق المحتوى بنجاح' : 'تعذر لصق هذا المحتوى',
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
          ),
        );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        final theme = _controller.theme;
        final isScientific = _controller.isScientific;

        return AnimatedTheme(
          data: Theme.of(context).copyWith(
            brightness:
                theme.isLightSurface ? Brightness.light : Brightness.dark,
            scaffoldBackgroundColor: theme.backgroundColor,
            extensions: [theme],
          ),
          duration: AppMotionScheme.durationOrZero(
            context,
            AppMotionScheme.medium,
          ),
          child: Scaffold(
            backgroundColor: theme.backgroundColor,
            body: BackdropGroup(
              child: AppAmbientBackground(
                identity: theme,
                child: SafeArea(
                  child: Column(
              children: [
                // Top Action Bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              Icons.history_rounded,
                              color: theme.displayEquationColor,
                              size: 24,
                            ),
                            tooltip: 'History',
                            onPressed: () {
                              _controller.triggerTapFeedback();
                              CalculatorHistorySheet.show(context, _controller);
                            },
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              Icons.palette_outlined,
                              color: theme.accentColor,
                              size: 24,
                            ),
                            tooltip: 'Themes',
                            onPressed: () {
                              _controller.triggerTapFeedback();
                              ThemeSelectorSheet.show(context, _controller);
                            },
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              Icons.straighten_rounded,
                              color: theme.displayEquationColor,
                              size: 24,
                            ),
                            tooltip: 'Unit converter',
                            onPressed: () {
                              _controller.triggerTapFeedback();
                              UnitConverterSheet.show(context, _controller);
                            },
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              Icons.receipt_long_outlined,
                              color: theme.displayEquationColor,
                              size: 24,
                            ),
                            tooltip: 'Quick tools',
                            onPressed: () {
                              _controller.triggerTapFeedback();
                              QuickToolsSheet.show(context, _controller);
                            },
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          if (isScientific)
                            GestureDetector(
                              onTap: () {
                                _controller.triggerSelectFeedback();
                                _controller.toggleAngleUnit();
                              },
                              child: Container(
                                margin: const EdgeInsets.only(right: 6),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.badgeBg,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: theme.badgeText.withAlpha(50),
                                    width: 1,
                                  ),
                                ),
                                child: Text(
                                  _controller.isRadian ? 'RAD' : 'DEG',
                                  style: TextStyle(
                                    color: theme.badgeText,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              isScientific
                                  ? Icons.science_rounded
                                  : Icons.science_outlined,
                              color: isScientific
                                  ? theme.accentColor
                                  : theme.displayEquationColor,
                              size: 24,
                            ),
                            tooltip: 'Scientific mode',
                            onPressed: () {
                              _controller.triggerTapFeedback();
                              _controller.toggleScientific();
                            },
                          ),
                          IconButton(
                            visualDensity: VisualDensity.compact,
                            icon: Icon(
                              Icons.settings_outlined,
                              color: theme.displayEquationColor,
                              size: 24,
                            ),
                            tooltip: 'Settings',
                            onPressed: () {
                              _controller.triggerTapFeedback();
                              SettingsSheet.show(context, _controller);
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Calculator Display
                Expanded(
                  flex: isScientific ? 3 : 4,
                  child: GestureDetector(
                    onHorizontalDragEnd: (_) {
                      _controller.triggerSelectFeedback();
                      _controller.delete();
                    },
                    onLongPress: _showClipboardSheet,
                    behavior: HitTestBehavior.opaque,
                    child: CalculatorDisplay(
                      equation: _controller.equation,
                      result: _controller.result,
                      theme: theme,
                    ),
                  ),
                ),

                Divider(
                  color: theme.dividerColor,
                  height: 1,
                  thickness: 1,
                ),
                const SizedBox(height: 6),

                // Keypad Area (Scientific + Basic)
                Expanded(
                  flex: isScientific ? 10 : 7,
                  child: Column(
                    children: [
                      if (isScientific)
                        Expanded(
                          flex: 3,
                          child: ScientificKeypad(
                            isRadian: _controller.isRadian,
                            theme: theme,
                            hapticsEnabled: _controller.hapticsEnabled,
                            soundEnabled: _controller.soundEnabled,
                            onButtonPressed: _controller.onButtonPressed,
                          ),
                        ),
                      if (isScientific) const SizedBox(height: 4),
                      Expanded(
                        flex: isScientific ? 5 : 7,
                        child: CalculatorKeypad(
                          theme: theme,
                          hapticsEnabled: _controller.hapticsEnabled,
                          soundEnabled: _controller.soundEnabled,
                          onButtonPressed: _controller.onButtonPressed,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
        ),
      ),
    ),
        );
      },
    );
  }
}
