import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/aurora_audit_docs.dart';
import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_radius.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/widgets/loading_skeleton_card.dart';
import '../../models/document.dart';
import '../../providers/document_repositories_provider.dart';
import '../detail/document_first_page.dart';

/// D3: the first page inside the peek. The stored thumbnail shows first;
/// once the page is decoded at display size it fades in over it.
///
/// Decoded pixels stay in memory only and go with this widget (spec S5b).
class PeekPreviewPage extends ConsumerStatefulWidget {
  const PeekPreviewPage({
    super.key,
    required this.document,
    required this.size,
  });

  final Document document;

  /// Display size of the page in logical px.
  final Size size;

  @override
  ConsumerState<PeekPreviewPage> createState() => _PeekPreviewPageState();
}

class _PeekPreviewPageState extends ConsumerState<PeekPreviewPage> {
  @override
  Widget build(BuildContext context) {
    final path = widget.document.thumbnailPath;
    final thumb = path == null
        ? null
        : ref.watch(documentThumbnailUrlProvider(path)).value;
    final fade = AuroraMotion.of(context).duration(AuroraMotion.fade);
    return ColoredBox(
      color: AuroraColors.paper,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Always underneath: the card is never a blank white sheet while
          // the thumbnail URL and the page decode are still on their way.
          const PeekPlaceholderPage(),
          if (thumb != null)
            CachedNetworkImage(
              imageUrl: thumb,
              cacheKey: path,
              width: widget.size.width,
              height: widget.size.height,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              fadeInDuration: fade,
              errorWidget: (_, _, _) => const SizedBox.shrink(),
            ),
          // The real file (a photo or a PDF's first page) fades in over them.
          DocumentFirstPage(
            document: widget.document,
            size: widget.size,
            placeholder: const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

/// D3: what the preview shows before the document, its thumbnail or its first
/// page has arrived: a paper page with a title bar and lines of text, so the
/// card never reads as a blank white sheet. The decoded page covers it.
class PeekPlaceholderPage extends StatelessWidget {
  const PeekPlaceholderPage({super.key});

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    final inset = a.of(AuroraAuditDocs.peekPlaceholderInset);
    final gap = SizedBox(height: a.of(AuroraAuditDocs.peekPlaceholderGap));
    return ColoredBox(
      color: AuroraColors.paper,
      // Scrollable only so the card can be smaller than the page while it grows
      // out of the row without overflowing; it never scrolls.
      child: SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        padding: EdgeInsets.all(inset),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FractionallySizedBox(
              widthFactor: AuroraAuditDocs.peekPlaceholderTitleWidthFactor,
              child: LoadingSkeletonCard(
                height: a.of(AuroraAuditDocs.peekPlaceholderTitleHeight),
                borderRadius: AuroraRadius.sm,
              ),
            ),
            gap,
            for (var i = 0; i < AuroraAuditDocs.peekPlaceholderLines; i++) ...[
              FractionallySizedBox(
                widthFactor: i == AuroraAuditDocs.peekPlaceholderLines - 1
                    ? AuroraAuditDocs.peekPlaceholderLastLineWidthFactor
                    : 1,
                child: LoadingSkeletonCard(
                  height: a.of(AuroraAuditDocs.peekPlaceholderLineHeight),
                  borderRadius: AuroraRadius.sm,
                ),
              ),
              gap,
            ],
          ],
        ),
      ),
    );
  }
}
