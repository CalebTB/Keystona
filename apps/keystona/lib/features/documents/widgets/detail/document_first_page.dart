import 'dart:typed_data';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/aurora_motion.dart';
import '../../models/document.dart';
import '../../providers/document_repositories_provider.dart';
import '../../services/pdf_first_page.dart';

/// The real file as a preview: an image document's photo, or a PDF's first
/// page, decoded at [size] (the display size in logical px).
///
/// [placeholder] sits underneath the whole time, so there is never a blank:
/// while the file loads, and as the fallback when it cannot (no mime we can
/// draw, a failed download or decode). The real page fades in over it.
/// Decoded pixels stay in memory only and go with this widget (spec S5b).
class DocumentFirstPage extends ConsumerStatefulWidget {
  const DocumentFirstPage({
    super.key,
    required this.document,
    required this.size,
    required this.placeholder,
  });

  final Document document;
  final Size size;
  final Widget placeholder;

  /// Whether [document] is a file type this widget can draw.
  static bool canDraw(Document document) {
    final mime = document.mimeType ?? '';
    return mime.contains('pdf') || mime.startsWith('image/');
  }

  @override
  ConsumerState<DocumentFirstPage> createState() => _DocumentFirstPageState();
}

class _DocumentFirstPageState extends ConsumerState<DocumentFirstPage> {
  Uint8List? _page;
  String? _imageUrl;
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    // After the first frame: the pixel ratio comes from MediaQuery.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _load();
    });
  }

  @override
  void dispose() {
    _disposed = true;
    _page = null;
    super.dispose();
  }

  Future<void> _load() async {
    final d = widget.document;
    final mime = d.mimeType ?? '';
    final ratio = MediaQuery.devicePixelRatioOf(context);
    try {
      final files = ref.read(documentFilesRepositoryProvider);
      if (mime.contains('pdf')) {
        final bytes = await PdfFirstPage.render(
          await files.download(d.filePath),
          pixelWidth: widget.size.width * ratio,
        );
        if (!_disposed && bytes != null) setState(() => _page = bytes);
      } else if (mime.startsWith('image/')) {
        final url = await files.signedUrl(d.filePath);
        if (!_disposed && url != null) setState(() => _imageUrl = url);
      }
    } catch (_) {
      // The placeholder stays; a failed preview is not an error to show.
    }
  }

  @override
  Widget build(BuildContext context) {
    final fade = AuroraMotion.of(context).duration(AuroraMotion.fade);
    final width = widget.size.width;
    final height = widget.size.height;
    final page = _page;
    final url = _imageUrl;
    return Stack(
      fit: StackFit.expand,
      children: [
        widget.placeholder,
        AnimatedOpacity(
          opacity: page != null || url != null ? 1 : 0,
          duration: fade,
          child: page != null
              ? Image.memory(
                  page,
                  width: width,
                  height: height,
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                )
              : url != null
              ? CachedNetworkImage(
                  imageUrl: url,
                  // The signed URL changes; the storage path does not.
                  cacheKey: widget.document.filePath,
                  width: width,
                  height: height,
                  memCacheWidth:
                      (width * MediaQuery.devicePixelRatioOf(context)).round(),
                  fit: BoxFit.cover,
                  alignment: Alignment.topCenter,
                  errorWidget: (_, _, _) => const SizedBox.shrink(),
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
  }
}
