import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfx/pdfx.dart';

import '../../../../core/theme/aurora_arch.dart';
import '../../../../core/theme/aurora_motion.dart';
import '../../../../core/theme/aurora_scale.dart';
import '../../../../core/theme/aurora_spacing.dart';
import '../../../../core/widgets/aurora/aurora_loader.dart';
import '../../providers/document_repositories_provider.dart';
import 'document_viewer_message.dart';
import 'viewer_page_dots.dart';
import 'zoomable_page.dart';

/// D4: PDF pages from the private bucket, swiped sideways with stretching
/// dots and "x of n", each page pinch and double-tap zoomable.
///
/// Only the current page and one either side are decoded
/// ([AuroraMotionDocs.pageWindow]); the rest are released. Decoded pages live
/// in memory only and are dropped on dispose (spec S5b).
class DocumentPdfView extends ConsumerStatefulWidget {
  const DocumentPdfView({super.key, required this.filePath});

  final String filePath;

  @override
  ConsumerState<DocumentPdfView> createState() => _DocumentPdfViewState();
}

class _DocumentPdfViewState extends ConsumerState<DocumentPdfView> {
  final PageController _pager = PageController();
  PdfDocument? _document;
  Object? _error;
  int _index = 0;
  bool _zoomed = false;
  Size _viewport = Size.zero;
  double _pixelRatio = 1;

  final Map<int, _Decoded> _pages = <int, _Decoded>{};
  final Set<int> _decoding = <int>{};
  Future<void> _queue = Future<void>.value();
  bool _disposed = false;

  @override
  void initState() {
    super.initState();
    final opening = PdfDocument.openData(
      ref.read(documentFilesRepositoryProvider).download(widget.filePath),
    );
    opening.then(
      (doc) {
        if (_disposed) {
          doc.close();
          return;
        }
        setState(() => _document = doc);
        _ensureWindow();
      },
      onError: (Object e) {
        if (!_disposed) setState(() => _error = e);
      },
    );
  }

  @override
  void dispose() {
    _disposed = true;
    _pager.dispose();
    _pages.clear();
    _document?.close();
    super.dispose();
  }

  void _ensureWindow() {
    final doc = _document;
    if (doc == null || _viewport.isEmpty) return;
    const w = AuroraMotionDocs.pageWindow;
    final lo = (_index - w).clamp(0, doc.pagesCount - 1);
    final hi = (_index + w).clamp(0, doc.pagesCount - 1);
    _pages.removeWhere((i, _) => i < lo || i > hi);
    for (var i = lo; i <= hi; i++) {
      if (_pages.containsKey(i) || !_decoding.add(i)) continue;
      // One page open at a time: pdfx on Android allows only one.
      _queue = _queue.then((_) => _decode(doc, i));
    }
  }

  Future<void> _decode(PdfDocument doc, int i) async {
    try {
      if (_disposed || (i - _index).abs() > AuroraMotionDocs.pageWindow) return;
      final page = await doc.getPage(i + 1);
      try {
        final fit = _fit(page.width, page.height);
        final image = await page.render(
          width: fit.width * _pixelRatio,
          height: fit.height * _pixelRatio,
          backgroundColor: AuroraMotionDocs.pdfPageBackground,
        );
        if (!_disposed && image != null) {
          setState(() => _pages[i] = _Decoded(image.bytes, fit));
        }
      } finally {
        await page.close();
      }
    } catch (_) {
      // A page that fails shows its loader; the others still work.
    } finally {
      _decoding.remove(i);
    }
  }

  Size _fit(double pageW, double pageH) {
    final scale = (_viewport.width / pageW) < (_viewport.height / pageH)
        ? _viewport.width / pageW
        : _viewport.height / pageH;
    return Size(pageW * scale, pageH * scale);
  }

  @override
  Widget build(BuildContext context) {
    final a = context.aurora;
    _pixelRatio = MediaQuery.devicePixelRatioOf(context);
    const loader = Center(child: AuroraLoader(tone: ArchTone.ink));
    if (_error != null) {
      return const DocumentViewerMessage(
        icon: Icons.error_outline,
        text: 'PDF preview unavailable',
      );
    }
    final doc = _document;
    if (doc == null) return loader;
    final count = doc.pagesCount;
    return Column(
      children: [
        Expanded(
          child: LayoutBuilder(
            builder: (context, box) {
              final size = box.biggest;
              if (size != _viewport) {
                _viewport = size;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (mounted) _ensureWindow();
                });
              }
              return PageView.builder(
                controller: _pager,
                itemCount: count,
                physics: _zoomed ? const NeverScrollableScrollPhysics() : null,
                onPageChanged: (i) {
                  setState(() => _index = i);
                  _ensureWindow();
                },
                itemBuilder: (context, i) {
                  final decoded = _pages[i];
                  if (decoded == null) return loader;
                  return ZoomablePage(
                    key: ValueKey<int>(i),
                    onZoomed: (z) {
                      if (z != _zoomed) setState(() => _zoomed = z);
                    },
                    child: Center(
                      child: Image.memory(
                        decoded.bytes,
                        width: decoded.size.width,
                        height: decoded.size.height,
                        gaplessPlayback: true,
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        if (count > 1)
          SafeArea(
            top: false,
            child: Padding(
              padding: a.symmetric(vertical: AuroraSpacing.space5),
              child: ViewerPageDots(index: _index, count: count),
            ),
          ),
      ],
    );
  }
}

class _Decoded {
  const _Decoded(this.bytes, this.size);

  final Uint8List bytes;
  final Size size;
}
