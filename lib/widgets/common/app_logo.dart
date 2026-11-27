import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../theme/app_colors.dart';

/// Logo "42" con effetto LED: il tracciato bianco dell'SVG sopra due copie
/// sfocate colorate in blu che fanno da alone luminoso.
class AppLogo extends StatelessWidget {
  static const String asset = 'assets/branding/logo.svg';

  /// Proporzioni del viewBox di logo.svg (1003×820).
  static const double aspectRatio = 1003 / 820;

  final double width;

  const AppLogo({this.width = 120, super.key});

  @override
  Widget build(BuildContext context) {
    final double height = width / aspectRatio;

    Widget layer(Color color, double blur) {
      final svg = SvgPicture.asset(
        asset,
        width: width,
        height: height,
        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
      );
      if (blur == 0) return svg;
      return ImageFiltered(
        imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur, tileMode: TileMode.decal),
        child: svg,
      );
    }

    return Semantics(
      label: 'Logo Swifty Companion',
      image: true,
      child: SizedBox(
        width: width,
        height: height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            layer(AppColors.primary, width * 0.07),
            layer(AppColors.secondary, width * 0.02),
            layer(Colors.white, 0),
          ],
        ),
      ),
    );
  }
}

/// Scritta "Swifty Companion" in bianco con alone blu, abbinata al logo LED.
class AppWordmark extends StatelessWidget {
  final double fontSize;

  const AppWordmark({this.fontSize = 28, super.key});

  @override
  Widget build(BuildContext context) {
    return Text(
      'Swifty Companion',
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.headlineMedium?.copyWith(
        fontSize: fontSize,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.5,
        color: Colors.white,
        shadows: const [
          Shadow(color: AppColors.primary, blurRadius: 18),
          Shadow(color: AppColors.secondary, blurRadius: 4),
        ],
      ),
    );
  }
}
