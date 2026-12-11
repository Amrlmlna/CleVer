import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:flutter_micro_interactions/flutter_micro_interactions.dart';

import '../../../core/theme/clever/clever_colors.dart';
import '../../../core/theme/clever/clever_motion.dart';
import '../../../core/theme/clever/clever_typography.dart';
import '../../../domain/entities/completed_cv.dart';
import 'workspace_pdf_row.dart';

class DraftFolderPocket extends StatelessWidget {
  const DraftFolderPocket({
    super.key,
    required this.pdfs,
    required this.color,
    required this.child,
    required this.onTap,
    this.onLongPress,
    this.archive = false,
  });

  final List<CompletedCV> pdfs;
  final Color color;
  final Widget child;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final bool archive;

  static Color colorFor(String folderKey) {
    const colors = [
      CleverColors.surfaceRaised,
      CleverColors.surfaceSuccess,
      CleverColors.surfaceField,
    ];
    final index = folderKey.codeUnits.fold(0, (sum, unit) => sum + unit);
    return colors[index % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    final back = archive || pdfs.isNotEmpty
        ? Color.lerp(CleverColors.surfaceField, color, .25)!
        : CleverColors.surfaceSelected;
    return TapFeedback.scale(
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          onTap: onTap,
          onLongPress: onLongPress,
          borderRadius: BorderRadius.circular(20),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _FolderLayers(pdfs: pdfs, back: back, archive: archive),
              PositionedDirectional(
                top: archive ? 42 : 58,
                start: 0,
                end: 0,
                bottom: 0,
                child: Container(
                  decoration: ShapeDecoration(
                    color: color,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: archive
                            ? CleverColors.surfaceField
                            : CleverColors.borderSubtle,
                      ),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 10,
                  ),
                  child: child,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class DraftFolderHero extends StatelessWidget {
  const DraftFolderHero({
    super.key,
    required this.folderKey,
    required this.title,
    required this.pdfs,
    required this.child,
    this.enabled = true,
  });

  final String folderKey;
  final String title;
  final List<CompletedCV> pdfs;
  final Widget child;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    if (!enabled || CleverMotion.reduceMotion(context)) return child;
    return Hero(
      tag: (DraftFolderHero, folderKey),
      createRectTween: (begin, end) =>
          MaterialRectArcTween(begin: begin, end: end),
      flightShuttleBuilder: (context, animation, direction, from, to) {
        final forward = direction == HeroFlightDirection.push;
        final summaryContext = forward ? to : from;
        final summarySize =
            (summaryContext.findRenderObject()! as RenderBox).size;
        final summary = (summaryContext.widget as Hero).child;
        return AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final open = animation.value.clamp(0.0, 1.0);
            final summaryOpacity = ((open - .78) / .22).clamp(0.0, 1.0);
            final color = DraftFolderPocket.colorFor(folderKey);
            return Material(
              key: const ValueKey('draft-folder-flight'),
              type: MaterialType.transparency,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Opacity(
                    opacity: (1 - open * 2).clamp(0.0, 1.0),
                    child: _FolderLayers(
                      pdfs: pdfs,
                      back: CleverColors.surfaceField,
                    ),
                  ),
                  Positioned(
                    top: (1 - open) * 58,
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: Color.lerp(
                          color,
                          CleverColors.surfaceRaised,
                          open,
                        ),
                        border: Border.all(color: CleverColors.borderSubtle),
                        borderRadius: BorderRadius.circular(
                          lerpDouble(20, 24, open)!,
                        ),
                      ),
                      child: Align(
                        alignment: AlignmentDirectional.lerp(
                          const AlignmentDirectional(-1, .29),
                          AlignmentDirectional.topStart,
                          open,
                        )!,
                        child: Padding(
                          padding: EdgeInsets.all(lerpDouble(13, 16, open)!),
                          child: Opacity(
                            opacity: 1 - summaryOpacity,
                            child: Text(
                              title,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle.lerp(
                                CleverTypography.bodyStrong,
                                CleverTypography.h3,
                                open,
                              )?.copyWith(color: CleverColors.textPrimary),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (open > .78)
                    Opacity(
                      opacity: summaryOpacity,
                      child: FittedBox(
                        fit: BoxFit.fill,
                        child: SizedBox.fromSize(
                          size: summarySize,
                          child: summary,
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
      child: child,
    );
  }
}

class _FolderLayers extends StatelessWidget {
  const _FolderLayers({
    required this.pdfs,
    required this.back,
    this.archive = false,
  });

  final List<CompletedCV> pdfs;
  final Color back;
  final bool archive;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        PositionedDirectional(
          start: 0,
          end: 0,
          top: 26,
          bottom: 0,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: back,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ),
        PositionedDirectional(
          start: 0,
          top: 16,
          width: archive ? 88 : 62,
          height: 28,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: back,
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        for (final (index, pdf) in pdfs.take(2).indexed)
          PositionedDirectional(
            end: 16 + (1 - index) * 36,
            top: 7.0 + index * 4,
            width: 56,
            height: 78,
            child: Transform.rotate(
              angle: index == 0 ? -.13 : .11,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: CleverColors.surfaceRaised,
                  borderRadius: BorderRadius.circular(5),
                  border: Border.all(color: CleverColors.borderSubtle),
                ),
                child: pdf.thumbnailPath?.isNotEmpty == true
                    ? WorkspacePdfThumbnail(pdf: pdf)
                    : Padding(
                        padding: const EdgeInsets.all(8),
                        child: Column(
                          children: [
                            for (final width in [32.0, 38.0, 28.0, 35.0])
                              Container(
                                width: width,
                                height: 2,
                                margin: const EdgeInsets.only(bottom: 4),
                                color: CleverColors.borderSubtle,
                              ),
                          ],
                        ),
                      ),
              ),
            ),
          ),
      ],
    );
  }
}
