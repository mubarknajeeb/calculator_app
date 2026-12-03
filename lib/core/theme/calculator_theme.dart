import '../../design_system/tokens/app_identity.dart';

export '../../design_system/tokens/app_identity.dart';

typedef CalculatorTheme = AppIdentityTheme;
typedef CalculatorThemeType = AppIdentityType;

AppIdentityType? parseLegacyOrIdentityType(String? rawName) {
  if (rawName == null) return null;

  for (final type in AppIdentityType.values) {
    if (type.name == rawName) {
      return type;
    }
  }

  switch (rawName) {
    case 'midnight':
      return AppIdentityType.tactile3d;
    case 'deepOcean':
      return AppIdentityType.liquidGlass;
    case 'neonMatrix':
      return AppIdentityType.auroraGlow;
    case 'monochrome':
      return AppIdentityType.bentoMinimal;
    default:
      return null;
  }
}
