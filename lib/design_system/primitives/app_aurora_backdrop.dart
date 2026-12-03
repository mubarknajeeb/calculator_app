import 'package:flutter/material.dart';
import '../tokens/app_identity.dart';

class AppAmbientBackground extends StatelessWidget {
  final AppIdentityTheme identity;
  final Widget child;

  const AppAmbientBackground({
    super.key,
    required this.identity,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final hasAmbientOrbs = identity.identityType == AppIdentityType.auroraGlow ||
        identity.identityType == AppIdentityType.liquidGlass ||
        identity.identityType == AppIdentityType.claymorphism;

    return Stack(
      fit: StackFit.expand,
      children: [
        // Base solid/gradient backdrop isolated in RepaintBoundary
        RepaintBoundary(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  identity.backgroundColor,
                  identity.secondaryBackgroundColor,
                ],
              ),
            ),
            child: hasAmbientOrbs
                ? Stack(
                    children: [
                      Positioned(
                        top: -90,
                        right: -70,
                        child: Container(
                          width: 280,
                          height: 280,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                identity.accentColor.withAlpha(
                                  identity.identityType == AppIdentityType.liquidGlass
                                      ? 95
                                      : 55,
                                ),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 120,
                        left: -80,
                        child: Container(
                          width: 260,
                          height: 260,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: [
                                identity.secondaryAccentColor.withAlpha(
                                  identity.identityType == AppIdentityType.liquidGlass
                                      ? 85
                                      : 45,
                                ),
                                Colors.transparent,
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  )
                : const SizedBox.expand(),
          ),
        ),
        child,
      ],
    );
  }
}
