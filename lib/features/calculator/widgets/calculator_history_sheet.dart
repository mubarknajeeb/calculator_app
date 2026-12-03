import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../controllers/calculator_controller.dart';
import '../models/calculation_record.dart';

class CalculatorHistorySheet extends StatelessWidget {
  final CalculatorController controller;

  const CalculatorHistorySheet({
    super.key,
    required this.controller,
  });

  static Future<void> show(BuildContext context, CalculatorController controller) {
    final theme = controller.theme;
    return showModalBottomSheet(
      context: context,
      backgroundColor: theme.surfaceColor,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => CalculatorHistorySheet(controller: controller),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final history = controller.history;
        final theme = controller.theme;

        return DraggableScrollableSheet(
          initialChildSize: 0.65,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Column(
              children: [
                // Drag handle
                Center(
                  child: Container(
                    margin: const EdgeInsets.only(top: 12, bottom: 8),
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),

                // Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'History',
                        style: TextStyle(
                          color: theme.displayResultColor,
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 0.5,
                        ),
                      ),
                      Row(
                        children: [
                          if (history.isNotEmpty) ...[
                            IconButton(
                              icon: Icon(
                                Icons.ios_share_rounded,
                                color: theme.accentColor,
                                size: 22,
                              ),
                              tooltip: 'Export history',
                              onPressed: () {
                                HapticFeedback.selectionClick();
                                final exported = controller.exportHistoryAsText();
                                Clipboard.setData(ClipboardData(text: exported));
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: const Text('تم نسخ السجل بالكامل جاهزاً للمشاركة'),
                                    backgroundColor: theme.surfaceColor,
                                    behavior: SnackBarBehavior.floating,
                                    duration: const Duration(seconds: 2),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_sweep_outlined,
                                color: Color(0xFFFF453A),
                                size: 24,
                              ),
                              tooltip: 'Clear history',
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                _showClearConfirmation(context);
                              },
                            ),
                          ],
                          IconButton(
                            icon: Icon(
                              Icons.close_rounded,
                              color: theme.displayEquationColor,
                              size: 24,
                            ),
                            tooltip: 'Close',
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Divider(color: theme.dividerColor, height: 1),

                // History Content
                Expanded(
                  child: history.isEmpty
                      ? _buildEmptyState()
                      : ListView.separated(
                          controller: scrollController,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          itemCount: history.length,
                          separatorBuilder: (context, index) => Divider(
                            color: theme.dividerColor,
                            height: 1,
                          ),
                          itemBuilder: (context, index) {
                            final record = history[index];
                            return _buildHistoryItem(context, record);
                          },
                        ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(
            Icons.history_toggle_off_rounded,
            size: 64,
            color: Color(0xFF484850),
          ),
          SizedBox(height: 16),
          Text(
            'No history yet',
            style: TextStyle(
              color: Color(0xFF8E8E93),
              fontSize: 18,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Completed calculations will appear here',
            style: TextStyle(
              color: Color(0xFF636366),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHistoryItem(BuildContext context, CalculationRecord record) {
    final theme = controller.theme;
    return Dismissible(
      key: ValueKey(record.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        color: const Color(0xFFFF453A).withValues(alpha: 0.15),
        child: const Icon(
          Icons.delete_outline_rounded,
          color: Color(0xFFFF453A),
        ),
      ),
      onDismissed: (_) {
        controller.deleteHistoryItem(record.id);
        HapticFeedback.lightImpact();
      },
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          HapticFeedback.lightImpact();
          controller.recallHistory(record);
          Navigator.pop(context);
        },
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${record.formattedDate}  ${record.formattedTime}',
                    style: TextStyle(
                      color: theme.displayEquationColor.withAlpha(140),
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    record.equation,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: theme.displayEquationColor,
                      fontSize: 17,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.copy_rounded,
                      size: 18,
                      color: theme.accentColor,
                    ),
                    tooltip: 'Copy result',
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: record.result));
                      HapticFeedback.selectionClick();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Copied "${record.result}" to clipboard'),
                          duration: const Duration(seconds: 1),
                          behavior: SnackBarBehavior.floating,
                          backgroundColor: theme.surfaceColor,
                        ),
                      );
                    },
                  ),
                  Expanded(
                    child: Text(
                      record.result,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        color: theme.displayResultColor,
                        fontSize: 26,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showClearConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E26),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text(
          'Clear History?',
          style: TextStyle(color: Colors.white, fontSize: 19),
        ),
        content: const Text(
          'This will permanently remove all calculation records.',
          style: TextStyle(color: Color(0xFF8E8E93), fontSize: 15),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text(
              'Cancel',
              style: TextStyle(color: Colors.white70),
            ),
          ),
          TextButton(
            onPressed: () {
              controller.clearHistory();
              Navigator.pop(dialogCtx);
            },
            child: const Text(
              'Clear All',
              style: TextStyle(
                color: Color(0xFFFF453A),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
