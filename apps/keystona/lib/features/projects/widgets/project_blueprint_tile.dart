import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_projects_shell.dart';
import '../../../core/theme/aurora_sizes.dart';

/// A project cover: the photo when there is one, else the blueprint grid
/// (cobalt hairlines on white). [child] is drawn on top (a pill, a label).
///
/// Sized by its parent (a fixed square, an aspect ratio, a min-height box).
class ProjectBlueprintTile extends StatelessWidget {
  const ProjectBlueprintTile({
    super.key,
    required this.cell,
    required this.radius,
    this.imageUrl,
    this.cacheKey,
    this.borderColor = AuroraProjectColors.thumbBorder,
    this.child,
  });

  /// Grid cell size, already scaled.
  final double cell;
  final BorderRadius radius;
  final String? imageUrl;

  /// The photo's storage path: stable while the signed URL changes.
  final String? cacheKey;
  final Color borderColor;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    return ClipRRect(
      borderRadius: radius,
      child: DecoratedBox(
        position: DecorationPosition.foreground,
        decoration: BoxDecoration(
          borderRadius: radius,
          border: Border.all(color: borderColor, width: AuroraBorders.regular),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (url == null)
              CustomPaint(painter: _GridPainter(cell))
            else
              CachedNetworkImage(
                imageUrl: url,
                cacheKey: cacheKey,
                fit: BoxFit.cover,
                placeholder: (_, _) => CustomPaint(painter: _GridPainter(cell)),
                errorWidget: (_, _, _) =>
                    CustomPaint(painter: _GridPainter(cell)),
              ),
            ?child,
          ],
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  const _GridPainter(this.cell);
  final double cell;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = AuroraColors.paper);
    final line = Paint()
      ..color = AuroraProjectColors.gridLine
      ..strokeWidth = AuroraBorders.regular;
    for (var x = 0.0; x <= size.width; x += cell) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), line);
    }
    for (var y = 0.0; y <= size.height; y += cell) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
  }

  @override
  bool shouldRepaint(_GridPainter old) => old.cell != cell;
}
