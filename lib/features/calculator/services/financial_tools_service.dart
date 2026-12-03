class DiscountTaxResult {
  final double originalPrice;
  final double discountPercent;
  final double taxPercent;
  final double discountAmount;
  final double priceAfterDiscount;
  final double taxAmount;
  final double finalPrice;

  const DiscountTaxResult({
    required this.originalPrice,
    required this.discountPercent,
    required this.taxPercent,
    required this.discountAmount,
    required this.priceAfterDiscount,
    required this.taxAmount,
    required this.finalPrice,
  });
}

class SplitBillResult {
  final double totalAmount;
  final double tipPercent;
  final int peopleCount;
  final double tipAmount;
  final double grandTotal;
  final double perPerson;

  const SplitBillResult({
    required this.totalAmount,
    required this.tipPercent,
    required this.peopleCount,
    required this.tipAmount,
    required this.grandTotal,
    required this.perPerson,
  });
}

class FinancialToolsService {
  const FinancialToolsService();

  DiscountTaxResult calculateDiscountAndTax({
    required double originalPrice,
    required double discountPercent,
    required double taxPercent,
  }) {
    final safePrice = originalPrice < 0 ? 0.0 : originalPrice;
    final safeDiscount = discountPercent.clamp(0.0, 100.0);
    final safeTax = taxPercent < 0 ? 0.0 : taxPercent;

    final discountAmount = safePrice * (safeDiscount / 100.0);
    final priceAfterDiscount = safePrice - discountAmount;
    final taxAmount = priceAfterDiscount * (safeTax / 100.0);
    final finalPrice = priceAfterDiscount + taxAmount;

    return DiscountTaxResult(
      originalPrice: safePrice,
      discountPercent: safeDiscount,
      taxPercent: safeTax,
      discountAmount: discountAmount,
      priceAfterDiscount: priceAfterDiscount,
      taxAmount: taxAmount,
      finalPrice: finalPrice,
    );
  }

  SplitBillResult calculateSplitBill({
    required double totalAmount,
    required double tipPercent,
    required int peopleCount,
  }) {
    final safeTotal = totalAmount < 0 ? 0.0 : totalAmount;
    final safeTip = tipPercent < 0 ? 0.0 : tipPercent;
    final safePeople = peopleCount < 1 ? 1 : peopleCount;

    final tipAmount = safeTotal * (safeTip / 100.0);
    final grandTotal = safeTotal + tipAmount;
    final perPerson = grandTotal / safePeople;

    return SplitBillResult(
      totalAmount: safeTotal,
      tipPercent: safeTip,
      peopleCount: safePeople,
      tipAmount: tipAmount,
      grandTotal: grandTotal,
      perPerson: perPerson,
    );
  }

  String formatAmount(double value) {
    if (value.isNaN || value.isInfinite) return '0';
    final normalized = value.abs() < 1e-9 ? 0.0 : value;
    final fixed = normalized.toStringAsFixed(2);
    if (fixed.endsWith('.00')) {
      return fixed.substring(0, fixed.length - 3);
    }
    return fixed;
  }
}
