import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/aurora_colors.dart';
import '../../../core/theme/aurora_home_c.dart';
import '../../../core/theme/aurora_scale.dart';
import '../../../core/theme/aurora_spacing.dart';
import '../../../core/theme/aurora_typography.dart';
import '../../../core/widgets/aurora/aurora_reveal.dart';
import '../../../core/widgets/aurora/aurora_sheet.dart';
import '../../../core/widgets/confirm_dialog.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/error_view.dart';
import '../../../core/widgets/photo_picker.dart';
import '../../../core/widgets/snackbar_service.dart';
import '../../../core/widgets/upgrade_sheet.dart';
import '../../../services/providers/service_providers.dart';
import '../../subscription/providers/subscription_provider.dart';
import '../item_copy.dart';
import '../models/item_photo.dart';
import '../models/item_photo_type.dart';
import '../models/item_photos_state.dart';
import '../models/item_ref.dart';
import '../models/item_summary.dart';
import '../providers/item_photos_provider.dart';
import '../providers/item_summary_provider.dart';
import '../widgets/item/item_header.dart';
import '../widgets/item/item_page.dart';
import '../widgets/item/item_skeleton.dart';
import '../widgets/item/item_top_bar.dart';
import '../widgets/item_photos/item_photo_full_screen.dart';
import '../widgets/item_photos/item_photo_limit_card.dart';
import '../widgets/item_photos/item_photo_thumbs.dart';
import '../widgets/item_photos/item_photo_tips.dart';
import '../widgets/item_photos/item_photo_viewer.dart';
import 'package:intl/intl.dart';

/// A system's or appliance's photos: the big viewer, thumbnails, the plan
/// limit and what is worth photographing (kit: ItemPhotos). Routes:
/// `/home/systems/:systemId/photos`, `/home/appliances/:applianceId/photos`.
class ItemPhotosScreen extends ConsumerStatefulWidget {
  const ItemPhotosScreen({super.key, required this.item});

  final ItemRef item;

  @override
  ConsumerState<ItemPhotosScreen> createState() => _ItemPhotosScreenState();
}

class _ItemPhotosScreenState extends ConsumerState<ItemPhotosScreen> {
  int _selected = 0;
  bool _busy = false;

  ItemRef get _item => widget.item;

  void _back() {
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(
        _item.isSystem
            ? AppRoutes.homeSystemDetail.replaceFirst(':systemId', _item.id)
            : AppRoutes.homeApplianceDetail.replaceFirst(
                ':applianceId',
                _item.id,
              ),
      );
    }
  }

  Future<void> _refresh() async {
    ref.invalidate(itemPhotosProvider(_item));
    await ref.read(itemPhotosProvider(_item).future);
  }

  Future<void> _add(int count) async {
    if (_busy) return;
    if (!ref.read(isPremiumProvider) && count >= FreeLimits.itemPhotos) {
      await UpgradeSheet.show(context, config: ItemCopy.photoLimitSheet);
      return;
    }
    final notifier = ref.read(itemPhotosProvider(_item).notifier);
    final file = await PhotoPicker.showPicker(context);
    if (file == null || !mounted) return;
    final choice = await AuroraSheet.actionSheet(
      context,
      title: ItemCopy.photoOfWhat,
      actions: [
        for (final t in ItemPhotoType.values) AuroraSheetAction(label: t.tag),
      ],
    );
    if (choice == null || !mounted) return;
    setState(() => _busy = true);
    try {
      await notifier.add(XFile(file.path), ItemPhotoType.values[choice]);
      if (mounted) setState(() => _selected = count);
    } catch (_) {
      if (mounted) SnackbarService.showError(context, ItemCopy.photoError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _actions(ItemPhoto photo) async {
    final choice = await AuroraSheet.actionSheet(
      context,
      title: ItemCopy.photosTitle,
      actions: [
        AuroraSheetAction(label: ItemCopy.removePhoto, destructive: true),
      ],
    );
    if (choice != 0 || !mounted) return;
    final notifier = ref.read(itemPhotosProvider(_item).notifier);
    final sure = await ConfirmDialog.show(
      context,
      title: ItemCopy.removePhotoTitle,
      message: ItemCopy.removePhotoBody,
      confirmLabel: ItemCopy.removeConfirm,
      onConfirm: () {},
    );
    if (sure != true || !mounted) return;
    try {
      await notifier.remove(photo);
      if (!mounted) return;
      setState(() => _selected = 0);
      SnackbarService.showSuccess(context, ItemCopy.photoRemoved);
    } catch (_) {
      if (mounted) SnackbarService.showError(context, ItemCopy.removeError);
    }
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(itemSummaryProvider(_item));
    final photos = ref.watch(itemPhotosProvider(_item));
    final premium = ref.watch(isPremiumProvider);
    final a = context.aurora;
    final gap = SizedBox(height: a.of(AuroraSpacing.space7));
    final back = ItemTopBar(
      backLabel: summary.value?.name ?? ItemCopy.back,
      onBack: _back,
    );

    if (photos.hasError || summary.hasError) {
      return ItemPage(
        onRefresh: _refresh,
        fill: ErrorView(
          message: ItemCopy.loadError,
          onRetry: () {
            ref.invalidate(itemPhotosProvider(_item));
            ref.invalidate(itemSummaryProvider(_item));
          },
        ),
        child: back,
      );
    }
    final info = summary.value;
    final data = photos.value;
    if (summary.hasValue && info == null) {
      return ItemPage(
        fill: const EmptyState(
          icon: Icons.search_off_outlined,
          title: ItemCopy.notFoundTitle,
          subtitle: ItemCopy.notFoundBody,
        ),
        child: back,
      );
    }
    if (info != null && data != null && data.count == 0) {
      final header = ItemHeader(
        eyebrow: info.eyebrow,
        title: ItemCopy.photosTitle,
      );
      return ItemPage(
        onRefresh: _refresh,
        fill: EmptyState(
          icon: Icons.photo_camera_outlined,
          title: ItemCopy.photosEmptyTitle,
          subtitle: ItemCopy.photosEmptyBody(info),
          actionLabel: ItemCopy.addPhoto,
          onAction: () => _add(0),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [back, gap, header],
        ),
      );
    }

    final ready = info != null && data != null;
    return ItemPage(
      onRefresh: _refresh,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ItemTopBar(
            backLabel: info?.name ?? ItemCopy.back,
            onBack: _back,
            trailing: !ready
                ? null
                : Text(
                    ItemCopy.positionOf(
                      _selected.clamp(0, data.count - 1) + 1,
                      data.count,
                    ),
                    style: AuroraType.rowDate.copyWith(
                      color: AuroraColors.inkSecondary,
                    ),
                  ),
          ),
          gap,
          AuroraSkeletonSwitcher(
            loading: !ready,
            skeleton: const ItemSkeleton(
              heights: [
                AuroraHomeCSizes.skeletonHero,
                AuroraHomeCSizes.skeletonCard,
                AuroraHomeCSizes.skeletonCard,
              ],
            ),
            child: !ready
                ? const SizedBox.shrink()
                : _viewer(info, data, premium, gap),
          ),
        ],
      ),
    );
  }

  Widget _viewer(ItemSummary info, ItemPhotos data, bool premium, Widget gap) {
    final a = context.aurora;
    final index = _selected.clamp(0, data.count - 1);
    final photo = data.photos[index];
    final type = ItemPhotoType.fromValue(photo.photoType);
    final url = data.urlOf(photo);
    final caption = (photo.caption?.trim().isNotEmpty ?? false)
        ? photo.caption!.trim()
        : ItemCopy.defaultCaption(type.value);
    final meta =
        '${DateFormat.yMMM().format(photo.createdAt.toLocal())} · ${type.tag}'
            .toUpperCase();

    final header = ItemHeader(
      eyebrow: info.eyebrow,
      title: ItemCopy.photosTitle,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AuroraRevealItem(index: 0, child: header),
        gap,
        AuroraRevealItem(
          index: 1,
          child: ItemPhotoViewer(
            tag: type.tag,
            url: url,
            cacheKey: photo.filePath,
            onExpand: () {
              if (url != null) {
                ItemPhotoFullScreen.show(
                  context,
                  url,
                  cacheKey: photo.filePath,
                );
              }
            },
            onStep: (d) => setState(() => _selected = (index + d) % data.count),
            onLongPress: () => _actions(photo),
          ),
        ),
        SizedBox(height: a.of(AuroraSpacing.space5)),
        AuroraRevealItem(
          index: 2,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(caption, style: AuroraType.h2),
              SizedBox(height: a.of(AuroraSpacing.space1)),
              Text(meta, style: AuroraType.meta),
            ],
          ),
        ),
        gap,
        AuroraRevealItem(
          index: 3,
          child: ItemPhotoThumbs(
            photos: data,
            selected: index,
            onSelect: (i) => setState(() => _selected = i),
          ),
        ),
        gap,
        AuroraRevealItem(
          index: 4,
          child: ItemPhotoLimitCard(
            title: premium
                ? ItemCopy.premiumPhotos(data.count)
                : ItemCopy.freePhotos(data.count, FreeLimits.itemPhotos),
            note: premium
                ? ItemCopy.premiumPhotosNote
                : ItemCopy.freePhotosNote,
            busy: _busy,
            onAdd: () => _add(data.count),
          ),
        ),
        gap,
        AuroraRevealItem(
          index: 5,
          child: ItemPhotoTips(
            tips: ItemPhotoGuidance.forKind(_item.kind),
            have: {
              for (final p in data.photos) ItemPhotoType.fromValue(p.photoType),
            },
          ),
        ),
      ],
    );
  }
}
