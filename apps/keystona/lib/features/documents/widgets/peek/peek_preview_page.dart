import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfx/pdfx.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../models/document.dart';
import '../../providers/document_repositories_provider.dart';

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
  Uint8List? _page;
  String? _imageUrl;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    // After the first frame: the pixel ratio comes from MediaQuery.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _decode();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _page = null;
    super.dispose();
  }

  Future<void> _decode() async {
    final d = widget.document;
    final files = ref.read(documentFilesRepositoryProvider);
    final mime = d.mimeType ?? '';
    final ratio = MediaQuery.devicePixelRatioOf(context);
    try {
      if (mime.contains('pdf')) {
        final doc = await PdfDocument.openData(files.download(d.filePath));
        try {
          final page = await doc.getPage(1);
          try {
            final image = await page.render(
              width: widget.size.width * ratio,
              height: widget.size.width * ratio * page.height / page.width,
              backgroundColor: AuroraMotionDocs.pdfPageBackground,
            );
            if (!_disposed && image != null) {
              setState(() => _page = image.bytes);
            }
          } finally {
            await page.close();
          }
        } finally {
          await doc.close();
        }
      } else if (mime.startsWith('image/')) {
        final url = await files.signedUrl(d.filePath);
        if (!_disposed && url != null) setState(() => _imageUrl = url);
      }
    } catch (_) {
      // The thumbnail stays; a failed decode is not an error to show.
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = widget.document.thumbnailPath;
    final thumb = path == null
        ? null
        : ref.watch(documentThumbnailUrlProvider(path)).value;
    final fade = AuroraMotion.of(context).duration(AuroraMotion.fade);
    final width = widget.size.width;
    return ColoredBox(
      color: AuroraColors.paper,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (thumb != null)
            CachedNetworkImage(
              imageUrl: thumb,
              cacheKey: path,
              width: width,
              height: widget.size.height,
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              fadeInDuration: fade,
              errorWidget: (_, _, _) => const SizedBox.shrink(),
            ),
          AnimatedOpacity(
            opacity: _page != null || _imageUrl != null ? 1 : 0,
            duration: fade,
            child: _page != null
                ? Image.memory(
                    _page!,
                    width: width,
                    height: widget.size.height,
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                  )
                : _imageUrl != null
                ? CachedNetworkImage(
                    imageUrl: _imageUrl!,
                    cacheKey: widget.document.filePath,
                    width: width,
                    height: widget.size.height,
                    memCacheWidth:
                        (width * MediaQuery.devicePixelRatioOf(context))
                            .round(),
                    fit: BoxFit.cover,
                    alignment: Alignment.topCenter,
                    errorWidget: (_, _, _) => const SizedBox.shrink(),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}
