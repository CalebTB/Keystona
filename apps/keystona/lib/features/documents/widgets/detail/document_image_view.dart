import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/aurora_colors.dart';
import '../../providers/document_repositories_provider.dart';
import 'document_viewer_message.dart';
import 'zoomable_page.dart';
import '../../../../core/theme/aurora_arch.dart';
import '../../../../core/widgets/aurora/aurora_loader.dart';

/// Pinch and double-tap zoomable image (D4) from the private bucket, on the ink media ground.
class DocumentImageView extends ConsumerStatefulWidget {
  const DocumentImageView({super.key, required this.filePath});

  final String filePath;

  @override
  ConsumerState<DocumentImageView> createState() => _DocumentImageViewState();
}

class _DocumentImageViewState extends ConsumerState<DocumentImageView> {
  late final Future<String?> _url;

  @override
  void initState() {
    super.initState();
    _url = ref.read(documentFilesRepositoryProvider).signedUrl(widget.filePath);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: _url,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: AuroraLoader(tone: ArchTone.ink));
        }
        final url = snapshot.data;
        if (snapshot.hasError || url == null) {
          return const DocumentViewerMessage(
            icon: Icons.error_outline,
            text: 'Preview unavailable',
          );
        }
        return ColoredBox(
          color: AuroraColors.ink,
          child: ZoomablePage(
            child: SizedBox.expand(
              child: Image(
                image: CachedNetworkImageProvider(
                  url,
                  cacheKey: widget.filePath,
                ),
                fit: BoxFit.contain,
              ),
            ),
          ),
        );
      },
    );
  }
}
