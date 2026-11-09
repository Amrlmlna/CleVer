import 'package:flutter/material.dart';

/// Renders an asset icon in an arbitrary color by replacing every non-
/// transparent pixel with the target color (keeps the glyph's alpha).
/// Lets one exported PNG per glyph serve both color variants (e.g. vanilla
/// on the active nav pill, midnight on the inactive one).
class TintedAssetIcon extends StatelessWidget {
  final String asset;
  final Color color;
  final double size;

  /// Defaults to [BoxFit.scaleDown]; decorative textures pass their own.
  final BoxFit? fit;

  const TintedAssetIcon({
    super.key,
    required this.asset,
    required this.color,
    this.size = 24,
    this.fit,
  });

  @override
  Widget build(BuildContext context) {
    return ColorFiltered(
      // Channels run 0–255. Multiplying can only darken (a vanilla→midnight
      // tint is fine, midnight→vanilla is impossible), so force the color
      // CONSTANT per channel instead: zero coefficients + the target color
      // in the translation column, alpha preserved.
      colorFilter: ColorFilter.matrix([
        0, 0, 0, 0, color.r * 255, //
        0, 0, 0, 0, color.g * 255, //
        0, 0, 0, 0, color.b * 255, //
        0, 0, 0, 1, 0, //
      ]),
      child: Opacity(
        opacity: color.a,
        child: Image.asset(
          asset,
          width: size,
          height: size,
          fit: fit,
          // A failed asset must fail at the icon's footprint — the default
          // error widget is text-sized and blows out surrounding Rows.
          errorBuilder: (_, __, ___) =>
              SizedBox(width: size, height: size),
        ),
      ),
    );
  }
}
