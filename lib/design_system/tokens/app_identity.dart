import 'dart:ui' show lerpDouble;
import 'package:flutter/material.dart';

enum AppIdentityType {
  auroraGlow,
  tactile3d,
  liquidGlass,
  m3Expressive,
  neumorphism,
  claymorphism,
  neoBrutalism,
  bentoMinimal,
}

class AppIdentityTheme extends ThemeExtension<AppIdentityTheme> {
  final AppIdentityType identityType;
  final String name;
  final String nameArabic;
  final String taglineArabic;

  final Color backgroundColor;
  final Color secondaryBackgroundColor;
  final Color surfaceColor;
  final Color elevatedSurfaceColor;

  final Color displayResultColor;
  final Color displayEquationColor;

  final Color numberButtonBg;
  final Color numberButtonText;
  final Color operatorButtonBg;
  final Color operatorButtonText;
  final Color actionButtonBg;
  final Color actionButtonText;
  final Color scientificButtonBg;
  final Color scientificButtonText;

  final Color accentColor;
  final Color secondaryAccentColor;
  final Color badgeBg;
  final Color badgeText;
  final Color dividerColor;

  final Color borderColor;
  final double borderWidth;
  final double radius;
  final double blurSigma;
  final Color shadowColor;
  final Color highlightColor;

  const AppIdentityTheme({
    required this.identityType,
    required this.name,
    required this.nameArabic,
    required this.taglineArabic,
    required this.backgroundColor,
    required this.secondaryBackgroundColor,
    required this.surfaceColor,
    required this.elevatedSurfaceColor,
    required this.displayResultColor,
    required this.displayEquationColor,
    required this.numberButtonBg,
    required this.numberButtonText,
    required this.operatorButtonBg,
    required this.operatorButtonText,
    required this.actionButtonBg,
    required this.actionButtonText,
    required this.scientificButtonBg,
    required this.scientificButtonText,
    required this.accentColor,
    required this.secondaryAccentColor,
    required this.badgeBg,
    required this.badgeText,
    required this.dividerColor,
    required this.borderColor,
    required this.borderWidth,
    required this.radius,
    required this.blurSigma,
    required this.shadowColor,
    required this.highlightColor,
  });

  bool get isLightSurface => backgroundColor.computeLuminance() > 0.45;

  static const List<AppIdentityTheme> allThemes = allIdentities;

  /// 1. Aurora Glow & Neon Dark (Default Luxury Dark)
  static const AppIdentityTheme auroraGlow = AppIdentityTheme(
    identityType: AppIdentityType.auroraGlow,
    name: 'Aurora Glow',
    nameArabic: 'الشفق المضيء',
    taglineArabic: 'داكن عميق بحدود شفقية متوهجة',
    backgroundColor: Color(0xFF070913),
    secondaryBackgroundColor: Color(0xFF111633),
    surfaceColor: Color(0xFF0E1324),
    elevatedSurfaceColor: Color(0xFF161D35),
    displayResultColor: Color(0xFFF8FAFC),
    displayEquationColor: Color(0xFF94A3B8),
    numberButtonBg: Color(0xFF13192E),
    numberButtonText: Color(0xFFF1F5F9),
    operatorButtonBg: Color(0xFF6366F1),
    operatorButtonText: Colors.white,
    actionButtonBg: Color(0xFF1E2644),
    actionButtonText: Color(0xFF38BDF8),
    scientificButtonBg: Color(0xFF10172B),
    scientificButtonText: Color(0xFFA78BFA),
    accentColor: Color(0xFF38BDF8),
    secondaryAccentColor: Color(0xFFA855F7),
    badgeBg: Color(0xFF1A2240),
    badgeText: Color(0xFF38BDF8),
    dividerColor: Color(0xFF232B4D),
    borderColor: Color(0xFF2E3A68),
    borderWidth: 1.1,
    radius: 22.0,
    blurSigma: 0.0,
    shadowColor: Color(0x9938BDF8),
    highlightColor: Color(0x44A855F7),
  );

  /// 2. Tactile 3D & Mechanical Keycaps
  static const AppIdentityTheme tactile3d = AppIdentityTheme(
    identityType: AppIdentityType.tactile3d,
    name: 'Tactile 3D',
    nameArabic: 'مفاتيح 3D الميكانيكية',
    taglineArabic: 'أزرار ميكانيكية بعمق لمسي وارتداد فوري',
    backgroundColor: Color(0xFF111216),
    secondaryBackgroundColor: Color(0xFF1B1D24),
    surfaceColor: Color(0xFF181A20),
    elevatedSurfaceColor: Color(0xFF242730),
    displayResultColor: Color(0xFFFAFAFA),
    displayEquationColor: Color(0xFF9CA3AF),
    numberButtonBg: Color(0xFF282B34),
    numberButtonText: Colors.white,
    operatorButtonBg: Color(0xFFFF8A00),
    operatorButtonText: Colors.white,
    actionButtonBg: Color(0xFF363A46),
    actionButtonText: Color(0xFFE5E7EB),
    scientificButtonBg: Color(0xFF1E2129),
    scientificButtonText: Color(0xFF60A5FA),
    accentColor: Color(0xFFFF8A00),
    secondaryAccentColor: Color(0xFF60A5FA),
    badgeBg: Color(0xFF242730),
    badgeText: Color(0xFFFF8A00),
    dividerColor: Color(0xFF2B2F3B),
    borderColor: Color(0xFF3A3F4E),
    borderWidth: 1.0,
    radius: 20.0,
    blurSigma: 0.0,
    shadowColor: Color(0xFF060709),
    highlightColor: Color(0x28FFFFFF),
  );

  /// 3. Liquid Glass & Refractive Glassmorphism
  static const AppIdentityTheme liquidGlass = AppIdentityTheme(
    identityType: AppIdentityType.liquidGlass,
    name: 'Liquid Glass',
    nameArabic: 'الزجاج السائل',
    taglineArabic: 'طبقات زجاجية ضبابية بحواف عاكسة للضوء',
    backgroundColor: Color(0xFF0A1428),
    secondaryBackgroundColor: Color(0xFF1A103D),
    surfaceColor: Color(0x5516223D),
    elevatedSurfaceColor: Color(0x66213257),
    displayResultColor: Colors.white,
    displayEquationColor: Color(0xFFBBD0F0),
    numberButtonBg: Color(0x30FFFFFF),
    numberButtonText: Colors.white,
    operatorButtonBg: Color(0xCC0EA5E9),
    operatorButtonText: Colors.white,
    actionButtonBg: Color(0x4094A3B8),
    actionButtonText: Color(0xFFE0F2FE),
    scientificButtonBg: Color(0x2238BDF8),
    scientificButtonText: Color(0xFF7DD3FC),
    accentColor: Color(0xFF38BDF8),
    secondaryAccentColor: Color(0xFFF472B6),
    badgeBg: Color(0x33FFFFFF),
    badgeText: Color(0xFFE0F2FE),
    dividerColor: Color(0x33FFFFFF),
    borderColor: Color(0x4DFFFFFF),
    borderWidth: 1.2,
    radius: 24.0,
    blurSigma: 14.0,
    shadowColor: Color(0x55000000),
    highlightColor: Color(0x55FFFFFF),
  );

  /// 4. Material 3 Expressive & Kinetic Fluid
  static const AppIdentityTheme m3Expressive = AppIdentityTheme(
    identityType: AppIdentityType.m3Expressive,
    name: 'M3 Expressive',
    nameArabic: 'التعبيري النابض',
    taglineArabic: 'أشكال عضوية ديناميكية ونوابض مرنة',
    backgroundColor: Color(0xFF141218),
    secondaryBackgroundColor: Color(0xFF211B2B),
    surfaceColor: Color(0xFF1D1B20),
    elevatedSurfaceColor: Color(0xFF2B2930),
    displayResultColor: Color(0xFFE6E0E9),
    displayEquationColor: Color(0xFFCAC4D0),
    numberButtonBg: Color(0xFF2B2930),
    numberButtonText: Color(0xFFE6E0E9),
    operatorButtonBg: Color(0xFFD0BCFF),
    operatorButtonText: Color(0xFF381E72),
    actionButtonBg: Color(0xFF4A4458),
    actionButtonText: Color(0xFFE8DEF8),
    scientificButtonBg: Color(0xFF332D41),
    scientificButtonText: Color(0xFFCCC2DC),
    accentColor: Color(0xFFD0BCFF),
    secondaryAccentColor: Color(0xFFEFB8C8),
    badgeBg: Color(0xFF4A4458),
    badgeText: Color(0xFFEADDFF),
    dividerColor: Color(0xFF49454F),
    borderColor: Color(0xFF49454F),
    borderWidth: 0.8,
    radius: 28.0,
    blurSigma: 0.0,
    shadowColor: Color(0x66000000),
    highlightColor: Color(0x1FD0BCFF),
  );

  /// 5. Neumorphism / Soft UI
  static const AppIdentityTheme neumorphism = AppIdentityTheme(
    identityType: AppIdentityType.neumorphism,
    name: 'Neumorphism',
    nameArabic: 'الناعم البارز',
    taglineArabic: 'أسطح أحادية بارزة بظلال ناعمة متعاكسة',
    backgroundColor: Color(0xFF212428),
    secondaryBackgroundColor: Color(0xFF212428),
    surfaceColor: Color(0xFF212428),
    elevatedSurfaceColor: Color(0xFF272B30),
    displayResultColor: Color(0xFFF3F4F6),
    displayEquationColor: Color(0xFF9CA3AF),
    numberButtonBg: Color(0xFF212428),
    numberButtonText: Color(0xFFF3F4F6),
    operatorButtonBg: Color(0xFF212428),
    operatorButtonText: Color(0xFF2DD4BF),
    actionButtonBg: Color(0xFF212428),
    actionButtonText: Color(0xFFFBBF24),
    scientificButtonBg: Color(0xFF212428),
    scientificButtonText: Color(0xFF60A5FA),
    accentColor: Color(0xFF2DD4BF),
    secondaryAccentColor: Color(0xFF60A5FA),
    badgeBg: Color(0xFF212428),
    badgeText: Color(0xFF2DD4BF),
    dividerColor: Color(0xFF2D3136),
    borderColor: Color(0xFF2B2F35),
    borderWidth: 0.6,
    radius: 22.0,
    blurSigma: 0.0,
    shadowColor: Color(0xFF131517),
    highlightColor: Color(0xFF31353B),
  );

  /// 6. Claymorphism / Inflated 3D
  static const AppIdentityTheme claymorphism = AppIdentityTheme(
    identityType: AppIdentityType.claymorphism,
    name: 'Claymorphism',
    nameArabic: 'الطيني المنتفخ',
    taglineArabic: 'ملمس مطفأ منتفخ بزوايا دائرية مريحة',
    backgroundColor: Color(0xFF1B2138),
    secondaryBackgroundColor: Color(0xFF232B47),
    surfaceColor: Color(0xFF262F4F),
    elevatedSurfaceColor: Color(0xFF2F3A60),
    displayResultColor: Color(0xFFF8FAFC),
    displayEquationColor: Color(0xFFA5B4FC),
    numberButtonBg: Color(0xFF2C365A),
    numberButtonText: Color(0xFFF8FAFC),
    operatorButtonBg: Color(0xFFFF6B8B),
    operatorButtonText: Colors.white,
    actionButtonBg: Color(0xFF3B4978),
    actionButtonText: Color(0xFFC7D2FE),
    scientificButtonBg: Color(0xFF232B49),
    scientificButtonText: Color(0xFF7DD3FC),
    accentColor: Color(0xFFFF6B8B),
    secondaryAccentColor: Color(0xFF818CF8),
    badgeBg: Color(0xFF35416B),
    badgeText: Color(0xFFFF9EBB),
    dividerColor: Color(0xFF384570),
    borderColor: Color(0x33FFFFFF),
    borderWidth: 1.0,
    radius: 28.0,
    blurSigma: 0.0,
    shadowColor: Color(0x990D1121),
    highlightColor: Color(0x38FFFFFF),
  );

  /// 7. Neo-Brutalism / Brutalist UI
  static const AppIdentityTheme neoBrutalism = AppIdentityTheme(
    identityType: AppIdentityType.neoBrutalism,
    name: 'Neo-Brutalism',
    nameArabic: 'النيوبروتالي الجريء',
    taglineArabic: 'حدود صلبة حادة وتباين ألوان جريء',
    backgroundColor: Color(0xFFFDF6E3),
    secondaryBackgroundColor: Color(0xFFF5ECD2),
    surfaceColor: Color(0xFFFFFFFF),
    elevatedSurfaceColor: Color(0xFFFFFBEB),
    displayResultColor: Color(0xFF111111),
    displayEquationColor: Color(0xFF444444),
    numberButtonBg: Color(0xFFFFFFFF),
    numberButtonText: Color(0xFF111111),
    operatorButtonBg: Color(0xFFFFC900),
    operatorButtonText: Color(0xFF111111),
    actionButtonBg: Color(0xFFA7F3D0),
    actionButtonText: Color(0xFF111111),
    scientificButtonBg: Color(0xFFBAE6FD),
    scientificButtonText: Color(0xFF111111),
    accentColor: Color(0xFFFF5E5B),
    secondaryAccentColor: Color(0xFFFFC900),
    badgeBg: Color(0xFFFFC900),
    badgeText: Color(0xFF111111),
    dividerColor: Color(0xFF111111),
    borderColor: Color(0xFF111111),
    borderWidth: 2.5,
    radius: 12.0,
    blurSigma: 0.0,
    shadowColor: Color(0xFF111111),
    highlightColor: Color(0x00FFFFFF),
  );

  /// 8. Bento Minimal & Swiss Clean
  static const AppIdentityTheme bentoMinimal = AppIdentityTheme(
    identityType: AppIdentityType.bentoMinimal,
    name: 'Bento Minimal',
    nameArabic: 'السويسري النقي',
    taglineArabic: 'شبكات معيارية دقيقة وفراغ بصري متوازن',
    backgroundColor: Color(0xFF0B0B0D),
    secondaryBackgroundColor: Color(0xFF121215),
    surfaceColor: Color(0xFF141418),
    elevatedSurfaceColor: Color(0xFF1B1B20),
    displayResultColor: Color(0xFFFAFAFA),
    displayEquationColor: Color(0xFF8E8E93),
    numberButtonBg: Color(0xFF16161B),
    numberButtonText: Color(0xFFFAFAFA),
    operatorButtonBg: Color(0xFFFAFAFA),
    operatorButtonText: Color(0xFF0B0B0D),
    actionButtonBg: Color(0xFF202026),
    actionButtonText: Color(0xFFE4E4E7),
    scientificButtonBg: Color(0xFF121216),
    scientificButtonText: Color(0xFFA1A1AA),
    accentColor: Color(0xFFFAFAFA),
    secondaryAccentColor: Color(0xFF71717A),
    badgeBg: Color(0xFF1E1E24),
    badgeText: Color(0xFFFAFAFA),
    dividerColor: Color(0xFF27272A),
    borderColor: Color(0xFF27272A),
    borderWidth: 1.0,
    radius: 16.0,
    blurSigma: 0.0,
    shadowColor: Color(0x33000000),
    highlightColor: Color(0x14FFFFFF),
  );

  static const List<AppIdentityTheme> allIdentities = [
    auroraGlow,
    tactile3d,
    liquidGlass,
    m3Expressive,
    neumorphism,
    claymorphism,
    neoBrutalism,
    bentoMinimal,
  ];

  static AppIdentityTheme fromType(AppIdentityType type) {
    switch (type) {
      case AppIdentityType.auroraGlow:
        return auroraGlow;
      case AppIdentityType.tactile3d:
        return tactile3d;
      case AppIdentityType.liquidGlass:
        return liquidGlass;
      case AppIdentityType.m3Expressive:
        return m3Expressive;
      case AppIdentityType.neumorphism:
        return neumorphism;
      case AppIdentityType.claymorphism:
        return claymorphism;
      case AppIdentityType.neoBrutalism:
        return neoBrutalism;
      case AppIdentityType.bentoMinimal:
        return bentoMinimal;
    }
  }

  @override
  AppIdentityTheme copyWith({
    AppIdentityType? identityType,
    String? name,
    String? nameArabic,
    String? taglineArabic,
    Color? backgroundColor,
    Color? secondaryBackgroundColor,
    Color? surfaceColor,
    Color? elevatedSurfaceColor,
    Color? displayResultColor,
    Color? displayEquationColor,
    Color? numberButtonBg,
    Color? numberButtonText,
    Color? operatorButtonBg,
    Color? operatorButtonText,
    Color? actionButtonBg,
    Color? actionButtonText,
    Color? scientificButtonBg,
    Color? scientificButtonText,
    Color? accentColor,
    Color? secondaryAccentColor,
    Color? badgeBg,
    Color? badgeText,
    Color? dividerColor,
    Color? borderColor,
    double? borderWidth,
    double? radius,
    double? blurSigma,
    Color? shadowColor,
    Color? highlightColor,
  }) {
    return AppIdentityTheme(
      identityType: identityType ?? this.identityType,
      name: name ?? this.name,
      nameArabic: nameArabic ?? this.nameArabic,
      taglineArabic: taglineArabic ?? this.taglineArabic,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      secondaryBackgroundColor:
          secondaryBackgroundColor ?? this.secondaryBackgroundColor,
      surfaceColor: surfaceColor ?? this.surfaceColor,
      elevatedSurfaceColor: elevatedSurfaceColor ?? this.elevatedSurfaceColor,
      displayResultColor: displayResultColor ?? this.displayResultColor,
      displayEquationColor: displayEquationColor ?? this.displayEquationColor,
      numberButtonBg: numberButtonBg ?? this.numberButtonBg,
      numberButtonText: numberButtonText ?? this.numberButtonText,
      operatorButtonBg: operatorButtonBg ?? this.operatorButtonBg,
      operatorButtonText: operatorButtonText ?? this.operatorButtonText,
      actionButtonBg: actionButtonBg ?? this.actionButtonBg,
      actionButtonText: actionButtonText ?? this.actionButtonText,
      scientificButtonBg: scientificButtonBg ?? this.scientificButtonBg,
      scientificButtonText: scientificButtonText ?? this.scientificButtonText,
      accentColor: accentColor ?? this.accentColor,
      secondaryAccentColor: secondaryAccentColor ?? this.secondaryAccentColor,
      badgeBg: badgeBg ?? this.badgeBg,
      badgeText: badgeText ?? this.badgeText,
      dividerColor: dividerColor ?? this.dividerColor,
      borderColor: borderColor ?? this.borderColor,
      borderWidth: borderWidth ?? this.borderWidth,
      radius: radius ?? this.radius,
      blurSigma: blurSigma ?? this.blurSigma,
      shadowColor: shadowColor ?? this.shadowColor,
      highlightColor: highlightColor ?? this.highlightColor,
    );
  }

  @override
  AppIdentityTheme lerp(ThemeExtension<AppIdentityTheme>? other, double t) {
    if (other is! AppIdentityTheme) return this;
    return AppIdentityTheme(
      identityType: t < 0.5 ? identityType : other.identityType,
      name: t < 0.5 ? name : other.name,
      nameArabic: t < 0.5 ? nameArabic : other.nameArabic,
      taglineArabic: t < 0.5 ? taglineArabic : other.taglineArabic,
      backgroundColor: Color.lerp(backgroundColor, other.backgroundColor, t)!,
      secondaryBackgroundColor: Color.lerp(
        secondaryBackgroundColor,
        other.secondaryBackgroundColor,
        t,
      )!,
      surfaceColor: Color.lerp(surfaceColor, other.surfaceColor, t)!,
      elevatedSurfaceColor:
          Color.lerp(elevatedSurfaceColor, other.elevatedSurfaceColor, t)!,
      displayResultColor:
          Color.lerp(displayResultColor, other.displayResultColor, t)!,
      displayEquationColor:
          Color.lerp(displayEquationColor, other.displayEquationColor, t)!,
      numberButtonBg: Color.lerp(numberButtonBg, other.numberButtonBg, t)!,
      numberButtonText:
          Color.lerp(numberButtonText, other.numberButtonText, t)!,
      operatorButtonBg:
          Color.lerp(operatorButtonBg, other.operatorButtonBg, t)!,
      operatorButtonText:
          Color.lerp(operatorButtonText, other.operatorButtonText, t)!,
      actionButtonBg: Color.lerp(actionButtonBg, other.actionButtonBg, t)!,
      actionButtonText:
          Color.lerp(actionButtonText, other.actionButtonText, t)!,
      scientificButtonBg:
          Color.lerp(scientificButtonBg, other.scientificButtonBg, t)!,
      scientificButtonText:
          Color.lerp(scientificButtonText, other.scientificButtonText, t)!,
      accentColor: Color.lerp(accentColor, other.accentColor, t)!,
      secondaryAccentColor:
          Color.lerp(secondaryAccentColor, other.secondaryAccentColor, t)!,
      badgeBg: Color.lerp(badgeBg, other.badgeBg, t)!,
      badgeText: Color.lerp(badgeText, other.badgeText, t)!,
      dividerColor: Color.lerp(dividerColor, other.dividerColor, t)!,
      borderColor: Color.lerp(borderColor, other.borderColor, t)!,
      borderWidth: lerpDouble(borderWidth, other.borderWidth, t) ?? borderWidth,
      radius: lerpDouble(radius, other.radius, t) ?? radius,
      blurSigma: lerpDouble(blurSigma, other.blurSigma, t) ?? blurSigma,
      shadowColor: Color.lerp(shadowColor, other.shadowColor, t)!,
      highlightColor: Color.lerp(highlightColor, other.highlightColor, t)!,
    );
  }
}
