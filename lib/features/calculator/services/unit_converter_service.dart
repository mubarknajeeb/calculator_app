import 'package:flutter/material.dart';

enum UnitCategory {
  weight,
  length,
  temperature,
  data,
}

class UnitDefinition {
  final String id;
  final String symbol;
  final String nameArabic;
  final String nameEnglish;
  final UnitCategory category;

  /// Multiplier to convert 1 unit of this type into the category's base unit.
  /// Unused for temperature (which uses affine formulas).
  final double factorToBase;

  const UnitDefinition({
    required this.id,
    required this.symbol,
    required this.nameArabic,
    required this.nameEnglish,
    required this.category,
    this.factorToBase = 1.0,
  });
}

class UnitCategoryInfo {
  final UnitCategory category;
  final String titleArabic;
  final String titleEnglish;
  final IconData icon;
  final List<UnitDefinition> units;

  const UnitCategoryInfo({
    required this.category,
    required this.titleArabic,
    required this.titleEnglish,
    required this.icon,
    required this.units,
  });
}

class UnitConverterService {
  const UnitConverterService();

  static const List<UnitDefinition> weightUnits = [
    UnitDefinition(
      id: 'kg',
      symbol: 'kg',
      nameArabic: 'كيلوجرام',
      nameEnglish: 'Kilogram',
      category: UnitCategory.weight,
      factorToBase: 1.0,
    ),
    UnitDefinition(
      id: 'g',
      symbol: 'g',
      nameArabic: 'جرام',
      nameEnglish: 'Gram',
      category: UnitCategory.weight,
      factorToBase: 0.001,
    ),
    UnitDefinition(
      id: 'lbs',
      symbol: 'lbs',
      nameArabic: 'رطل',
      nameEnglish: 'Pound',
      category: UnitCategory.weight,
      factorToBase: 0.45359237,
    ),
    UnitDefinition(
      id: 'oz',
      symbol: 'oz',
      nameArabic: 'أونصة',
      nameEnglish: 'Ounce',
      category: UnitCategory.weight,
      factorToBase: 0.028349523125,
    ),
  ];

  static const List<UnitDefinition> lengthUnits = [
    UnitDefinition(
      id: 'm',
      symbol: 'm',
      nameArabic: 'متر',
      nameEnglish: 'Meter',
      category: UnitCategory.length,
      factorToBase: 1.0,
    ),
    UnitDefinition(
      id: 'cm',
      symbol: 'cm',
      nameArabic: 'سنتيمتر',
      nameEnglish: 'Centimeter',
      category: UnitCategory.length,
      factorToBase: 0.01,
    ),
    UnitDefinition(
      id: 'km',
      symbol: 'km',
      nameArabic: 'كيلومتر',
      nameEnglish: 'Kilometer',
      category: UnitCategory.length,
      factorToBase: 1000.0,
    ),
    UnitDefinition(
      id: 'inch',
      symbol: 'in',
      nameArabic: 'بوصة',
      nameEnglish: 'Inch',
      category: UnitCategory.length,
      factorToBase: 0.0254,
    ),
    UnitDefinition(
      id: 'ft',
      symbol: 'ft',
      nameArabic: 'قدم',
      nameEnglish: 'Foot',
      category: UnitCategory.length,
      factorToBase: 0.3048,
    ),
    UnitDefinition(
      id: 'mile',
      symbol: 'mi',
      nameArabic: 'ميل',
      nameEnglish: 'Mile',
      category: UnitCategory.length,
      factorToBase: 1609.344,
    ),
  ];

  static const List<UnitDefinition> temperatureUnits = [
    UnitDefinition(
      id: 'c',
      symbol: '°C',
      nameArabic: 'مئوية',
      nameEnglish: 'Celsius',
      category: UnitCategory.temperature,
    ),
    UnitDefinition(
      id: 'f',
      symbol: '°F',
      nameArabic: 'فهرنهايت',
      nameEnglish: 'Fahrenheit',
      category: UnitCategory.temperature,
    ),
    UnitDefinition(
      id: 'k',
      symbol: 'K',
      nameArabic: 'كلفن',
      nameEnglish: 'Kelvin',
      category: UnitCategory.temperature,
    ),
  ];

  static const List<UnitDefinition> dataUnits = [
    UnitDefinition(
      id: 'b',
      symbol: 'B',
      nameArabic: 'بايت',
      nameEnglish: 'Byte',
      category: UnitCategory.data,
      factorToBase: 1.0,
    ),
    UnitDefinition(
      id: 'kb',
      symbol: 'KB',
      nameArabic: 'كيلوبايت',
      nameEnglish: 'Kilobyte',
      category: UnitCategory.data,
      factorToBase: 1024.0,
    ),
    UnitDefinition(
      id: 'mb',
      symbol: 'MB',
      nameArabic: 'ميغابايت',
      nameEnglish: 'Megabyte',
      category: UnitCategory.data,
      factorToBase: 1024.0 * 1024.0,
    ),
    UnitDefinition(
      id: 'gb',
      symbol: 'GB',
      nameArabic: 'غيغابايت',
      nameEnglish: 'Gigabyte',
      category: UnitCategory.data,
      factorToBase: 1024.0 * 1024.0 * 1024.0,
    ),
    UnitDefinition(
      id: 'tb',
      symbol: 'TB',
      nameArabic: 'تيرابايت',
      nameEnglish: 'Terabyte',
      category: UnitCategory.data,
      factorToBase: 1024.0 * 1024.0 * 1024.0 * 1024.0,
    ),
  ];

  static const List<UnitCategoryInfo> categories = [
    UnitCategoryInfo(
      category: UnitCategory.weight,
      titleArabic: 'الأوزان',
      titleEnglish: 'Weight',
      icon: Icons.monitor_weight_outlined,
      units: weightUnits,
    ),
    UnitCategoryInfo(
      category: UnitCategory.length,
      titleArabic: 'الأطوال',
      titleEnglish: 'Length',
      icon: Icons.straighten_rounded,
      units: lengthUnits,
    ),
    UnitCategoryInfo(
      category: UnitCategory.temperature,
      titleArabic: 'الحرارة',
      titleEnglish: 'Temp',
      icon: Icons.thermostat_rounded,
      units: temperatureUnits,
    ),
    UnitCategoryInfo(
      category: UnitCategory.data,
      titleArabic: 'البيانات',
      titleEnglish: 'Data',
      icon: Icons.sd_storage_outlined,
      units: dataUnits,
    ),
  ];

  static UnitCategoryInfo infoFor(UnitCategory category) {
    return categories.firstWhere((info) => info.category == category);
  }

  double convert({
    required double value,
    required UnitDefinition from,
    required UnitDefinition to,
  }) {
    if (from.id == to.id) return value;

    if (from.category == UnitCategory.temperature &&
        to.category == UnitCategory.temperature) {
      return _convertTemperature(value, from.id, to.id);
    }

    final baseValue = value * from.factorToBase;
    return baseValue / to.factorToBase;
  }

  double _convertTemperature(double value, String fromId, String toId) {
    final double celsius;
    switch (fromId) {
      case 'c':
        celsius = value;
        break;
      case 'f':
        celsius = (value - 32.0) * 5.0 / 9.0;
        break;
      case 'k':
        celsius = value - 273.15;
        break;
      default:
        celsius = value;
    }

    switch (toId) {
      case 'c':
        return celsius;
      case 'f':
        return (celsius * 9.0 / 5.0) + 32.0;
      case 'k':
        return celsius + 273.15;
      default:
        return celsius;
    }
  }

  String formatValue(double value) {
    if (value.isNaN || value.isInfinite) return 'Error';
    // Avoid -0 display
    final normalized = value.abs() < 1e-12 ? 0.0 : value;

    if ((normalized - normalized.roundToDouble()).abs() < 1e-10 &&
        normalized.abs() < 1e12) {
      return normalized.round().toString();
    }

    String str = normalized.toStringAsPrecision(10);
    if (!str.contains('e') && !str.contains('E') && str.contains('.')) {
      str = str.replaceAll(RegExp(r'0+$'), '');
      str = str.replaceAll(RegExp(r'\.$'), '');
    }
    return str;
  }
}
